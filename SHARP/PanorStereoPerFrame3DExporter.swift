import AppKit
import AVFoundation
import CoreGraphics
import CoreMedia
import Foundation
import StereoStudioCore
import SwiftUI

/// PanorStereo 映像書き出し限定：ビューポート出力フレーム毎に AI 深度推定 → Metal DIBR 3D コンバージョンを実行する非同期エクスポーター
@MainActor
final class PanorStereoPerFrame3DExporter: ObservableObject {
    @Published var isExporting: Bool = false
    @Published var progress: Double = 0.0
    @Published var currentFrame: Int = 0
    @Published var totalFrames: Int = 0
    @Published var currentFPS: Double = 0.0
    @Published var activeEngineName: String = ""

    private var exportTask: Task<Void, Never>?
    private var activeVideoExporter: VideoExporter?
    private var activeCompletion: ((URL?) -> Void)?

    func cancelExport() {
        exportTask?.cancel()
        exportTask = nil
        activeVideoExporter?.cancelExport()
        activeVideoExporter = nil
        isExporting = false
        let comp = activeCompletion
        activeCompletion = nil
        comp?(nil)
    }

    func startExport(
        renderer: MetalSceneRenderer,
        to destinationURL: URL,
        bookmarks: [Bookmark],
        isLoopSequence: Bool,
        exportRepeats: Int,
        totalDuration: Double,
        exportPreset: String,
        swingPivot: Double,
        fps: Int,
        eyeSize: CGSize,
        stereoMode: Int,
        isHalfSBS: Bool,
        isSwapped: Bool,
        stereoBorderSize: Double = 5.0,
        stereoBorderColor: String = "#FFFFFFFF",
        exportSpatialVideo: Bool,
        exportDepthVideo: Bool,
        exportRGBDVideo: Bool,
        preferredEngine: StudioDepthEngine,
        disparityPercent: Double,
        depthGamma: Double,
        depthContrast: Double,
        temporalSmoothing: Double,
        lockDepthRange: Bool,
        fixedFocusRatio: Double?,
        releaseModelAfterExport: Bool,
        completion: @escaping (URL?) -> Void
    ) {
        cancelExport()

        let effectiveFPS = max(1, fps)
        let frameCount = max(1, Int((max(0.1, totalDuration) * Double(effectiveFPS)).rounded()))
        let eyeW = max(16, Int(eyeSize.width) - (Int(eyeSize.width) % 2))
        let eyeH = max(16, Int(eyeSize.height) - (Int(eyeSize.height) % 2))
        let evenEyeSize = CGSize(width: eyeW, height: eyeH)

        let outSize: CGSize
        if exportSpatialVideo {
            outSize = evenEyeSize
        } else if exportRGBDVideo {
            outSize = CGSize(width: eyeW * 2, height: eyeH)
        } else if exportDepthVideo || stereoMode == 7 {
            outSize = evenEyeSize
        } else if stereoMode == 0 && !isHalfSBS {
            outSize = CGSize(width: eyeW * 2, height: eyeH)
        } else if stereoMode == 1 {
            outSize = CGSize(width: eyeW * 2, height: eyeH * 2)
        } else {
            outSize = evenEyeSize
        }

        // キーフレームが空の場合は現在視点の単一ブックマークを生成
        let effectiveBookmarks: [Bookmark] = {
            if !bookmarks.isEmpty {
                return bookmarks
            }
            let curPos = renderer.customCameraPosition ?? SIMD3<Float>(renderer.panX, renderer.panY, -renderer.distance)
            let curTarget = renderer.customCameraTarget ?? SIMD3<Float>(renderer.panX, renderer.panY, 0)
            let curUp = renderer.customCameraUp ?? SIMD3<Float>(0, -1, 0)
            let oneCycleDur = totalDuration / max(1.0, isLoopSequence ? Double(exportRepeats) : 1.0)
            return [Bookmark(
                id: UUID(),
                position: [Double(curPos.x), Double(curPos.y), Double(curPos.z)],
                target: [Double(curTarget.x), Double(curTarget.y), Double(curTarget.z)],
                up: [Double(curUp.x), Double(curUp.y), Double(curUp.z)],
                fov: renderer.isPanoramaMode ? Double(renderer.depthParameters.fovDegrees) : renderer.fovy.degrees,
                roll: Double(renderer.roll),
                focus: Double(renderer.focus),
                depth: Double(renderer.depth),
                duration: oneCycleDur,
                videoPreset: exportPreset,
                swingPivot: swingPivot,
                stereoPopOutRatio: Double(renderer.popOutRatio),
                panoramaDistance: Double(renderer.depthParameters.panoramaDistance),
                panoramaViewMode: renderer.activePanoramaViewMode,
                panoramaProjection: renderer.depthParameters.panoramaProjection
            )]
        }()

        let savedState = renderer.captureCurrentAnimationState()
        let isDefaultPano = renderer.isPanoramaDefaultByAspect

        self.isExporting = true
        self.progress = 0.0
        self.currentFrame = 0
        self.totalFrames = frameCount
        self.currentFPS = 0.0
        self.activeEngineName = preferredEngine.shortLabel
        self.activeCompletion = completion

        let exporter = VideoExporter()
        self.activeVideoExporter = exporter
        let fovDegrees = renderer.isPanoramaMode ? Double(renderer.depthParameters.fovDegrees) : renderer.fovy.degrees

        exportTask = Task { [weak self] in
            guard let self else { return }

            let session = StudioVideoDepthSession(preferredAppFolder: "PanorStereo")
            await Task.detached(priority: .userInitiated) {
                session.startSession(preferredEngine: preferredEngine)
            }.value

            self.activeEngineName = session.activeEngineName

            let resultURL: URL? = await withCheckedContinuation { continuation in
                var didResume = false
                let lock = NSLock()
                let resumeOnce: (URL?) -> Void = { url in
                    lock.lock()
                    defer { lock.unlock() }
                    guard !didResume else { return }
                    didResume = true
                    continuation.resume(returning: url)
                }

                exporter.startVideoPipelineExport(
                    to: destinationURL,
                    size: outSize,
                    expectedFrameCount: frameCount,
                    isSpatial: exportSpatialVideo,
                    codec: .hevc,
                    fov: fovDegrees,
                    projectionMode: .rectilinear,
                    hasAudio: false,
                    preserveHDR: false
                ) { writtenURL in
                    resumeOnce(writtenURL)
                }

                Task.detached(priority: .userInitiated) { [weak self] in
                    let startClock = CFAbsoluteTimeGetCurrent()
                    for idx in 0..<frameCount {
                        if Task.isCancelled { break }

                        let progressRatio = frameCount > 1 ? Double(idx) / Double(frameCount - 1) : 0.0
                        let progressTime = progressRatio * max(0.001, totalDuration)

                        // 1. MainActor 上でカメラ評価 & 2D 単眼ビューポート描画
                        let captured: (cgImage: CGImage, rgb24: [UInt8])? = await MainActor.run {
                            let state = BookmarkAnimationEngine.evaluate(
                                at: progressTime,
                                bookmarks: effectiveBookmarks,
                                isLoop: isLoopSequence,
                                defaultIsPanorama: isDefaultPano
                            )
                            renderer.applyAnimationState(state)
                            return renderer.render2DViewportFrame(targetSize: evenEyeSize)
                        }

                        guard let frame = captured else { continue }
                        if Task.isCancelled { break }

                        // 先頭フレームで Depth Pro 2 の MLState をウォームアップし、開始直後のウィンドウ変動を防ぐ
                        if idx == 0 {
                            session.warmupMLState(cgImage: frame.cgImage, iterations: 6)
                        }

                        // 2. バックグラウンドで Stateful AI 深度推論（パノラマ連続カメラのためカット自動リセットは OFF）
                        let depthOut = session.processFrame(
                            cgImage: frame.cgImage,
                            rgb24: frame.rgb24,
                            width: eyeW,
                            height: eyeH,
                            targetDisparityPercent: disparityPercent,
                            depthGamma: depthGamma,
                            temporalSmoothing: temporalSmoothing,
                            lockDepthRange: lockDepthRange,
                            autoCutDetection: false,
                            resetMLStateOnFastMotion: true,
                            fixedFocusRatio: fixedFocusRatio
                        )

                        if Task.isCancelled { break }

                        let pts = CMTime(value: CMTimeValue(idx), timescale: CMTimeScale(effectiveFPS))
                        while !exporter.isVideoWriterReadyForMoreMediaData && !Task.isCancelled {
                            try? await Task.sleep(nanoseconds: 2_000_000)
                        }
                        if Task.isCancelled { break }

                        // 3. 出力フォーマットに応じた合成 & VideoExporter への書き込み
                        if exportDepthVideo || stereoMode == 7 {
                            let depthRGB = StudioStereoFrameCompositor.makeDepthGrayscaleRGB(
                                disparityMap: depthOut.disparityMap,
                                depthW: depthOut.depthW,
                                depthH: depthOut.depthH,
                                targetW: eyeW,
                                targetH: eyeH,
                                depthGamma: depthGamma,
                                depthContrast: depthContrast
                            )
                            if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: depthRGB, width: eyeW, height: eyeH) {
                                _ = exporter.appendPixelBuffer(pb, at: pts)
                            }
                        } else if exportRGBDVideo {
                            let depthRGB = StudioStereoFrameCompositor.makeDepthGrayscaleRGB(
                                disparityMap: depthOut.disparityMap,
                                depthW: depthOut.depthW,
                                depthH: depthOut.depthH,
                                targetW: eyeW,
                                targetH: eyeH,
                                depthGamma: depthGamma,
                                depthContrast: depthContrast
                            )
                            let rgbd = StudioStereoFrameCompositor.combineSBS(left: frame.rgb24, right: depthRGB, width: eyeW, height: eyeH, halfWidth: false)
                            if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: rgbd.rgb, width: rgbd.width, height: rgbd.height) {
                                _ = exporter.appendPixelBuffer(pb, at: pts)
                            }
                        } else if stereoMode == 6 && !exportSpatialVideo {
                            // 2D モードのまま書き出した場合
                            if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: frame.rgb24, width: eyeW, height: eyeH) {
                                _ = exporter.appendPixelBuffer(pb, at: pts)
                            }
                        } else {
                            // 4. Metal GPU DIBR によるステレオペア合成
                            let (rawL, rawR) = StudioVideoDepthSynthesizer.shared.synthesizeStereoPair(
                                baseRGB: frame.rgb24,
                                width: eyeW,
                                height: eyeH,
                                disparityMap: depthOut.disparityMap,
                                depthW: depthOut.depthW,
                                depthH: depthOut.depthH,
                                targetDisparityPercent: disparityPercent,
                                depthGamma: depthGamma,
                                depthContrast: depthContrast,
                                focusRatio: depthOut.focusRatio
                            )
                            let leftRGB = isSwapped ? rawR : rawL
                            let rightRGB = isSwapped ? rawL : rawR

                            if exportSpatialVideo {
                                if let pbL = exporter.createPooledARGBPixelBuffer(fromRGB: leftRGB, width: eyeW, height: eyeH),
                                   let pbR = exporter.createPooledARGBPixelBuffer(fromRGB: rightRGB, width: eyeW, height: eyeH) {
                                    _ = exporter.appendSpatialPixelBuffers(left: pbL, right: pbR, at: pts)
                                }
                            } else {
                                switch stereoMode {
                                case 0: // SBS (Full / Half)
                                    let sbs = StudioStereoFrameCompositor.combineSBS(left: leftRGB, right: rightRGB, width: eyeW, height: eyeH, halfWidth: isHalfSBS)
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: sbs.rgb, width: sbs.width, height: sbs.height) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                case 1: // LR/RL 4-Way
                                    let grid = StudioStereoFrameCompositor.combineLRRL(
                                        left: leftRGB,
                                        right: rightRGB,
                                        width: eyeW,
                                        height: eyeH,
                                        borderSize: stereoBorderSize,
                                        borderColorHex: stereoBorderColor
                                    )
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: grid, width: eyeW * 2, height: eyeH * 2) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                case 2: // Dubois Anaglyph
                                    let ana = StudioStereoFrameCompositor.makeAnaglyph(left: leftRGB, right: rightRGB, width: eyeW, height: eyeH, mode: .dubois)
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: ana, width: eyeW, height: eyeH) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                case 3: // Color Anaglyph
                                    let ana = StudioStereoFrameCompositor.makeAnaglyph(left: leftRGB, right: rightRGB, width: eyeW, height: eyeH, mode: .color)
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: ana, width: eyeW, height: eyeH) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                case 4: // Gray Anaglyph
                                    let ana = StudioStereoFrameCompositor.makeAnaglyph(left: leftRGB, right: rightRGB, width: eyeW, height: eyeH, mode: .gray)
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: ana, width: eyeW, height: eyeH) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                case 5: // Polarized
                                    let pol = StudioStereoFrameCompositor.makePolarized(left: leftRGB, right: rightRGB, width: eyeW, height: eyeH)
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: pol, width: eyeW, height: eyeH) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                default:
                                    if let pb = exporter.createPooledARGBPixelBuffer(fromRGB: leftRGB, width: eyeW, height: eyeH) {
                                        _ = exporter.appendPixelBuffer(pb, at: pts)
                                    }
                                }
                            }
                        }

                        let doneCount = idx + 1
                        let elapsed = max(0.001, CFAbsoluteTimeGetCurrent() - startClock)
                        let fpsNow = Double(doneCount) / elapsed
                        let progNow = min(0.99, Double(doneCount) / Double(frameCount))
                        let engName = depthOut.engineName
                        await MainActor.run { [weak self] in
                            self?.currentFrame = doneCount
                            self?.currentFPS = fpsNow
                            self?.progress = progNow
                            self?.activeEngineName = engName
                        }
                    }

                    if Task.isCancelled {
                        exporter.cancelExport()
                        try? FileManager.default.removeItem(at: destinationURL)
                        resumeOnce(nil)
                        return
                    }

                    exporter.finishVideoPipelineExport()
                }
            }

            await Task.detached(priority: .utility) {
                session.endSession(releaseModel: releaseModelAfterExport)
            }.value

            // 書き出し前のカメラ状態を復元
            renderer.applyAnimationState(savedState)
            renderer.metalKitView.needsDisplay = true

            self.isExporting = false
            self.progress = (resultURL != nil) ? 1.0 : 0.0
            self.activeVideoExporter = nil
            self.exportTask = nil
            let comp = self.activeCompletion
            self.activeCompletion = nil
            comp?(resultURL)
        }
    }
}
