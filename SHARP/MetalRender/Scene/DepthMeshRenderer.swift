import Foundation
@preconcurrency import Metal
import MetalKit
import CoreGraphics
import simd
import StereoStudioCore

/// 2.5D 高密度デプスメッシュ ＆ 2層LDIエッジ保護レンダラー
/// 元画像のRGB解像度を100%保持したまま、Depth Anything V2 等の高精度視差マップを用いて
/// 120fpsのステレオレンダリング・デプストーンカーブ調整・法線リライティング・デプス可視化を行う。
public final class DepthMeshRenderer: @unchecked Sendable {

    public struct DepthParameters: Sendable, Equatable {
        /// デプス・ガンマ補正 (0.2 ~ 3.0, 1.0 = リニア)
        public var gamma: Float = 1.0
        /// デプス S字コントラスト (-1.0 ~ 1.0, 0.0 = 標準)
        public var contrast: Float = 0.0
        /// 奥行きスケール倍率 (0.1 ~ 3.0, 1.0 = 標準)
        public var depthScale: Float = 1.0
        /// 深度反転フラグ (false: 1.0=手前, true: 0.0=手前)
        public var invertDepth: Bool = false
        /// 輪郭オクルージョン保護の有効/無効 (ON/OFF)
        public var enableEdgeProtection: Bool = false
        /// エッジ保護モード (0: ソフト連続メッシュ, 1: 2層LDIエッジ分離補完, 2: エッジブラー保護)
        public var edgeProtectionMode: Int = 1
        /// LaMa AI背景インペイント2層分離 (ON: 2段プログレッシブ LaMa 多層LDI / OFF: 即時 Push-Pull)
        public var enableAILDIInpainting: Bool = false
        /// デプス可視化モード (0: 通常RGB, 1: Turboカラーマップ, 2: グレースケール視差)
        public var visualizationMode: Int = 0
        /// エッジの滑らかさ (0.0 ~ 1.0)
        public var edgeSoftness: Float = 0.35
        /// アスペクト比フィット方式 (false: Fit / 余白あり, true: Fill / クロップ)
        public var aspectFillMode: Bool = true
        /// 360° 全天球パノラマ表示モード (Gururin 方式)
        public var isPanoramaMode: Bool = false
        /// パノラマ視野角 (度数, Gururin デフォルト 120°, 範囲 1.0° ~ 179.0°)
        public var fovDegrees: Float = 120.0
        /// パノラマカメラ距離 (Gururin 球半径500基準: 0 ~ 1212, デフォルト 606)
        public var panoramaDistance: Float = 606.0
        /// パノラマ投影方式 (0: Gururin 単一 BackSide 球面投影固定)
        public var panoramaProjection: Int = 0
        /// 遷移先パノラマ投影方式 (モーフィング補間用)
        public var toPanoramaProjection: Int = 0
        /// 投影方式間のモーフィング補間係数 (0.0 = panoramaProjection, 1.0 = toPanoramaProjection)
        public var projectionBlend: Float = 0.0
        /// 平面展開図 (0.0) ⇄ パノラマ投影 (1.0) のモーフィング係数
        public var panoramaMix: Float = 1.0
        /// 天底三脚マスク（Nadir Protection）の有効/無効
        public var enableNadirProtection: Bool = true
        /// 天底三脚マスクのカットオフ仰角（度数: -88.0° ~ -55.0°）
        public var nadirCutoffDegrees: Float = -75.0
        /// 直接 2:1 Equirectangular ODS 出力モード（オフスクリーン全天球書き出し用）
        public var isEquirectangularOutput: Bool = false
        /// 平面展開図表示時のズーム基準補正倍率 (例: パノラマFOV 50° 基準の場合は 50/35)
        public var flatZoomScale: Float = 1.0
        /// 2層LDI 差動ドローン・オービット用の放射状ドリー移動視差強度
        public var droneDolly: Float = 0.0
        /// 表裏デュアル水晶玉（スノードーム）モード強度 (0.0 = OFF, 1.0 = ON)
        public var crystalBallIntensity: Float = 0.0

        public init(
            gamma: Float = 1.0,
            contrast: Float = 0.0,
            depthScale: Float = 1.0,
            invertDepth: Bool = false,
            enableEdgeProtection: Bool = false,
            edgeProtectionMode: Int = 1,
            enableAILDIInpainting: Bool = false,
            visualizationMode: Int = 0,
            edgeSoftness: Float = 0.35,
            aspectFillMode: Bool = true,
            isPanoramaMode: Bool = false,
            fovDegrees: Float = 120.0,
            panoramaDistance: Float = 606.0,
            panoramaProjection: Int = 0,
            toPanoramaProjection: Int? = nil,
            projectionBlend: Float = 0.0,
            panoramaMix: Float? = nil,
            enableNadirProtection: Bool = true,
            nadirCutoffDegrees: Float = -75.0,
            isEquirectangularOutput: Bool = false,
            flatZoomScale: Float = 1.0,
            droneDolly: Float = 0.0,
            crystalBallIntensity: Float = 0.0
        ) {
            self.gamma = gamma
            self.contrast = contrast
            self.depthScale = depthScale
            self.invertDepth = invertDepth
            self.enableEdgeProtection = enableEdgeProtection
            self.edgeProtectionMode = edgeProtectionMode
            self.enableAILDIInpainting = enableAILDIInpainting
            self.visualizationMode = visualizationMode
            self.edgeSoftness = edgeSoftness
            self.aspectFillMode = aspectFillMode
            self.isPanoramaMode = isPanoramaMode
            self.fovDegrees = fovDegrees
            self.panoramaDistance = panoramaDistance
            self.panoramaProjection = panoramaProjection
            self.toPanoramaProjection = toPanoramaProjection ?? panoramaProjection
            self.projectionBlend = projectionBlend
            self.panoramaMix = panoramaMix ?? (isPanoramaMode ? 1.0 : 0.0)
            self.enableNadirProtection = enableNadirProtection
            self.nadirCutoffDegrees = nadirCutoffDegrees
            self.isEquirectangularOutput = isEquirectangularOutput
            self.flatZoomScale = flatZoomScale
            self.droneDolly = droneDolly
            self.crystalBallIntensity = crystalBallIntensity
        }
    }

    /// シーンの深度統計（自動ステレオウィンドウ・ベルコヴィッツ計算用）
    public struct DepthSceneStatistics: Sendable {
        public var zNear: Float          // 手前5%パーセンタイル深度 [m]
        public var zFar: Float           // 奥95%パーセンタイル深度 [m]
        public var zSubjectFront: Float  // 中央主被写体の前面深度 [m]
        public var subjectDisparity: Float // 中央主被写体の正規化視差 (0.0=奥 ~ 1.0=手前)
        public var imageAspect: Float    // 元画像のアスペクト比 (width / height)
        public var imageWidth: Int
        public var imageHeight: Int
    }

    private struct ShaderUniforms {
        var coff: Float
        var fcus: Float
        var gamma: Float
        var contrast: Float
        var invertDepth: UInt32
        var edgeProtectionMode: UInt32
        var visualizationMode: UInt32
        var edgeSoftness: Float
        var portraitDepthMode: UInt32
        var camMotionX: Float = 0
        var camMotionY: Float = 0
        var camZoom: Float = 1.0
        var camPanX: Float = 0
        var camPanY: Float = 0
        var camRoll: Float = 0
        var vpAspect: Float = 1.0
        var imgAspect: Float = 1.3333
        var enableEdgeProtection: UInt32 = 0
        var layerPass: UInt32 = 0 // 0: 通常/背景パス, 1: 前景Premultiplied Alphaパス
        var aspectFillMode: UInt32 = 0 // 0: Fit (余白あり), 1: Fill (切り抜き)
        var pad2: Float = 0 // ldiSplitThresh
        var isPanoramaMode: UInt32 = 0 // 0: 平面DIBR, 1: 360°全天球ODSパノラマ (Gururin方式)
        var fovDegrees: Float = 120.0 // パノラマ視野角 (Gururin 1°~179°)
        var ipdMeters: Float = 0.065 // 瞳孔間距離
        var panoDistance: Float = 606.0 // パノラマカメラ距離 (Gururin 球半径500基準: 0~1212)
        var panoProjection: UInt32 = 0 // 0: Gururin 単一 BackSide 球面投影固定
        var enableNadirProtection: UInt32 = 1 // 1: 天底三脚マスク有効
        var nadirCutoffDegrees: Float = -75.0 // 天底カットオフ仰角 (deg)
        var isEquirectangularOutput: UInt32 = 0 // 1: 直接 2:1 ERP ODS 出力
        var toPanoProjection: UInt32 = 0 // 遷移先パノラマ投影方式
        var projectionBlend: Float = 0.0 // 投影方式モーフィング係数
        var panoramaMix: Float = 1.0 // 平面展開図(0.0) ⇄ パノラマ(1.0) モーフィング係数
        var flatZoomScale: Float = 1.0 // 平面展開図表示時のズーム基準補正倍率
        var flatPanX: Float = 0.0 // 平面展開図用のパンX (orbitYawを含まない)
        var flatPanY: Float = 0.0 // 平面展開図用のパンY (orbitPitchを含まない)
        var droneDolly: Float = 0.0 // 差動ドローン・オービット用の放射状ドリー移動視差強度
        var crystalBallIntensity: Float = 0.0 // 表裏デュアル水晶玉モード強度
        var usesMultiLayerFGMask: UInt32 = 0 // 1: LaMa 多層前景LDI, 0: 従来単一閾値 Push-Pull
    }

    private struct LDISnapshot {
        let backgroundTexture: MTLTexture?
        let backgroundDepthTexture: MTLTexture?
        let usesMultiLayerFGMask: Bool
    }

    public let device: MTLDevice
    private let library: MTLLibrary
    private var opaquePipelineState: MTLRenderPipelineState?
    private var alphaBlendPipelineState: MTLRenderPipelineState?
    private var depthStencilState: MTLDepthStencilState?

    public private(set) var colorTexture: MTLTexture?
    public private(set) var depthTexture: MTLTexture?
    public private(set) var foregroundTexture: MTLTexture?
    public private(set) var foregroundDepthTexture: MTLTexture?
    public private(set) var backgroundTexture: MTLTexture?
    public private(set) var backgroundDepthTexture: MTLTexture?
    public private(set) var statistics: DepthSceneStatistics?
    public private(set) var boundingBox: MetalBoundingBox?
    private var cachedColorBytes: [UInt8] = []
    private var ldiSplitThresh: Float = 0.45

    // 2段プログレッシブ AI LDI 状態（世代管理＋排他アトミック切替＋360°ラップアラウンド対応）
    private let ldiLock = NSLock()
    private var ldiGenerationID: UInt64 = 0
    private var aiLDITask: Task<Void, Never>?
    private var aiLDIEnabled: Bool = false
    private var aiLDIIsEquirectangular: Bool = false
    private var pushPullSnapshot = LDISnapshot(backgroundTexture: nil, backgroundDepthTexture: nil, usesMultiLayerFGMask: false)
    private var aiLDISnapshot: LDISnapshot?
    private var aiLDISnapshotIsEquirectangular: Bool = false
    private var activeSnapshot = LDISnapshot(backgroundTexture: nil, backgroundDepthTexture: nil, usesMultiLayerFGMask: false)

    // LaMa 非同期実行用の作業解像度（最大長辺 800px）キャッシュ
    private var cleanPlateWorkRGB: [UInt8]?
    private var cleanPlateWorkW: Int = 0
    private var cleanPlateWorkH: Int = 0
    private var cleanPlateDepthValues: [Float]?
    private var cleanPlateDepthW: Int = 0
    private var cleanPlateDepthH: Int = 0

    /// 非同期 LaMa クリーンプレート更新完了時に再描画を促すコールバック
    public var onCleanPlateUpdated: (@Sendable () -> Void)?

    deinit {
        destroy()
    }

    /// 進行中の非同期 AI LDI タスクをキャンセルし、世代を進めて Stale Update を完全に遮断する
    public func destroy() {
        ldiLock.lock()
        ldiGenerationID &+= 1
        let task = aiLDITask
        aiLDITask = nil
        ldiLock.unlock()
        task?.cancel()
    }

    public var imageAspectRatio: Float {
        statistics?.imageAspect ?? 1.0
    }

    public var isReadyToRender: Bool {
        colorTexture != nil && depthTexture != nil
    }

    public var hasTwoLayerLDI: Bool {
        foregroundTexture != nil && backgroundTexture != nil
    }

    public init(device: MTLDevice, colorFormat: MTLPixelFormat, depthFormat: MTLPixelFormat) throws {
        self.device = device
        self.library = try device.makeLibrary(source: Self.metalShaderSource, options: nil)
        try buildPipelines(colorFormat: colorFormat, depthFormat: depthFormat)
    }

    private func buildPipelines(colorFormat: MTLPixelFormat, depthFormat: MTLPixelFormat) throws {
        let vertexFn = library.makeFunction(name: "depthMeshVertex")!
        let fragmentFn = library.makeFunction(name: "depthMeshFragment")!

        let opaqueDesc = MTLRenderPipelineDescriptor()
        opaqueDesc.label = "DepthMesh Opaque Pipeline"
        opaqueDesc.vertexFunction = vertexFn
        opaqueDesc.fragmentFunction = fragmentFn
        opaqueDesc.colorAttachments[0].pixelFormat = colorFormat
        opaqueDesc.colorAttachments[0].isBlendingEnabled = false
        if depthFormat != .invalid {
            opaqueDesc.depthAttachmentPixelFormat = depthFormat
        }
        self.opaquePipelineState = try device.makeRenderPipelineState(descriptor: opaqueDesc)

        // PDF第6章準拠: 前景RGBAレイヤー用 Premultiplied Alpha ブレンディングパイプライン
        let alphaDesc = MTLRenderPipelineDescriptor()
        alphaDesc.label = "DepthMesh Alpha Blend Pipeline"
        alphaDesc.vertexFunction = vertexFn
        alphaDesc.fragmentFunction = fragmentFn
        alphaDesc.colorAttachments[0].pixelFormat = colorFormat
        alphaDesc.colorAttachments[0].isBlendingEnabled = true
        alphaDesc.colorAttachments[0].sourceRGBBlendFactor = .one
        alphaDesc.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        alphaDesc.colorAttachments[0].sourceAlphaBlendFactor = .one
        alphaDesc.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        if depthFormat != .invalid {
            alphaDesc.depthAttachmentPixelFormat = depthFormat
        }
        self.alphaBlendPipelineState = try device.makeRenderPipelineState(descriptor: alphaDesc)

        let depthDesc = MTLDepthStencilDescriptor()
        depthDesc.depthCompareFunction = .always
        depthDesc.isDepthWriteEnabled = false
        self.depthStencilState = device.makeDepthStencilState(descriptor: depthDesc)
    }

    /// 2Dファースト即時ロード用: RGB CGImage のみからテクスチャを構築し、ダミーのフラット深度を割り当てる
    public func loadFlatColorScene(colorImage: CGImage) throws {
        try uploadColorTexture(colorImage)
        let imgW = colorImage.width
        let imgH = colorImage.height
        let aspect = Float(imgW) / Float(max(1, imgH))

        let dDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r32Float,
            width: 1,
            height: 1,
            mipmapped: false
        )
        dDesc.usage = [.shaderRead]
        dDesc.storageMode = .shared
        guard let dTex = device.makeTexture(descriptor: dDesc) else {
            throw NSError(domain: "DepthMeshRenderer", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate flat depth texture"])
        }
        var flatVal: Float = 0.5
        withUnsafeBytes(of: &flatVal) { rawPtr in
            if let base = rawPtr.baseAddress {
                dTex.replace(
                    region: MTLRegionMake2D(0, 0, 1, 1),
                    mipmapLevel: 0,
                    withBytes: base,
                    bytesPerRow: MemoryLayout<Float>.stride
                )
            }
        }
        self.depthTexture = dTex
        self.foregroundTexture = nil
        self.foregroundDepthTexture = nil
        self.backgroundTexture = nil
        self.backgroundDepthTexture = nil

        let zNear: Float = 1.0
        let zFar: Float = 12.0
        self.statistics = DepthSceneStatistics(
            zNear: zNear,
            zFar: zFar,
            zSubjectFront: zNear,
            subjectDisparity: 0.5,
            imageAspect: aspect,
            imageWidth: imgW,
            imageHeight: imgH
        )
        let halfW = 0.5 * zNear
        let halfH = halfW / max(0.1, aspect)
        self.boundingBox = MetalBoundingBox(
            minPoint: SIMD3<Float>(-halfW, -halfH, zNear),
            maxPoint: SIMD3<Float>(+halfW, +halfH, zFar)
        )
    }

    private func uploadColorTexture(_ colorImage: CGImage) throws {
        let imgW = colorImage.width
        let imgH = colorImage.height
        let colorDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: imgW,
            height: imgH,
            mipmapped: false
        )
        colorDesc.usage = [.shaderRead]
        colorDesc.storageMode = .shared
        guard let cTex = device.makeTexture(descriptor: colorDesc) else {
            throw NSError(domain: "DepthMeshRenderer", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate color texture"])
        }

        let bytesPerRow = imgW * 4
        var rgbaBytes = [UInt8](repeating: 0, count: bytesPerRow * imgH)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        if let ctx = CGContext(
            data: &rgbaBytes,
            width: imgW,
            height: imgH,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) {
            ctx.draw(colorImage, in: CGRect(x: 0, y: 0, width: imgW, height: imgH))
        }
        cTex.replace(
            region: MTLRegionMake2D(0, 0, imgW, imgH),
            mipmapLevel: 0,
            withBytes: rgbaBytes,
            bytesPerRow: bytesPerRow
        )
        self.colorTexture = cTex
        self.cachedColorBytes = rgbaBytes
    }

    /// CGImage と正規化済み Disparity Float配列 (0.0=奥 ~ 1.0=手前, サイズ depthWidth x depthHeight) からテクスチャを構築
    public func loadScene(
        colorImage: CGImage,
        disparityValues: [Float],
        depthWidth: Int,
        depthHeight: Int,
        metricRange: (near: Float, far: Float) = (1.0, 12.0)
    ) throws {
        // 1. RGB MTLTexture の生成 (元画像のピクセル鮮鋭度を100%維持)
        try uploadColorTexture(colorImage)
        // 2. 深度テクスチャ & 統計 & 2層LDI構築
        try updateDepthMap(
            disparityValues: disparityValues,
            depthWidth: depthWidth,
            depthHeight: depthHeight,
            metricRange: metricRange
        )
    }

    /// 既存RGBテクスチャ・構図を保持したまま、オンデマンドで生成された深度マップのみを差し替える
    public func updateDepthMap(
        disparityValues: [Float],
        depthWidth: Int,
        depthHeight: Int,
        metricRange: (near: Float, far: Float) = (1.0, 12.0)
    ) throws {
        guard let cTex = self.colorTexture else {
            throw NSError(domain: "DepthMeshRenderer", code: -3, userInfo: [NSLocalizedDescriptionKey: "Color texture is not loaded"])
        }
        let imgW = cTex.width
        let imgH = cTex.height
        let aspect = Float(imgW) / Float(max(1, imgH))

        // Float32 Disparity MTLTexture の生成
        let dDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r32Float,
            width: depthWidth,
            height: depthHeight,
            mipmapped: false
        )
        dDesc.usage = [.shaderRead]
        dDesc.storageMode = .shared
        guard let dTex = device.makeTexture(descriptor: dDesc) else {
            throw NSError(domain: "DepthMeshRenderer", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate depth texture"])
        }
        disparityValues.withUnsafeBytes { rawPtr in
            if let base = rawPtr.baseAddress {
                dTex.replace(
                    region: MTLRegionMake2D(0, 0, depthWidth, depthHeight),
                    mipmapLevel: 0,
                    withBytes: base,
                    bytesPerRow: depthWidth * MemoryLayout<Float>.stride
                )
            }
        }
        self.depthTexture = dTex

        // 3. シーン深度統計（中央領域サンプリングで主被写体の基準視差を算出）
        let zNear = max(0.4, metricRange.near)
        let zFar = max(zNear + 0.5, metricRange.far)
        let zSubjectFront = zNear

        // 画面中央領域 (横 25%~75%, 縦 25%~75%) の Disparity を高速ストライドサンプリングして主被写体の代表深度を特定
        let yStart = Int(Float(depthHeight) * 0.25)
        let yEnd = max(yStart + 1, Int(Float(depthHeight) * 0.75))
        let xStart = Int(Float(depthWidth) * 0.25)
        let xEnd = max(xStart + 1, Int(Float(depthWidth) * 0.75))
        let stepY = max(1, (yEnd - yStart) / 64)
        let stepX = max(1, (xEnd - xStart) / 64)
        var centralSamples = [Float]()
        centralSamples.reserveCapacity(4225)
        for y in stride(from: yStart, to: yEnd, by: stepY) {
            let rowOffset = y * depthWidth
            for x in stride(from: xStart, to: xEnd, by: stepX) {
                centralSamples.append(disparityValues[rowOffset + x])
            }
        }
        centralSamples.sort()
        // 主被写体前面 (手前=0.0(黒), 奥=1.0(白) 基準: 30%パーセンタイル値。手前寄りピクセル)
        let subjectDisp: Float
        if !centralSamples.isEmpty {
            let p30Idx = min(centralSamples.count - 1, Int(Float(centralSamples.count - 1) * 0.30))
            subjectDisp = max(0.05, min(0.80, centralSamples[p30Idx]))
        } else {
            subjectDisp = 0.30
        }

        self.statistics = DepthSceneStatistics(
            zNear: zNear,
            zFar: zFar,
            zSubjectFront: zSubjectFront,
            subjectDisparity: subjectDisp,
            imageAspect: aspect,
            imageWidth: imgW,
            imageHeight: imgH
        )

        let halfW = 0.5 * zSubjectFront
        let halfH = halfW / max(0.1, aspect)
        self.boundingBox = MetalBoundingBox(
            minPoint: SIMD3<Float>(-halfW, -halfH, zNear),
            maxPoint: SIMD3<Float>(+halfW, +halfH, zFar)
        )

        // 4. PDF第6章準拠: まず即座の Push-Pull で 120fps 表示用ベースラインを構築
        destroy()
        let isPanoAspect = (aspect >= 1.7 && aspect <= 2.3)
        if cachedColorBytes.count == imgW * imgH * 4 {
            buildTwoLayerLDI(
                colorBytes: cachedColorBytes,
                imgW: imgW,
                imgH: imgH,
                disparityValues: disparityValues,
                depthWidth: depthWidth,
                depthHeight: depthHeight,
                subjectDisp: subjectDisp,
                isPanorama: isPanoAspect
            )

            // 5. 非同期 ROI タイル高解像度 LaMa 用に作業解像度（最大長辺 1600px、約 4.3 MB）の軽量 RGB24 のみ保持
            let maxDim = max(imgW, imgH)
            let workScale: Float = maxDim > 1600 ? (1600.0 / Float(maxDim)) : 1.0
            let cpW = max(16, Int((Float(imgW) * workScale).rounded()))
            let cpH = max(16, Int((Float(imgH) * workScale).rounded()))
            var cpRGB = [UInt8](repeating: 0, count: cpW * cpH * 3)
            for wy in 0..<cpH {
                let iy = min(imgH - 1, Int((Float(wy) + 0.5) * Float(imgH) / Float(cpH)))
                let iRow = iy * imgW
                let wRow = wy * cpW
                for wx in 0..<cpW {
                    let ix = min(imgW - 1, Int((Float(wx) + 0.5) * Float(imgW) / Float(cpW)))
                    let srcOff = (iRow + ix) * 4
                    let dstOff = (wRow + wx) * 3
                    cpRGB[dstOff + 0] = cachedColorBytes[srcOff + 0]
                    cpRGB[dstOff + 1] = cachedColorBytes[srcOff + 1]
                    cpRGB[dstOff + 2] = cachedColorBytes[srcOff + 2]
                }
            }

            let ppSnap = LDISnapshot(
                backgroundTexture: self.backgroundTexture,
                backgroundDepthTexture: self.backgroundDepthTexture,
                usesMultiLayerFGMask: false
            )
            ldiLock.lock()
            self.cleanPlateWorkRGB = cpRGB
            self.cleanPlateWorkW = cpW
            self.cleanPlateWorkH = cpH
            self.cleanPlateDepthValues = disparityValues
            self.cleanPlateDepthW = depthWidth
            self.cleanPlateDepthH = depthHeight
            self.aiLDIIsEquirectangular = isPanoAspect
            self.pushPullSnapshot = ppSnap
            self.aiLDISnapshot = nil
            self.activeSnapshot = ppSnap
            let shouldStartAI = self.aiLDIEnabled
            ldiLock.unlock()

            if shouldStartAI {
                scheduleAILDIUpgrade()
            }
        }
    }

    /// UI の「LaMa AI背景インペイント2層分離」トグルおよび 360° パノラマ状態を反映する（2段プログレッシブ・世代管理・アトミック切替）
    public func setAILDIInpaintingEnabled(_ enabled: Bool, isEquirectangular: Bool? = nil) {
        ldiLock.lock()
        let prevEnabled = self.aiLDIEnabled
        let targetEqui = isEquirectangular ?? self.aiLDIIsEquirectangular
        let equiChanged = (targetEqui != self.aiLDIIsEquirectangular)
        self.aiLDIEnabled = enabled
        self.aiLDIIsEquirectangular = targetEqui

        if !enabled {
            ldiGenerationID &+= 1
            let task = aiLDITask
            aiLDITask = nil
            activeSnapshot = pushPullSnapshot
            backgroundTexture = pushPullSnapshot.backgroundTexture
            backgroundDepthTexture = pushPullSnapshot.backgroundDepthTexture
            let cb = onCleanPlateUpdated
            ldiLock.unlock()
            task?.cancel()
            if prevEnabled != enabled {
                cb?()
            }
            return
        }

        if let cachedAI = aiLDISnapshot, aiLDISnapshotIsEquirectangular == targetEqui {
            activeSnapshot = cachedAI
            backgroundTexture = cachedAI.backgroundTexture
            backgroundDepthTexture = cachedAI.backgroundDepthTexture
            let cb = onCleanPlateUpdated
            ldiLock.unlock()
            if prevEnabled != enabled || equiChanged {
                cb?()
            }
            return
        }

        let needsRestart = equiChanged || (aiLDITask == nil)
        let hasSource = (cleanPlateWorkRGB != nil && cleanPlateDepthValues != nil)
        ldiLock.unlock()

        if needsRestart && hasSource {
            scheduleAILDIUpgrade()
        }
    }

    private func scheduleAILDIUpgrade() {
        ldiLock.lock()
        ldiGenerationID &+= 1
        let capturedGen = ldiGenerationID
        let capturedEqui = aiLDIIsEquirectangular
        let prevTask = aiLDITask
        guard let workRGB = cleanPlateWorkRGB,
              let depthVals = cleanPlateDepthValues,
              cleanPlateWorkW > 0, cleanPlateWorkH > 0,
              cleanPlateDepthW > 0, cleanPlateDepthH > 0 else {
            aiLDITask = nil
            ldiLock.unlock()
            prevTask?.cancel()
            return
        }
        let w = cleanPlateWorkW
        let h = cleanPlateWorkH
        let dw = cleanPlateDepthW
        let dh = cleanPlateDepthH
        let dev = self.device

        let task = Task.detached(priority: .userInitiated) { [weak self] in
            if Task.isCancelled { return }
            let result = StudioCleanPlateGenerator.generate(
                baseRGB: workRGB,
                width: w,
                height: h,
                depthMap: depthVals,
                depthW: dw,
                depthH: dh,
                options: StudioCleanPlateOptions(
                    useLaMa: true,
                    depthConvention: .nearIsZero,
                    isEquirectangular: capturedEqui,
                    highResTileMode: true,
                    preferredAppFolder: "PanorStereo"
                )
            )
            if Task.isCancelled { return }

            let count = result.width * result.height
            guard count > 0,
                  result.backgroundRGB.count >= count * 3,
                  result.backgroundDepth.count >= count,
                  result.holeMask.count >= count else {
                return
            }

            var bgRGBA = [UInt8](repeating: 0, count: count * 4)
            for i in 0..<count {
                let s = i * 3
                let d = i * 4
                bgRGBA[d + 0] = result.backgroundRGB[s + 0]
                bgRGBA[d + 1] = result.backgroundRGB[s + 1]
                bgRGBA[d + 2] = result.backgroundRGB[s + 2]
                bgRGBA[d + 3] = result.holeMask[i]
            }

            let bgDesc = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba8Unorm,
                width: result.width,
                height: result.height,
                mipmapped: false
            )
            bgDesc.usage = [.shaderRead]
            bgDesc.storageMode = .shared
            guard let bgTex = dev.makeTexture(descriptor: bgDesc) else { return }
            bgTex.replace(
                region: MTLRegionMake2D(0, 0, result.width, result.height),
                mipmapLevel: 0,
                withBytes: bgRGBA,
                bytesPerRow: result.width * 4
            )

            let bgDDesc = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .r32Float,
                width: result.width,
                height: result.height,
                mipmapped: false
            )
            bgDDesc.usage = [.shaderRead]
            bgDDesc.storageMode = .shared
            guard let bgDTex = dev.makeTexture(descriptor: bgDDesc) else { return }
            result.backgroundDepth.withUnsafeBytes { rawPtr in
                if let base = rawPtr.baseAddress {
                    bgDTex.replace(
                        region: MTLRegionMake2D(0, 0, result.width, result.height),
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: result.width * MemoryLayout<Float>.stride
                    )
                }
            }

            if Task.isCancelled { return }
            guard let self else { return }

            self.ldiLock.lock()
            guard !Task.isCancelled,
                  self.ldiGenerationID == capturedGen,
                  self.aiLDIEnabled,
                  self.aiLDIIsEquirectangular == capturedEqui else {
                self.ldiLock.unlock()
                return
            }
            let newSnap = LDISnapshot(
                backgroundTexture: bgTex,
                backgroundDepthTexture: bgDTex,
                usesMultiLayerFGMask: true
            )
            self.aiLDISnapshot = newSnap
            self.aiLDISnapshotIsEquirectangular = capturedEqui
            self.activeSnapshot = newSnap
            self.backgroundTexture = bgTex
            self.backgroundDepthTexture = bgDTex
            self.aiLDITask = nil
            let cb = self.onCleanPlateUpdated
            self.ldiLock.unlock()

            cb?()
        }
        aiLDITask = task
        ldiLock.unlock()
        prevTask?.cancel()
    }

    // MARK: - 2-Layer LDI Separation & Push-Pull Inpainting (PDF Chapter 6)

    private func buildTwoLayerLDI(
        colorBytes: [UInt8],
        imgW: Int,
        imgH: Int,
        disparityValues: [Float],
        depthWidth: Int,
        depthHeight: Int,
        subjectDisp: Float,
        isPanorama: Bool
    ) {
        let depthCount = depthWidth * depthHeight
        guard depthCount > 0, imgW > 0, imgH > 0 else { return }

        // 1. 前景・背景セグメンテーション閾値 (手前=0.0(黒), 奥=1.0(白) 基準)
        let splitThresh = min(0.65, max(0.20, subjectDisp + 0.16))
        self.ldiSplitThresh = splitThresh

        // 2. Push-Pull インペイント用のコンパクト作業解像度 (最大辺 512px)
        // 背景ホール充填は低周波処理のため 512px グリッドで計算し、非ホール領域および前景は
        // Metal シェーダー側でフル解像度 (4K) の colorTexture / depthTexture を直接参照することで
        // ロード時間を数秒 → 数ミリ秒へ劇的に短縮しつつ 100% のピクセル鮮鋭度を維持する
        let maxDim = max(imgW, imgH)
        let scale: Float = maxDim > 512 ? (512.0 / Float(maxDim)) : 1.0
        let workW = max(32, Int(Float(imgW) * scale))
        let workH = max(32, Int(Float(imgH) * scale))
        let workCount = workW * workH

        var workDepths = [Float](repeating: 0, count: workCount)
        var fgMask = [UInt8](repeating: 0, count: workCount)
        for wy in 0..<workH {
            let dy = min(depthHeight - 1, (wy * depthHeight) / workH)
            let dRow = dy * depthWidth
            let wRow = wy * workW
            for wx in 0..<workW {
                let dx = min(depthWidth - 1, (wx * depthWidth) / workW)
                let d = disparityValues[dRow + dx]
                workDepths[wRow + wx] = d
                if d <= splitThresh {
                    fgMask[wRow + wx] = 1
                }
            }
        }

        // 3. 分離型 1D (水平+垂直) ダイレーションによる高速穴マスク生成
        // パノラマ時は水平周期ラップ + 高緯度 sec(phi) スケーリングを適用
        let radius = 3
        var tempMask = [UInt8](repeating: 0, count: workCount)
        var holeMask = [UInt8](repeating: 0, count: workCount)
        for wy in 0..<workH {
            let wRow = wy * workW
            let hRadius: Int
            if isPanorama {
                let phi = (0.5 - (Float(wy) + 0.5) / Float(workH)) * Float.pi
                let secPhi = 1.0 / max(0.15, cos(phi))
                hRadius = min(workW / 4, max(radius, Int((Float(radius) * secPhi).rounded())))
            } else {
                hRadius = radius
            }

            for wx in 0..<workW {
                if fgMask[wRow + wx] != 0 {
                    if isPanorama {
                        for dx in -hRadius...hRadius {
                            let tx = ((wx + dx) % workW + workW) % workW
                            tempMask[wRow + tx] = 1
                        }
                    } else {
                        let x0 = max(0, wx - hRadius)
                        let x1 = min(workW - 1, wx + hRadius)
                        for tx in x0...x1 {
                            tempMask[wRow + tx] = 1
                        }
                    }
                }
            }
        }
        for wy in 0..<workH {
            let y0 = max(0, wy - radius)
            let y1 = min(workH - 1, wy + radius)
            let wRow = wy * workW
            for wx in 0..<workW {
                if tempMask[wRow + wx] != 0 {
                    for ty in y0...y1 {
                        holeMask[ty * workW + wx] = 1
                    }
                }
            }
        }

        // 4. 背景深度マップの Push-Pull インペイント (workW x workH)
        let bgDepths = Self.inpaintDepthPushPull(
            depths: workDepths,
            width: workW,
            height: workH,
            holeMask: holeMask,
            isPanorama: isPanorama
        )
        let bgDDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r32Float,
            width: workW,
            height: workH,
            mipmapped: false
        )
        bgDDesc.usage = [.shaderRead]
        bgDDesc.storageMode = .shared
        if let bgDTex = device.makeTexture(descriptor: bgDDesc) {
            bgDepths.withUnsafeBytes { rawPtr in
                if let base = rawPtr.baseAddress {
                    bgDTex.replace(
                        region: MTLRegionMake2D(0, 0, workW, workH),
                        mipmapLevel: 0,
                        withBytes: base,
                        bytesPerRow: workW * MemoryLayout<Float>.stride
                    )
                }
            }
            self.backgroundDepthTexture = bgDTex
        }

        // 5. 前景テクスチャ・前景深度テクスチャはフル解像度の元テクスチャを直接共有（メモリ消費ゼロ・即時）
        self.foregroundTexture = self.colorTexture
        self.foregroundDepthTexture = self.depthTexture

        // 6. 背景クリーンプレート (workW x workH, Alphaチャンネルに holeMask を格納) の生成
        let bgBytes = Self.inpaintColorPushPullWorkGrid(
            rgbaBytes: colorBytes,
            imgW: imgW,
            imgH: imgH,
            workW: workW,
            workH: workH,
            holeMask: holeMask,
            isPanorama: isPanorama
        )
        let bgDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: workW,
            height: workH,
            mipmapped: false
        )
        bgDesc.usage = [.shaderRead]
        bgDesc.storageMode = .shared
        if let bgTex = device.makeTexture(descriptor: bgDesc) {
            bgTex.replace(
                region: MTLRegionMake2D(0, 0, workW, workH),
                mipmapLevel: 0,
                withBytes: bgBytes,
                bytesPerRow: workW * 4
            )
            self.backgroundTexture = bgTex
        }
    }

    // MARK: - Push-Pull Inpainting Core Algorithms (Depth & Color)

    private struct DepthPixel {
        var d: Float = 0
        var w: Float = 0
    }

    private static func inpaintDepthPushPull(
        depths: [Float],
        width: Int,
        height: Int,
        holeMask: [UInt8],
        isPanorama: Bool
    ) -> [Float] {
        var basePixels = [DepthPixel](repeating: DepthPixel(), count: width * height)
        var sumD: Float = 0, sumW: Float = 0
        for i in 0..<(width * height) {
            let isHole = (holeMask[i] != 0)
            let w: Float = isHole ? 0.0 : 1.0
            let d = depths[i]
            basePixels[i] = DepthPixel(d: d, w: w)
            if !isHole {
                sumD += d
                sumW += 1.0
            }
        }
        let fallbackD = sumW > 0 ? (sumD / sumW) : 0.8

        var pyramid: [[DepthPixel]] = [basePixels]
        var pyramidW: [Int] = [width]
        var pyramidH: [Int] = [height]
        var curW = width
        var curH = height
        var curPix = basePixels

        for _ in 0..<6 {
            let nW = max(1, curW / 2)
            let nH = max(1, curH / 2)
            if nW < 2 && nH < 2 { break }

            var nextPix = [DepthPixel](repeating: DepthPixel(), count: nW * nH)
            for ny in 0..<nH {
                let sy0 = ny * 2
                let sy1 = min(curH - 1, sy0 + 1)
                for nx in 0..<nW {
                    let sx0 = nx * 2
                    let sx1 = min(curW - 1, sx0 + 1)

                    let p00 = curPix[sy0 * curW + sx0]
                    let p10 = curPix[sy0 * curW + sx1]
                    let p01 = curPix[sy1 * curW + sx0]
                    let p11 = curPix[sy1 * curW + sx1]

                    let wSum = p00.w + p10.w + p01.w + p11.w
                    if wSum > 1e-4 {
                        let dAvg = (p00.d * p00.w + p10.d * p10.w + p01.d * p01.w + p11.d * p11.w) / wSum
                        nextPix[ny * nW + nx] = DepthPixel(d: dAvg, w: min(1.0, wSum))
                    }
                }
            }
            pyramid.append(nextPix)
            pyramidW.append(nW)
            pyramidH.append(nH)
            curW = nW
            curH = nH
            curPix = nextPix
        }

        var topPix = pyramid.last!
        for i in 0..<topPix.count {
            if topPix[i].w < 0.01 {
                topPix[i] = DepthPixel(d: fallbackD, w: 1.0)
            }
        }
        pyramid[pyramid.count - 1] = topPix

        var filled = pyramid.last!
        var filledW = pyramidW.last!
        var filledH = pyramidH.last!

        for level in stride(from: pyramid.count - 2, through: 0, by: -1) {
            let targetW = pyramidW[level]
            let targetH = pyramidH[level]
            var targetPix = pyramid[level]

            for ty in 0..<targetH {
                let sy = Float(ty) * Float(filledH) / Float(targetH)
                let y0 = min(filledH - 1, max(0, Int(sy)))
                let y1 = min(filledH - 1, y0 + 1)
                let fy = sy - Float(y0)

                for tx in 0..<targetW {
                    let tidx = ty * targetW + tx
                    let tw = targetPix[tidx].w
                    if tw >= 0.999 { continue }

                    let sx = Float(tx) * Float(filledW) / Float(targetW)
                    let x0 = min(filledW - 1, max(0, Int(sx)))
                    let x1 = isPanorama ? ((x0 + 1) % filledW) : min(filledW - 1, x0 + 1)
                    let fx = sx - Float(x0)

                    let p00 = filled[y0 * filledW + x0]
                    let p10 = filled[y0 * filledW + x1]
                    let p01 = filled[y1 * filledW + x0]
                    let p11 = filled[y1 * filledW + x1]

                    let upD = (1 - fy) * ((1 - fx) * p00.d + fx * p10.d) + fy * ((1 - fx) * p01.d + fx * p11.d)
                    targetPix[tidx].d = targetPix[tidx].d * tw + upD * (1.0 - tw)
                    targetPix[tidx].w = 1.0
                }
            }
            filled = targetPix
            filledW = targetW
            filledH = targetH
        }

        var result = [Float](repeating: 0.0, count: width * height)
        for i in 0..<(width * height) {
            result[i] = filled[i].d
        }
        return result
    }

    private struct ColorPixel {
        var r: Float = 0
        var g: Float = 0
        var b: Float = 0
        var w: Float = 0
    }

    private static func inpaintColorPushPullWorkGrid(
        rgbaBytes: [UInt8],
        imgW: Int,
        imgH: Int,
        workW: Int,
        workH: Int,
        holeMask: [UInt8],
        isPanorama: Bool
    ) -> [UInt8] {
        var basePixels = [ColorPixel](repeating: ColorPixel(), count: workW * workH)
        var sumR: Float = 0, sumG: Float = 0, sumB: Float = 0, sumW: Float = 0

        for wy in 0..<workH {
            let sy = min(imgH - 1, (wy * imgH) / workH)
            let wRow = wy * workW
            let sRow = sy * imgW
            for wx in 0..<workW {
                let sx = min(imgW - 1, (wx * imgW) / workW)
                let wIdx = wRow + wx
                let sIdx = sRow + sx
                let isHole = (holeMask[wIdx] != 0)
                let wVal: Float = isHole ? 0.0 : 1.0

                let r = Float(rgbaBytes[sIdx * 4 + 0]) / 255.0
                let g = Float(rgbaBytes[sIdx * 4 + 1]) / 255.0
                let b = Float(rgbaBytes[sIdx * 4 + 2]) / 255.0

                basePixels[wIdx] = ColorPixel(r: r, g: g, b: b, w: wVal)
                if !isHole {
                    sumR += r
                    sumG += g
                    sumB += b
                    sumW += 1.0
                }
            }
        }
        let fallbackR = sumW > 0 ? (sumR / sumW) : 0.5
        let fallbackG = sumW > 0 ? (sumG / sumW) : 0.5
        let fallbackB = sumW > 0 ? (sumB / sumW) : 0.5

        var pyramid: [[ColorPixel]] = [basePixels]
        var pyramidW: [Int] = [workW]
        var pyramidH: [Int] = [workH]
        var curW = workW
        var curH = workH
        var curPix = basePixels

        for _ in 0..<6 {
            let nW = max(1, curW / 2)
            let nH = max(1, curH / 2)
            if nW < 2 && nH < 2 { break }

            var nextPix = [ColorPixel](repeating: ColorPixel(), count: nW * nH)
            for ny in 0..<nH {
                let sy0 = ny * 2
                let sy1 = min(curH - 1, sy0 + 1)
                for nx in 0..<nW {
                    let sx0 = nx * 2
                    let sx1 = min(curW - 1, sx0 + 1)

                    let p00 = curPix[sy0 * curW + sx0]
                    let p10 = curPix[sy0 * curW + sx1]
                    let p01 = curPix[sy1 * curW + sx0]
                    let p11 = curPix[sy1 * curW + sx1]

                    let wSum = p00.w + p10.w + p01.w + p11.w
                    if wSum > 1e-4 {
                        let rAvg = (p00.r * p00.w + p10.r * p10.w + p01.r * p01.w + p11.r * p11.w) / wSum
                        let gAvg = (p00.g * p00.w + p10.g * p10.w + p01.g * p01.w + p11.g * p11.w) / wSum
                        let bAvg = (p00.b * p00.w + p10.b * p10.w + p01.b * p01.w + p11.b * p11.w) / wSum
                        nextPix[ny * nW + nx] = ColorPixel(r: rAvg, g: gAvg, b: bAvg, w: min(1.0, wSum))
                    }
                }
            }
            pyramid.append(nextPix)
            pyramidW.append(nW)
            pyramidH.append(nH)
            curW = nW
            curH = nH
            curPix = nextPix
        }

        var topPix = pyramid.last!
        for i in 0..<topPix.count {
            if topPix[i].w < 0.01 {
                topPix[i] = ColorPixel(r: fallbackR, g: fallbackG, b: fallbackB, w: 1.0)
            }
        }
        pyramid[pyramid.count - 1] = topPix

        var filled = pyramid.last!
        var filledW = pyramidW.last!
        var filledH = pyramidH.last!

        for level in stride(from: pyramid.count - 2, through: 0, by: -1) {
            let targetW = pyramidW[level]
            let targetH = pyramidH[level]
            var targetPix = pyramid[level]

            for ty in 0..<targetH {
                let sy = Float(ty) * Float(filledH) / Float(targetH)
                let y0 = min(filledH - 1, max(0, Int(sy)))
                let y1 = min(filledH - 1, y0 + 1)
                let fy = sy - Float(y0)

                for tx in 0..<targetW {
                    let tidx = ty * targetW + tx
                    let tw = targetPix[tidx].w
                    if tw >= 0.999 { continue }

                    let sx = Float(tx) * Float(filledW) / Float(targetW)
                    let x0 = min(filledW - 1, max(0, Int(sx)))
                    let x1 = isPanorama ? ((x0 + 1) % filledW) : min(filledW - 1, x0 + 1)
                    let fx = sx - Float(x0)

                    let p00 = filled[y0 * filledW + x0]
                    let p10 = filled[y0 * filledW + x1]
                    let p01 = filled[y1 * filledW + x0]
                    let p11 = filled[y1 * filledW + x1]

                    let upR = (1 - fy) * ((1 - fx) * p00.r + fx * p10.r) + fy * ((1 - fx) * p01.r + fx * p11.r)
                    let upG = (1 - fy) * ((1 - fx) * p00.g + fx * p10.g) + fy * ((1 - fx) * p01.g + fx * p11.g)
                    let upB = (1 - fy) * ((1 - fx) * p00.b + fx * p10.b) + fy * ((1 - fx) * p01.b + fx * p11.b)

                    targetPix[tidx].r = targetPix[tidx].r * tw + upR * (1.0 - tw)
                    targetPix[tidx].g = targetPix[tidx].g * tw + upG * (1.0 - tw)
                    targetPix[tidx].b = targetPix[tidx].b * tw + upB * (1.0 - tw)
                    targetPix[tidx].w = 1.0
                }
            }
            filled = targetPix
            filledW = targetW
            filledH = targetH
        }

        // 作業解像度 (workW x workH) のまま出力し、Alpha に holeMask (0 or 255) を格納
        var outBytes = [UInt8](repeating: 0, count: workW * workH * 4)
        for i in 0..<(workW * workH) {
            let c = filled[i]
            outBytes[i * 4 + 0] = UInt8(clamping: Int((c.r * 255.0).rounded()))
            outBytes[i * 4 + 1] = UInt8(clamping: Int((c.g * 255.0).rounded()))
            outBytes[i * 4 + 2] = UInt8(clamping: Int((c.b * 255.0).rounded()))
            outBytes[i * 4 + 3] = (holeMask[i] != 0) ? 255 : 0
        }
        return outBytes
    }

    public enum StereoEyeMode: Sendable {
        case center2D
        case leftEye
        case rightEye
        case sideBySide
    }

    public func render(
        viewports: [MetalViewportDescriptor],
        colorTexture targetColorTexture: MTLTexture,
        depthTexture targetDepthTexture: MTLTexture?,
        depthParams: DepthParameters,
        lighting: MetalLightingParameters?,
        portraitDepthMode: Bool = false,
        stereoBase: Float = 12.0,
        stereoWindow: Float = -24.0,
        swapEyes: Bool = false,
        stereoEyeMode: StereoEyeMode = .center2D,
        cameraMotionX: Float = 0.0,
        cameraMotionY: Float = 0.0,
        cameraZoom: Float = 1.0,
        cameraPanX: Float = 0.0,
        cameraPanY: Float = 0.0,
        cameraRoll: Float = 0.0,
        cameraFlatPanX: Float? = nil,
        cameraFlatPanY: Float? = nil,
        to commandBuffer: MTLCommandBuffer
    ) -> Bool {
        guard let colorTexture,
              let depthTexture,
              let opaquePipelineState,
              let depthStencilState else {
            return false
        }

        let rpd = MTLRenderPassDescriptor()
        rpd.colorAttachments[0].texture = targetColorTexture
        rpd.colorAttachments[0].loadAction = .clear
        rpd.colorAttachments[0].storeAction = .store
        rpd.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)

        if let targetDepthTexture {
            rpd.depthAttachment.texture = targetDepthTexture
            rpd.depthAttachment.loadAction = .clear
            rpd.depthAttachment.storeAction = .store
            rpd.depthAttachment.clearDepth = 1.0
        }

        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: rpd) else {
            return false
        }
        encoder.label = "DepthMaker Direct DIBR Pass"
        encoder.setDepthStencilState(depthStencilState)
        encoder.setCullMode(.none)

        // DepthMakerMac (depthto3d.js) 完全一致のパラメータ計算:
        // ・divd = parseInt(stereoBase / 2.0)
        // ・fcus = stereoWindow / 255.0 (初期値 0.0 で手前=0.0(黒)がゼロ視差面に完全接地)
        // ・leftEye / 左画面 = -divd, rightEye / 右画面 = +divd
        let divd = (max(0.0, stereoBase) / 2.0) * max(0.1, depthParams.depthScale)
        let fcus = stereoWindow / 255.0

        let swapSign: Float = swapEyes ? -1.0 : 1.0

        // 2層LDIの適用判定: 輪郭保護ON（または差動ドローンオービット有効時）かつ Mode 1 (2層LDI補完) かつ 2層テクスチャ生成済み
        let forceEdgeProtect = depthParams.enableEdgeProtection || abs(depthParams.droneDolly) > 0.01
        let useTwoLayerLDI = forceEdgeProtect && (depthParams.edgeProtectionMode == 1) && hasTwoLayerLDI

        for (vpIndex, vpDesc) in viewports.enumerated() {
            encoder.setViewport(vpDesc.viewport)

            let vpW = max(1.0, Float(vpDesc.viewport.width))
            let vpH = max(1.0, Float(vpDesc.viewport.height))
            let vpAspect = vpW / vpH
            let imgAspect = statistics?.imageAspect ?? (Float(colorTexture.width) / Float(max(1, colorTexture.height)))

            // ビューポート種別に応じた視差係数 (coff) の設定:
            // DepthMakerMac (depthto3d.js: var swap = true) と 100% 同一の符号規約:
            // ・左目 (colorL / 左画面 render0): +divd * swapSign
            // ・右目 (colorR / 右画面 render):  -divd * swapSign
            // ・2D (正面): 0.0
            let effectiveCoff: Float
            switch stereoEyeMode {
            case .center2D:
                effectiveCoff = 0.0
            case .leftEye:
                effectiveCoff = +divd * swapSign
            case .rightEye:
                effectiveCoff = -divd * swapSign
            case .sideBySide:
                effectiveCoff = (vpIndex == 0) ? (+divd * swapSign) : (-divd * swapSign)
            }

            let isPano = depthParams.isPanoramaMode
            var baseUniforms = ShaderUniforms(
                coff: effectiveCoff,
                fcus: fcus,
                gamma: depthParams.gamma,
                contrast: depthParams.contrast,
                invertDepth: depthParams.invertDepth ? 1 : 0,
                edgeProtectionMode: UInt32(depthParams.edgeProtectionMode),
                visualizationMode: UInt32(depthParams.visualizationMode),
                edgeSoftness: depthParams.edgeSoftness,
                portraitDepthMode: portraitDepthMode ? 1 : 0,
                camMotionX: cameraMotionX,
                camMotionY: cameraMotionY,
                camZoom: cameraZoom,
                camPanX: cameraPanX,
                camPanY: cameraPanY,
                camRoll: cameraRoll,
                vpAspect: vpAspect,
                imgAspect: imgAspect,
                enableEdgeProtection: forceEdgeProtect ? 1 : 0,
                layerPass: 0,
                aspectFillMode: depthParams.aspectFillMode ? 1 : 0,
                pad2: ldiSplitThresh,
                isPanoramaMode: isPano ? 1 : 0,
                fovDegrees: depthParams.fovDegrees,
                ipdMeters: 0.065,
                panoDistance: depthParams.panoramaDistance,
                panoProjection: UInt32(depthParams.panoramaProjection),
                enableNadirProtection: depthParams.enableNadirProtection ? 1 : 0,
                nadirCutoffDegrees: depthParams.nadirCutoffDegrees,
                isEquirectangularOutput: depthParams.isEquirectangularOutput ? 1 : 0,
                toPanoProjection: UInt32(depthParams.toPanoramaProjection),
                projectionBlend: depthParams.projectionBlend,
                panoramaMix: depthParams.panoramaMix,
                flatZoomScale: depthParams.flatZoomScale,
                flatPanX: cameraFlatPanX ?? cameraPanX,
                flatPanY: cameraFlatPanY ?? cameraPanY,
                droneDolly: depthParams.droneDolly,
                crystalBallIntensity: depthParams.crystalBallIntensity
            )

            // 排他ロック下で現在の LDI スナップショットを 1 回だけアトミック取得
            let ldiSnap: LDISnapshot = ldiLock.withLock { activeSnapshot }
            baseUniforms.usesMultiLayerFGMask = ldiSnap.usesMultiLayerFGMask ? 1 : 0

            if useTwoLayerLDI,
               let bgTex = ldiSnap.backgroundTexture,
               let bgDepth = ldiSnap.backgroundDepthTexture,
               let fgTex = foregroundTexture,
               let fgDepth = foregroundDepthTexture,
               let alphaPipeline = alphaBlendPipelineState {
                // --- PDF第6章準拠: 真の2層LDIパイプライン (4Kフル解像度 × GPUハイブリッド合成) ---
                // パス 1: クリーンプレート背景描画 (奥の視差でワーピング。holeMask外は4K原画、hole内はインペイント背景を合成)
                encoder.setRenderPipelineState(opaquePipelineState)
                encoder.setFragmentTexture(colorTexture, index: 0)
                encoder.setFragmentTexture(bgDepth, index: 1)
                encoder.setFragmentTexture(bgTex, index: 2)
                encoder.setFragmentTexture(bgDepth, index: 3)
                baseUniforms.layerPass = 2
                encoder.setFragmentBytes(&baseUniforms, length: MemoryLayout<ShaderUniforms>.stride, index: 0)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)

                // パス 2: 前景RGBAレイヤー描画 (手前の視差でワーピング + GPU動的前景マスク + Premultiplied Alpha合成)
                encoder.setRenderPipelineState(alphaPipeline)
                encoder.setFragmentTexture(fgTex, index: 0)
                encoder.setFragmentTexture(fgDepth, index: 1)
                encoder.setFragmentTexture(bgTex, index: 2)
                encoder.setFragmentTexture(bgDepth, index: 3)
                baseUniforms.layerPass = 1
                encoder.setFragmentBytes(&baseUniforms, length: MemoryLayout<ShaderUniforms>.stride, index: 0)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            } else {
                // --- 通常 / 単層パイプライン (ソフト連続 / 境界ブラー / 保護OFF) ---
                encoder.setRenderPipelineState(opaquePipelineState)
                encoder.setFragmentTexture(colorTexture, index: 0)
                encoder.setFragmentTexture(depthTexture, index: 1)
                encoder.setFragmentTexture(colorTexture, index: 2)
                encoder.setFragmentTexture(depthTexture, index: 3)
                baseUniforms.layerPass = 0
                encoder.setFragmentBytes(&baseUniforms, length: MemoryLayout<ShaderUniforms>.stride, index: 0)
                encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
            }
        }

        encoder.endEncoding()
        return true
    }

    // MARK: - Embedded Metal Shader Source

    private static let metalShaderSource = """
    #include <metal_stdlib>
    using namespace metal;

    struct DepthShaderUniforms {
        float coff;
        float fcus;
        float gamma;
        float contrast;
        uint invertDepth;
        uint edgeProtectionMode;
        uint visualizationMode;
        float edgeSoftness;
        uint portraitDepthMode;
        float camMotionX;
        float camMotionY;
        float camZoom;
        float camPanX;
        float camPanY;
        float camRoll;
        float vpAspect;
        float imgAspect;
        uint enableEdgeProtection;
        uint layerPass;
        uint aspectFillMode;
        float pad2;
        uint isPanoramaMode;
        float fovDegrees;
        float ipdMeters;
        float panoDistance;
        uint panoProjection;
        uint enableNadirProtection;
        float nadirCutoffDegrees;
        uint isEquirectangularOutput;
        uint toPanoProjection;
        float projectionBlend;
        float panoramaMix;
        float flatZoomScale;
        float flatPanX;
        float flatPanY;
        float droneDolly;
        float crystalBallIntensity;
        uint usesMultiLayerFGMask;
    };

    struct VertexOut {
        float4 position [[position]];
        float2 uv;
    };

    // 平面表示用 UV 計算ヘルパー（平面展開図 ⇄ パノラマ モーフィング共用）
    static inline float2 computeFlatImageUV(float2 uv, constant DepthShaderUniforms &u) {
        float2 p = float2((uv.x - 0.5f) * u.vpAspect, uv.y - 0.5f);
        if (abs(u.camRoll) > 0.0001f) {
            float c = cos(u.camRoll);
            float s = sin(u.camRoll);
            p = float2(p.x * c - p.y * s, p.x * s + p.y * c);
        }
        float fitScale = 1.0f;
        if (u.aspectFillMode != 0) {
            fitScale = (u.vpAspect > u.imgAspect) ? (u.imgAspect / u.vpAspect) : 1.0f;
        } else {
            fitScale = (u.vpAspect > u.imgAspect) ? 1.0f : (u.imgAspect / u.vpAspect);
        }
        float2 pImg = (p * fitScale) / max(0.05f, u.camZoom * u.flatZoomScale);
        return float2(pImg.x / u.imgAspect - u.flatPanX, pImg.y + u.flatPanY) + float2(0.5f, 0.5f);
    }

    // パノラマ投影方向（Gururin 準拠 BackSide 球面単一投影 ＋ 表裏デュアル水晶玉モード対応）計算ヘルパー
    static inline void evalPanoramaDirection(
        uint proj,
        float2 scr,
        float halfFovRad,
        float D,
        float camRoll,
        float pitch,
        float cY,
        float sY,
        float3 dWorld,
        float crystalIntensity,
        float stereoCoff,
        thread float3 &outEquiDir,
        thread float &outAlpha,
        thread float3 &outGlassGlow,
        thread float &outGlassAlpha
    ) {
        outGlassGlow = float3(0.0f);
        outGlassAlpha = 0.0f;
        if (D < 0.005f) {
            outEquiDir = dWorld;
            outAlpha = 1.0f;
        } else {
            float3 cLocal = float3(0.0f, 0.0f, D);
            float3 c1 = cLocal;
            if (abs(camRoll) > 0.0001f) {
                float cR = cos(camRoll);
                float sR = sin(camRoll);
                c1 = float3(cLocal.x * cR - cLocal.y * sR, cLocal.x * sR + cLocal.y * cR, cLocal.z);
            }
            float3 c2 = c1;
            if (abs(pitch) > 0.0001f) {
                float cP = cos(pitch);
                float sP = sin(pitch);
                c2 = float3(c1.x, c1.y * cP - c1.z * sP, c1.y * sP + c1.z * cP);
            }
            float3 cWorld = float3(c2.x * cY - c2.z * sY, c2.y, c2.x * sY + c2.z * cY);

            float b = dot(cWorld, dWorld);
            float c = dot(cWorld, cWorld) - 1.0f;
            float delta = b * b - c;

            if (D < 1.0f) {
                float t = -b + sqrt(max(0.0f, delta));
                outEquiDir = normalize(cWorld + t * dWorld);
                outAlpha = 1.0f;
            } else {
                if (delta < 0.0f) {
                    outEquiDir = dWorld;
                    outAlpha = 0.0f;
                    return;
                }
                float sqrtDelta = sqrt(delta);
                float tFar  = -b + sqrtDelta;
                if (tFar < 0.0f) {
                    outEquiDir = dWorld;
                    outAlpha = 0.0f;
                    return;
                }
                float3 pFar = normalize(cWorld + tFar * dWorld);
                outAlpha = clamp(sqrtDelta * 35.0f, 0.0f, 1.0f);

                // 表裏デュアル水晶玉モード (tNear 手前球面ガラス殻 ＋ 光学屈折)
                if (crystalIntensity > 0.001f) {
                    float tNear = -b - sqrtDelta;
                    if (tNear > 0.0f) {
                        float3 pNear = normalize(cWorld + tNear * dWorld);
                        float3 N = pNear;
                        float3 V = -dWorld;
                        float ndotv = clamp(dot(N, V), 0.0f, 1.0f);

                        // 1. ガラス球によるレンズ屈折 (内部の360°世界を球面レンズ状に湾曲)
                        float iorInv = 1.0f / (1.0f + 0.24f * crystalIntensity);
                        float3 dRefract = refract(dWorld, N, iorInv);
                        if (length(dRefract) > 0.001f) {
                            dRefract = normalize(dRefract);
                            float tExit = max(0.0f, -2.0f * dot(pNear, dRefract));
                            float3 pRefractFar = normalize(pNear + tExit * dRefract);
                            pFar = normalize(mix(pFar, pRefractFar, clamp(crystalIntensity, 0.0f, 1.0f)));
                        }

                        // 2. 手前球面ガラスの立体視差オフセット (両眼でガラス殻が手前にぷっくり膨らむ)
                        //    ndotv=1.0(球の頂点)が最前面(-視差)、ndotv=0.0(縁)が奥側になるようにカメラ空間右方向へ微小シフト
                        float3 camRight = normalize(float3(cY, 0.0f, -sY));
                        float stereoEyeShift = stereoCoff * 0.0022f * (ndotv - 0.15f) * crystalIntensity;
                        float3 dStereo = normalize(dWorld + camRight * stereoEyeShift);
                        float bS = dot(cWorld, dStereo);
                        float deltaS = max(0.0f, bS * bS - c);
                        float tNearS = -bS - sqrt(deltaS);
                        float3 Ns = normalize(cWorld + max(0.001f, tNearS) * dStereo);
                        float3 Vs = -dStereo;
                        float ndotvS = clamp(dot(Ns, Vs), 0.0f, 1.0f);

                        // 3. フレネル反射リム + スタジオライト・スペキュラハイライト (カメラ追従ライティング)
                        float fresnel = pow(1.0f - ndotvS, 3.2f);
                        float3 camUp = normalize(cross(dWorld, camRight));
                        float3 keyLightDir = normalize(camRight * -0.55f + camUp * -0.65f - dWorld * 0.52f);
                        float3 rimLightDir = normalize(camRight * 0.65f + camUp * 0.55f - dWorld * 0.35f);
                        float3 R = reflect(-Vs, Ns);
                        float specKey = pow(max(0.0f, dot(R, keyLightDir)), 52.0f);
                        float specSoft = pow(max(0.0f, dot(R, keyLightDir)), 10.0f) * 0.14f;
                        float specRim = pow(max(0.0f, dot(R, rimLightDir)), 28.0f) * 0.45f;

                        // 水晶玉らしい透明感のあるシアン〜ホワイトの光沢と縁取り
                        float3 rimColor = float3(0.72f, 0.90f, 1.00f) * (fresnel * 0.68f);
                        float3 specColor = float3(1.00f, 0.99f, 0.97f) * (specKey * 0.95f + specSoft + specRim);
                        outGlassGlow = (rimColor + specColor) * clamp(crystalIntensity, 0.0f, 1.5f) * outAlpha;
                        outGlassAlpha = clamp((fresnel * 0.35f + specKey * 0.85f) * crystalIntensity, 0.0f, 0.9f);
                    }
                }
                outEquiDir = pFar;
            }
        }
    }

    // Google Turbo カラーマップ近似関数 (デプスマップ可視化用)
    static inline float3 turboColormap(float x) {
        float t = clamp(x, 0.0f, 1.0f);
        const float4 kRedVec4 = float4(0.13572138f, 4.61539260f, -42.66032258f, 132.13108234f);
        const float4 kGreenVec4 = float4(0.09140261f, 2.19418839f, 4.84296658f, -14.18503333f);
        const float4 kBlueVec4 = float4(0.10667330f, 12.64194608f, -60.58204836f, 110.36276771f);
        const float2 kRedVec2 = float2(-152.94239396f, 59.28637943f);
        const float2 kGreenVec2 = float2(4.27729857f, 2.82956604f);
        const float2 kBlueVec2 = float2(-89.90310912f, 27.34824973f);

        float4 v4 = float4(1.0f, t, t * t, t * t * t);
        float2 v2 = v4.zw * v4.z;
        return clamp(float3(
            dot(v4, kRedVec4) + dot(v2, kRedVec2),
            dot(v4, kGreenVec4) + dot(v2, kGreenVec2),
            dot(v4, kBlueVec4) + dot(v2, kBlueVec2)
        ), 0.0f, 1.0f);
    }

    // 深度値のトーンカーブ補正（ガンマ ＆ 滑らかS字コントラスト：端点を保持し白飛び・黒潰れを防止）
    static inline float applyDepthToneCurve(float d, float gamma, float contrast) {
        float val = clamp(d, 0.0f, 1.0f);
        if (abs(gamma - 1.0f) > 0.001f) {
            val = pow(max(0.0001f, val), clamp(gamma, 0.25f, 2.50f));
        }
        if (abs(contrast) > 0.001f) {
            if (contrast > 0.0f) {
                float s1 = val * val * (3.0f - 2.0f * val);
                float s2 = s1 * s1 * (3.0f - 2.0f * s1);
                float target = mix(s1, s2, 0.5f);
                val = mix(val, target, clamp(contrast, 0.0f, 0.85f));
            } else {
                float flat = 0.5f + (val - 0.5f) * 0.45f;
                val = mix(val, flat, clamp(-contrast, 0.0f, 0.85f));
            }
        }
        return clamp(val, 0.0f, 1.0f);
    }

    // 深度値の正規化 (0.0=最前面/手前, 1.0=最奥/無限遠)
    static inline float getNormDepth(float rawD, float vers, float gamma = 1.0f, float contrast = 0.0f) {
        float invD = (1.0f - vers) * rawD + vers * (1.0f - rawD);
        return applyDepthToneCurve(invD, gamma, contrast);
    }

    // 前バージョン（クラシック）: 単純20ステップ・レイマーチング (保護なし)
    static inline float2 depthMakerTexArrClassic(
        float2 uv,
        float coff,
        float fcus,
        float vers,
        float gamma,
        float contrast,
        texture2d<float, access::sample> depthTex,
        sampler s
    ) {
        if (abs(coff) < 0.0001f) {
            return uv;
        }
        float sn = sign(coff);
        float d1 = 0.0f;
        float d3 = fcus * 0.001f * coff;
        float xtmp = 0.0f;
        float xin = uv.x - d3;
        for (float i = 0.0f; i < 20.0f; i += 1.0f) {
            float rawD = depthTex.sample(s, float2(clamp(xin, 0.0f, 1.0f), uv.y)).r;
            d1 = getNormDepth(rawD, vers, gamma, contrast) * 0.001f * coff;
            xtmp = max(0.0f, sn * (uv.x - (xin - d1 + d3)));
            xin = xin + sign(xtmp) * (0.001f * coff) / 20.0f;
        }
        xtmp = uv.x + d1 - d3;
        return float2(clamp(xtmp, 0.0f, 1.0f), uv.y);
    }

    // オクルージョン境界・ディソクルージョン保護付き高密度 DIBR レイマーチング
    // クラシック漸化式と100%完全一致の幾何計算を維持しつつ、
    // 滑らかなバイリニアサンプリングでモアレ・等高線段差を根絶
    static inline float2 depthMakerTexArrGuarded(
        float2 uv,
        float coff,
        float fcus,
        float vers,
        float zoom,
        float gamma,
        float contrast,
        texture2d<float, access::sample> depthTex,
        sampler s
    ) {
        if (abs(coff) < 0.0001f) {
            return uv;
        }
        float sn = sign(coff);
        float d1 = 0.0f;
        float d3 = fcus * 0.001f * coff;
        float xtmp = 0.0f;

        // ズーム倍率に合わせて 32〜48 ステップで滑らかに探索
        int numSteps = clamp(int(32.0f + zoom * 1.5f), 32, 48);
        float fNumSteps = float(numSteps);
        float step = (0.001f * coff) / fNumSteps;
        float xin = uv.x - d3;

        for (int i = 0; i < 48; i++) {
            if (i >= numSteps) break;
            // 滑らかなバイリニアサンプリングでモアレ・等高線段差を根絶
            float rawD = depthTex.sample(s, float2(clamp(xin, 0.0f, 1.0f), uv.y)).r;
            d1 = getNormDepth(rawD, vers, gamma, contrast) * 0.001f * coff;
            xtmp = max(0.0f, sn * (uv.x - (xin - d1 + d3)));
            xin = xin + sign(xtmp) * step;
        }
        xtmp = uv.x + d1 - d3;
        return float2(clamp(xtmp, 0.0f, 1.0f), uv.y);
    }

    // パノラマ全天球 ODS 専用: 境界オクルージョン保護付き高精度レイマーチング (DIBR)
    // 360° 水平シームレス wrap (fract) および Smoothstep 極減衰 + Nadir保護による特異点・三脚破綻根絶
    static inline float2 depthMakerPanorama(
        float2 basePanoUV,
        float totalCoff,
        float fcus,
        float vers,
        float gamma,
        float contrast,
        float stereoAtten,
        texture2d<float, access::sample> depthTex,
        sampler panoSampler
    ) {
        if (abs(totalCoff) < 0.0001f || stereoAtten < 0.0001f) {
            return basePanoUV;
        }

        // 人間工学・パーシバル快適帯域（視差角 約1.0度以内）に最適化されたスケール係数
        // stereoAtten (極キャップ Smoothstep 減衰 × 天底三脚マスク減衰) で安全に減衰
        float maxPanoDisp = 0.00022f * totalCoff * stereoAtten;
        float sn = sign(maxPanoDisp);

        float d1 = 0.0f;
        float d3 = fcus * maxPanoDisp;
        float xtmp = 0.0f;

        const int kSteps = 32;
        float step = maxPanoDisp / float(kSteps);
        float xin = basePanoUV.x - d3;

        for (int i = 0; i < kSteps; i++) {
            float uSample = fract(xin);
            float rawD = depthTex.sample(panoSampler, float2(uSample, basePanoUV.y)).r;
            d1 = getNormDepth(rawD, vers, gamma, contrast) * maxPanoDisp;
            xtmp = max(0.0f, sn * (basePanoUV.x - (xin - d1 + d3)));
            xin = xin + sign(xtmp) * step;
        }

        xtmp = basePanoUV.x + d1 - d3;
        return float2(fract(xtmp), basePanoUV.y);
    }

    vertex VertexOut depthMeshVertex(
        uint vid [[vertex_id]]
    ) {
        // スクリーン全体を覆うクワッド (6頂点、2三角形)
        float2 positions[6] = {
            float2(-1.0f, -1.0f),
            float2( 1.0f, -1.0f),
            float2(-1.0f,  1.0f),
            float2(-1.0f,  1.0f),
            float2( 1.0f, -1.0f),
            float2( 1.0f,  1.0f)
        };
        float2 uvs[6] = {
            float2(0.0f, 1.0f),
            float2(1.0f, 1.0f),
            float2(0.0f, 0.0f),
            float2(0.0f, 0.0f),
            float2(1.0f, 1.0f),
            float2(1.0f, 0.0f)
        };
        VertexOut out;
        out.position = float4(positions[vid], 0.0f, 1.0f);
        out.uv = uvs[vid];
        return out;
    }

    fragment float4 depthMeshFragment(
        VertexOut in [[stage_in]],
        texture2d<float, access::sample> colorTex [[texture(0)]],
        texture2d<float, access::sample> depthTex [[texture(1)]],
        texture2d<float, access::sample> bgCleanTex [[texture(2)]],
        texture2d<float, access::sample> bgDepthTex [[texture(3)]],
        constant DepthShaderUniforms &u [[buffer(0)]]
    ) {
        constexpr sampler colorSampler(coord::normalized, address::clamp_to_edge, filter::linear);
        constexpr sampler panoSampler(coord::normalized, address::repeat, filter::linear);

        float vers = float(u.invertDepth);

        // =====================================================================
        // 360° 全天球パノラマ表示モード (Gururin 完全互換 + 3D ODS 立体視 + モーフィング対応)
        // =====================================================================
        if (u.isEquirectangularOutput != 0 || (u.isPanoramaMode != 0 && u.panoramaMix > 0.0001f) || u.panoramaMix > 0.0001f) {
            float D = 0.0f;
            float sphereAlpha = 1.0f;
            float phi;
            float2 basePanoUV;
            float2 viewScr = float2(0.0f, 0.0f);
            float3 glassGlow = float3(0.0f);
            float glassAlpha = 0.0f;

            if (u.isEquirectangularOutput != 0) {
                // 直接 2:1 Equirectangular 全天球 ODS 出力パス
                basePanoUV = in.uv;
                phi = (0.5f - in.uv.y) * 3.141592653589793f;
            } else {
            // 1. 画面中心 (0, 0) を原点とするアスペクト比対応の正規化ビューポート座標
            float2 scr = float2((in.uv.x - 0.5f) * u.vpAspect, 0.5f - in.uv.y);
            viewScr = scr;

            // 2. 視野角 (FOV: 1.0° ~ 179.0° のフルレンジ) から焦点距離を算出 (Gururin PerspectiveCamera 準拠)
            float baseFov = (u.fovDegrees >= 1.0f) ? u.fovDegrees : 120.0f;
            float effFov = clamp(baseFov, 1.0f, 179.0f);
            float halfFovRad = effFov * 0.5f * (3.141592653589793f / 180.0f);
            float f = 0.5f / tan(halfFovRad);

            // 3. 未回転のカメラ光線ベクトル (右手系: 正面 -Z, 上 +Y, 右 +X)
            float3 dLocal = normalize(float3(scr.x, scr.y, -f));

            // 4. カメラ剛体回転（Roll -> Pitch -> Yaw）
            // (a) ロール回転 (Z軸)
            float3 d1 = dLocal;
            if (abs(u.camRoll) > 0.0001f) {
                float cR = cos(u.camRoll);
                float sR = sin(u.camRoll);
                d1 = float3(dLocal.x * cR - dLocal.y * sR, dLocal.x * sR + dLocal.y * cR, dLocal.z);
            }

            // (b) ピッチ回転 (上下チルト X軸回転: フルレンジ 360° 縦回転対応)
            // camPanY: ドラッグ/設定によるチルト。上下 360° 止まらずに完全周回
            float pitch = -u.camPanY * 3.141592653589793f;
            float3 d2 = d1;
            if (abs(pitch) > 0.0001f) {
                float cP = cos(pitch);
                float sP = sin(pitch);
                d2 = float3(d1.x, d1.y * cP - d1.z * sP, d1.y * sP + d1.z * cP);
            }

            // (c) ヨー回転 (水平360°全方位見回し Y軸回転)
            // camPanX: 水平ドラッグによる方位角回転 (Gururin 準拠の自然な見回し方向)
            float yaw = u.camPanX * (2.0f * 3.141592653589793f);
            float cY = cos(yaw);
            float sY = sin(yaw);
            float3 dWorld = normalize(float3(d2.x * cY - d2.z * sY, d2.y, d2.x * sY + d2.z * cY));

            // 5. カメラ距離・投影方式 (Gururin 球半径500基準 -> 正規化半径1.0へ換算)
            D = max(0.0f, u.panoDistance / 500.0f);
            float3 pEqui;
            evalPanoramaDirection(0u, scr, halfFovRad, D, u.camRoll, pitch, cY, sY, dWorld, u.crystalBallIntensity, u.coff, pEqui, sphereAlpha, glassGlow, glassAlpha);

            if (sphereAlpha <= 0.0001f && u.panoramaMix >= 0.9999f) {
                return (u.portraitDepthMode != 0) ? float4(0.0f, 0.0f, 0.0f, 1.0f) : float4(0.0f, 0.0f, 0.0f, 0.0f);
            }

            // 6. 球面交点 pEqui から Equirectangular (方位角 theta, 仰角 phi) への変換
            float theta = atan2(pEqui.x, -pEqui.z); // [-PI, PI]
            phi = asin(clamp(pEqui.y, -1.0f, 1.0f)); // [-PI/2, PI/2]

            // UV 座標 (横方向はシームレスに 0.0〜1.0 でループ wrap)
            float uCoord = fract((theta / (2.0f * 3.141592653589793f)) + 0.5f);
            float vCoord = clamp(0.5f - (phi / 3.141592653589793f), 0.0f, 1.0f);
            basePanoUV = float2(uCoord, vCoord);

            // 平面展開図 (panoramaMix=0) ⇄ パノラマ (panoramaMix=1) の連続モーフィング
            if (u.panoramaMix < 0.9999f) {
                float2 flatUV = computeFlatImageUV(in.uv, u);
                float2 clampedFlat = clamp(flatUV, 0.0f, 1.0f);
                float dx = fract(basePanoUV.x - clampedFlat.x + 0.5f) - 0.5f;
                basePanoUV.x = fract(clampedFlat.x + dx * u.panoramaMix);

                // クランプ前の生 flatUV.y から補間し、シート境界外を閉じることで透けた段差を防ぐ
                float morphY = mix(flatUV.y, basePanoUV.y, u.panoramaMix);
                basePanoUV.y = clamp(morphY, 0.0f, 1.0f);
                phi = (0.5f - basePanoUV.y) * 3.141592653589793f;

                float aa = 0.0015f;
                float rectMaskY = smoothstep(-aa, aa, morphY) * (1.0f - smoothstep(1.0f - aa, 1.0f + aa, morphY));
                float xAllowed = u.panoramaMix * 1.5f;
                float rectMaskX = smoothstep(-xAllowed - aa, -xAllowed + aa, flatUV.x)
                                * (1.0f - smoothstep(1.0f + xAllowed - aa, 1.0f + xAllowed + aa, flatUV.x));

                float expandedSphereAlpha = mix(1.0f, sphereAlpha, smoothstep(0.0f, 0.55f, u.panoramaMix));
                sphereAlpha = rectMaskY * rectMaskX * expandedSphereAlpha;
                if (sphereAlpha <= 0.0001f) {
                    return (u.portraitDepthMode != 0) ? float4(0.0f, 0.0f, 0.0f, 1.0f) : float4(0.0f, 0.0f, 0.0f, 0.0f);
                }
            }
            }

            // 7. ODS (全方位ステレオ) 高精度レイマーチング DIBR
            // Smoothstep 極キャップ減衰 (65°までフルステレオ維持、88°でゼロへ減衰) + 天底三脚マスク (Nadir Protection)
            float absPhi = abs(phi);
            float poleAtten = 1.0f - smoothstep(1.134464f, 1.535890f, absPhi);
            float phiDeg = phi * 57.2957795f;
            float nadirAtten = (u.enableNadirProtection != 0)
                ? smoothstep(u.nadirCutoffDegrees - 8.0f, u.nadirCutoffDegrees + 4.0f, phiDeg)
                : 1.0f;
            float stereoAtten = poleAtten * nadirAtten;

            // 2層LDI 差動ドローン・オービット時:
            // 前景パス (layerPass==1) とクリーンプレート背景パス (layerPass==2) に差動ゲインを付与し、
            // さらに画面中心からの放射状ドリー移動視差 (viewScr * droneDolly) を合成する
            float layerMotionGain = 1.0f;
            if (abs(u.droneDolly) > 0.01f) {
                if (u.layerPass == 1) {
                    layerMotionGain = 1.25f;
                } else if (u.layerPass == 2) {
                    layerMotionGain = 0.60f;
                }
            }
            float radialX = (u.isEquirectangularOutput == 0) ? (viewScr.x * u.droneDolly) : 0.0f;
            float radialY = (u.isEquirectangularOutput == 0) ? (viewScr.y * u.droneDolly) : 0.0f;

            float totalCoff = u.coff + (u.camMotionX + radialX) * layerMotionGain;
            if (u.isEquirectangularOutput == 0) {
                // モニター上のパノラマプレビュー／構図切り出し時は、広角FOVほど360°視差が画面上で圧縮されるため、
                // 45°を基準に視差を補正して平面モード (depth=20) と同等の自然な立体感を得る
                float baseFov = (u.fovDegrees >= 1.0f) ? u.fovDegrees : 120.0f;
                float effFov = clamp(baseFov, 1.0f, 179.0f);
                float fovStereoScale = clamp(effFov / 45.0f, 1.0f, 3.5f);
                totalCoff *= fovStereoScale;
            }
            float2 finalPanoUV = depthMakerPanorama(
                basePanoUV,
                totalCoff,
                u.fcus,
                vers,
                u.gamma,
                u.contrast,
                stereoAtten,
                depthTex,
                panoSampler
            );

            // 垂直視差 (Y軸スイングモーション + 放射状ドリー垂直成分)
            float totalMotionY = (u.camMotionY - radialY * 0.65f) * layerMotionGain;
            if (abs(totalMotionY) > 0.0001f) {
                float rawD = depthTex.sample(panoSampler, finalPanoUV).r;
                float normD = getNormDepth(rawD, vers, u.gamma, u.contrast);
                float yDisparity = (normD - u.fcus) * 0.00022f * totalMotionY * stereoAtten;
                finalPanoUV.y = clamp(finalPanoUV.y - yDisparity, 0.0f, 1.0f);
            }

            // 8. 球面周期境界を考慮したディソクルージョン誤差の算出
            float sampledRawD = depthTex.sample(panoSampler, finalPanoUV).r;
            float sampledNormD = getNormDepth(sampledRawD, vers, u.gamma, u.contrast);
            float maxPanoDisp = 0.00022f * totalCoff * stereoAtten;
            float expectedU = fract(finalPanoUV.x - (sampledNormD - u.fcus) * maxPanoDisp);
            float du = fract(expectedU - basePanoUV.x + 0.5f) - 0.5f;
            float occError = abs(du);
            bool isDisocclusion = (occError > 0.00077f);

            // 9. 可視化・ポートレート出力
            if (u.portraitDepthMode != 0) {
                float disp = 1.0f - sampledNormD;
                return float4(disp * sphereAlpha, disp * sphereAlpha, disp * sphereAlpha, 1.0f);
            }
            if (u.visualizationMode == 1) {
                return float4(turboColormap(1.0f - sampledNormD) * sphereAlpha, sphereAlpha);
            } else if (u.visualizationMode == 2) {
                return float4(float3(sampledNormD) * sphereAlpha, sphereAlpha);
            }

            // 10. 2層LDI クリーンプレート背景パス (layerPass == 2)
            if (u.layerPass == 2) {
                float4 origCol = colorTex.sample(panoSampler, finalPanoUV);
                float4 cleanCol = bgCleanTex.sample(panoSampler, finalPanoUV);
                float3 bgRGB = mix(origCol.rgb, cleanCol.rgb, cleanCol.a);
                bgRGB = bgRGB * (1.0f - glassAlpha * 0.22f) + glassGlow;
                return float4(bgRGB * sphereAlpha, sphereAlpha);
            }

            // 11. 2層LDI 前景オーバーレイパス (layerPass == 1, Premultiplied Alpha)
            if (u.layerPass == 1) {
                float occHoleThreshold = 0.00092f;
                float occSafeThreshold = 0.00048f;
                if (occError >= occHoleThreshold) {
                    discard_fragment();
                }

                float fgAlpha;
                if (u.usesMultiLayerFGMask != 0) {
                    float bgD = bgDepthTex.sample(panoSampler, finalPanoUV).r;
                    fgAlpha = smoothstep(0.018f, 0.055f, bgD - sampledRawD);
                } else {
                    fgAlpha = 1.0f - smoothstep(u.pad2 - 0.015f, u.pad2 + 0.015f, sampledRawD);
                }
                if (fgAlpha < 0.005f) {
                    discard_fragment();
                }

                float4 rawCol = colorTex.sample(panoSampler, finalPanoUV);
                float3 premulRGB = rawCol.rgb * fgAlpha;
                // 360° ソフト境界帯域 (fgAlpha < 0.98) の Color Unmixing（前景内部は 100% 無改変）
                if (fgAlpha < 0.98f) {
                    float3 origBg = bgCleanTex.sample(panoSampler, finalPanoUV).rgb;
                    float3 unmixedPremul = clamp(rawCol.rgb - (1.0f - fgAlpha) * origBg, float3(0.0f), float3(fgAlpha));
                    float unmixWeight = smoothstep(0.08f, 0.35f, fgAlpha) * (1.0f - smoothstep(0.85f, 0.98f, fgAlpha));
                    premulRGB = mix(premulRGB, unmixedPremul, unmixWeight);
                }
                float4 fgCol = float4(premulRGB, fgAlpha);

                if (occError > occSafeThreshold) {
                    float t = (occError - occSafeThreshold) / (occHoleThreshold - occSafeThreshold);
                    float edgeFade = 1.0f - smoothstep(0.0f, 1.0f, t);
                    fgCol *= edgeFade;
                }

                fgCol.rgb = fgCol.rgb * (1.0f - glassAlpha * 0.22f) + glassGlow * fgCol.a;
                fgCol *= sphereAlpha;
                return fgCol;
            }

            // 12. 単層パス (layerPass == 0) における輪郭オクルージョン保護統合 (panoSampler で水平リピート)
            float4 outColor = colorTex.sample(panoSampler, finalPanoUV);
            if (u.enableEdgeProtection != 0) {
                float2 texel = float2(1.0f / float(max(1u, depthTex.get_width())),
                                      1.0f / float(max(1u, depthTex.get_height())));
                if (isDisocclusion) {
                    float bgDir = (totalCoff > 0.0f) ? -1.0f : 1.0f;
                    float offsetMultiplier = clamp(occError / 0.00077f, 1.0f, 4.0f);
                    float2 bgUV = float2(fract(finalPanoUV.x + bgDir * texel.x * (4.5f * offsetMultiplier)), finalPanoUV.y);
                    outColor = colorTex.sample(panoSampler, bgUV);
                }

                if (u.edgeProtectionMode == 0) {
                    float dUp   = getNormDepth(depthTex.sample(panoSampler, float2(finalPanoUV.x, clamp(finalPanoUV.y - texel.y * 1.5f, 0.0f, 1.0f))).r, vers);
                    float dDown = getNormDepth(depthTex.sample(panoSampler, float2(finalPanoUV.x, clamp(finalPanoUV.y + texel.y * 1.5f, 0.0f, 1.0f))).r, vers);
                    float dL    = getNormDepth(depthTex.sample(panoSampler, float2(fract(finalPanoUV.x - texel.x * 2.0f), finalPanoUV.y)).r, vers);
                    float dR    = getNormDepth(depthTex.sample(panoSampler, float2(fract(finalPanoUV.x + texel.x * 2.0f), finalPanoUV.y)).r, vers);
                    float vGrad = abs(dUp - dDown);
                    float hGrad = abs(dR - dL);
                    if (vGrad > 0.03f || hGrad > 0.04f) {
                        float4 cUp   = colorTex.sample(panoSampler, float2(finalPanoUV.x, clamp(finalPanoUV.y - texel.y * 1.5f, 0.0f, 1.0f)));
                        float4 cDown = colorTex.sample(panoSampler, float2(finalPanoUV.x, clamp(finalPanoUV.y + texel.y * 1.5f, 0.0f, 1.0f)));
                        float blendW = clamp(u.edgeSoftness, 0.1f, 1.0f) * 0.55f;
                        outColor = mix(outColor, 0.5f * (cUp + cDown), blendW);
                    }
                } else if (u.edgeProtectionMode == 1) {
                    float centerD = getNormDepth(depthTex.sample(panoSampler, finalPanoUV).r, vers);
                    float dL = getNormDepth(depthTex.sample(panoSampler, float2(fract(finalPanoUV.x - texel.x * 3.0f), finalPanoUV.y)).r, vers);
                    float dR = getNormDepth(depthTex.sample(panoSampler, float2(fract(finalPanoUV.x + texel.x * 3.0f), finalPanoUV.y)).r, vers);
                    float maxD = max(dL, dR);
                    float minD = min(dL, dR);
                    if ((maxD - minD) > 0.06f && centerD < maxD - 0.02f) {
                        float dir = (dL > dR) ? -1.0f : 1.0f;
                        float4 bgTap1 = colorTex.sample(panoSampler, float2(fract(finalPanoUV.x + dir * texel.x * 3.0f), clamp(finalPanoUV.y - texel.y * 1.0f, 0.0f, 1.0f)));
                        float4 bgTap2 = colorTex.sample(panoSampler, float2(fract(finalPanoUV.x + dir * texel.x * 5.5f), finalPanoUV.y));
                        float4 bgTap3 = colorTex.sample(panoSampler, float2(fract(finalPanoUV.x + dir * texel.x * 8.0f), clamp(finalPanoUV.y + texel.y * 1.0f, 0.0f, 1.0f)));
                        float4 reconstructedBg = (bgTap1 * 0.35f + bgTap2 * 0.40f + bgTap3 * 0.25f);
                        float ldiWeight = smoothstep(0.06f, 0.22f, maxD - minD) * clamp(u.edgeSoftness, 0.2f, 1.0f);
                        outColor = mix(outColor, reconstructedBg, ldiWeight * 0.88f);
                    }
                } else if (u.edgeProtectionMode == 2) {
                    float centerD = getNormDepth(depthTex.sample(panoSampler, finalPanoUV).r, vers);
                    float4 accumColor = outColor;
                    float accumWeight = 1.0f;
                    float radius = 1.0f + u.edgeSoftness * 4.5f;

                    for (float vOffset = -4.0f; vOffset <= 4.0f; vOffset += 1.0f) {
                        if (abs(vOffset) < 0.5f) continue;
                        float tapY = finalPanoUV.y + vOffset * texel.y * (radius * 0.35f);
                        if (tapY < 0.0f || tapY > 1.0f) continue;
                        float2 tapUV = float2(finalPanoUV.x, tapY);
                        float tapD = getNormDepth(depthTex.sample(panoSampler, tapUV).r, vers);
                        float depthDiff = abs(tapD - centerD);
                        float spatialWeight = exp(-0.5f * (vOffset * vOffset) / (radius * radius * 0.25f + 0.1f));
                        float depthWeight = exp(-0.5f * (depthDiff * depthDiff) / 0.0036f);
                        float w = spatialWeight * depthWeight * 1.8f;
                        accumColor += colorTex.sample(panoSampler, tapUV) * w;
                        accumWeight += w;
                    }

                    for (float hOffset = -3.0f; hOffset <= 3.0f; hOffset += 1.0f) {
                        if (abs(hOffset) < 0.5f) continue;
                        float2 tapUV = float2(fract(finalPanoUV.x + hOffset * texel.x * (radius * 0.25f)), finalPanoUV.y);
                        float tapD = getNormDepth(depthTex.sample(panoSampler, tapUV).r, vers);
                        float depthDiff = abs(tapD - centerD);
                        float spatialWeight = exp(-0.5f * (hOffset * hOffset) / (radius * radius * 0.25f + 0.1f));
                        float depthWeight = exp(-0.5f * (depthDiff * depthDiff) / 0.0036f);
                        float w = spatialWeight * depthWeight;
                        accumColor += colorTex.sample(panoSampler, tapUV) * w;
                        accumWeight += w;
                    }

                    outColor = accumColor / max(0.0001f, accumWeight);
                }
            } else if (u.edgeProtectionMode == 2) {
                float2 texel = float2(1.0f / float(max(1u, depthTex.get_width())),
                                      1.0f / float(max(1u, depthTex.get_height())));
                float dL = depthTex.sample(panoSampler, float2(fract(finalPanoUV.x - texel.x), finalPanoUV.y)).r;
                float dR = depthTex.sample(panoSampler, float2(fract(finalPanoUV.x + texel.x), finalPanoUV.y)).r;
                float grad = abs(dR - dL);
                if (grad > 0.05f) {
                    float4 cL = colorTex.sample(panoSampler, float2(fract(finalPanoUV.x - texel.x * 1.5f), finalPanoUV.y));
                    float4 cR = colorTex.sample(panoSampler, float2(fract(finalPanoUV.x + texel.x * 1.5f), finalPanoUV.y));
                    float blurWeight = smoothstep(0.05f, 0.20f, grad) * clamp(u.edgeSoftness, 0.1f, 1.0f);
                    outColor = mix(outColor, 0.5f * (cL + cR), blurWeight * 0.65f);
                }
            }

            outColor.rgb = outColor.rgb * (1.0f - glassAlpha * 0.22f) + glassGlow;
            outColor.rgb *= sphereAlpha;
            return float4(outColor.rgb, sphereAlpha);
        }

        float2 transformedUV = computeFlatImageUV(in.uv, u);

        // 画像枠外（レターボックス／ピラーボックス余白）は背景合成用に透明出力（深度パス時は黒）
        if (transformedUV.x < 0.0f || transformedUV.x > 1.0f || transformedUV.y < 0.0f || transformedUV.y > 1.0f) {
            return (u.portraitDepthMode != 0) ? float4(0.0f, 0.0f, 0.0f, 1.0f) : float4(0.0f, 0.0f, 0.0f, 0.0f);
        }

        // 3. DIBR レイトレーシング + カメラ水平/垂直モーション合成:
        float totalCoff = u.coff + u.camMotionX;
        float2 sampleUV;

        if (u.enableEdgeProtection != 0) {
            // 新バージョン (ON): ズーム連動高密度レイマーチング (48〜72ステップ)
            sampleUV = depthMakerTexArrGuarded(
                transformedUV,
                totalCoff,
                u.fcus,
                vers,
                u.camZoom,
                u.gamma,
                u.contrast,
                depthTex,
                colorSampler
            );
        } else {
            // 前バージョン (OFF): クラシック単純探索 (保護なし)
            sampleUV = depthMakerTexArrClassic(
                transformedUV,
                totalCoff,
                u.fcus,
                vers,
                u.gamma,
                u.contrast,
                depthTex,
                colorSampler
            );
        }

        // 垂直スイング・チルト（Y軸視差）
        if (abs(u.camMotionY) > 0.0001f) {
            float rawD = depthTex.sample(colorSampler, clamp(sampleUV, 0.0f, 1.0f)).r;
            float normD = getNormDepth(rawD, vers, u.gamma, u.contrast);
            float yDisparity = (normD - u.fcus) * 0.001f * u.camMotionY;
            sampleUV.y -= yDisparity;
        }

        // 枠外クリップ
        if (sampleUV.x < 0.0f || sampleUV.x > 1.0f || sampleUV.y < 0.0f || sampleUV.y > 1.0f) {
            return float4(0.0f, 0.0f, 0.0f, 0.0f);
        }

        // 再投影一貫性チェック (Reprojection Consistency Check):
        // バックワード探索で得られた座標 sampleUV が本来投影されるべき画面位置 expectedScreenX を逆算
        // 画面位置 transformedUV.x と乖離している領域は、被写体が視差シフトして背後に開いた「真のディソクルージョンホール（穴）」
        float sampledRawD = depthTex.sample(colorSampler, sampleUV).r;
        float sampledNormD = getNormDepth(sampledRawD, vers, u.gamma, u.contrast);
        float expectedScreenX = sampleUV.x - (sampledNormD - u.fcus) * 0.001f * totalCoff;
        float occError = abs(expectedScreenX - transformedUV.x);
        bool isDisocclusion = (occError > 0.0035f);

        // 視点・アニメーション・カメラモーション連動デプスパス (立体視方式: Depth / ポートレート深度出力)
        if (u.portraitDepthMode != 0) {
            float disp = 1.0f - sampledNormD;
            float edgeMargin = 0.004f;
            float leftDist = sampleUV.x;
            float rightDist = 1.0f - sampleUV.x;
            float edgeAlpha = (u.enableEdgeProtection != 0)
                ? clamp(min(leftDist, rightDist) / edgeMargin, 0.0f, 1.0f)
                : 1.0f;
            return float4(disp * edgeAlpha, disp * edgeAlpha, disp * edgeAlpha, 1.0f);
        }

        // デプスマップ可視化モード (1: Turbo カラーマップ, 2: グレースケール深度)
        if (u.visualizationMode == 1) {
            float disp = 1.0f - sampledNormD;
            float3 turbo = turboColormap(disp);
            return float4(turbo, 1.0f);
        } else if (u.visualizationMode == 2) {
            return float4(sampledNormD, sampledNormD, sampledNormD, 1.0f);
        }

        // 2層LDIのクリーンプレート背景パス (layerPass == 2)
        // holeMask(bgCleanTex.a)の外側は4KオリジナルcolorTexそのまま、穴の内側のみPush-Pullインペイント背景を滑らかブレンド
        if (u.layerPass == 2) {
            float edgeMargin = 0.004f;
            float leftDist = sampleUV.x;
            float rightDist = 1.0f - sampleUV.x;
            float edgeAlpha = (u.enableEdgeProtection != 0)
                ? clamp(min(leftDist, rightDist) / edgeMargin, 0.0f, 1.0f)
                : 1.0f;

            float4 origCol = colorTex.sample(colorSampler, sampleUV);
            float4 cleanCol = bgCleanTex.sample(colorSampler, sampleUV);
            float3 bgRGB = mix(origCol.rgb, cleanCol.rgb, cleanCol.a);
            return float4(bgRGB * edgeAlpha, 1.0f);
        }

        // 2層LDIの前景オーバーレイパス (layerPass == 1)
        // 候補1: ディソクルージョン境界の「局所サブピクセル・フェザーリング」(1〜2px限定)
        if (u.layerPass == 1) {
            float occHoleThreshold = 0.0042f;
            float occSafeThreshold = 0.0022f;

            // 完全なディソクルージョンホール（開いた穴）には手前の被写体を絶対に上書き描画しない！
            if (occError >= occHoleThreshold) {
                discard_fragment();
            }

            // 前景アルファマスク計算（多層 LDI 時は背景クリーンプレート深度との差分で smoothstep ソフト遷移）
            float fgAlpha;
            if (u.usesMultiLayerFGMask != 0) {
                float bgD = bgDepthTex.sample(colorSampler, sampleUV).r;
                fgAlpha = smoothstep(0.018f, 0.055f, bgD - sampledRawD);
            } else {
                fgAlpha = 1.0f - smoothstep(u.pad2 - 0.015f, u.pad2 + 0.015f, sampledRawD);
            }
            if (fgAlpha < 0.005f) {
                discard_fragment();
            }

            float4 rawCol = colorTex.sample(colorSampler, sampleUV);
            float3 premulRGB = rawCol.rgb * fgAlpha;
            // 平面モード ソフト境界帯域 (fgAlpha < 0.98) の Color Unmixing（前景内部は 100% 無改変）
            if (fgAlpha < 0.98f) {
                float3 origBg = bgCleanTex.sample(colorSampler, sampleUV).rgb;
                float3 unmixedPremul = clamp(rawCol.rgb - (1.0f - fgAlpha) * origBg, float3(0.0f), float3(fgAlpha));
                float unmixWeight = smoothstep(0.08f, 0.35f, fgAlpha) * (1.0f - smoothstep(0.85f, 0.98f, fgAlpha));
                premulRGB = mix(premulRGB, unmixedPremul, unmixWeight);
            }
            float4 fgCol = float4(premulRGB, fgAlpha);

            // 境界遷移帯 (0.0022 〜 0.0042) における極めて局所的な滑らかサブピクセル・フェザーリング
            // 切り絵のような硬い輪郭を無くし、背景クリーンプレートと空気感を持ってアンチエイリアス融合
            if (occError > occSafeThreshold) {
                float t = (occError - occSafeThreshold) / (occHoleThreshold - occSafeThreshold);
                float edgeFade = 1.0f - smoothstep(0.0f, 1.0f, t);
                // Premultiplied Alpha 表現のため、RGBとAの両方にフェード率を乗算
                fgCol *= edgeFade;
            }

            return fgCol;
        }

        if (u.enableEdgeProtection != 0) {
            // 新バージョン (ON): 画面枠外の縦ストライプ完全根絶 & 左右端ソフトフェード & 各モードの保護
            if (sampleUV.x < 0.0f || sampleUV.x > 1.0f || sampleUV.y < 0.0f || sampleUV.y > 1.0f) {
                return float4(0.0f, 0.0f, 0.0f, 1.0f);
            }

            float edgeMargin = 0.004f;
            float leftDist = sampleUV.x;
            float rightDist = 1.0f - sampleUV.x;
            float edgeAlpha = clamp(min(leftDist, rightDist) / edgeMargin, 0.0f, 1.0f);

            float4 color = colorTex.sample(colorSampler, sampleUV);
            float2 texel = float2(1.0f / float(max(1u, depthTex.get_width())),
                                  1.0f / float(max(1u, depthTex.get_height())));

            // ディソクルージョンホール（開いた穴）における奥方向背景プロパゲーション:
            // 手前の被写体（黒い服）の引き伸ばしを防止し、奥側の本物の背景（木々・池）で穴を充填
            if (isDisocclusion) {
                float bgDir = (totalCoff > 0.0f) ? -1.0f : 1.0f;
                float offsetMultiplier = clamp(occError / 0.0035f, 1.0f, 4.0f);
                float2 bgUV = sampleUV + float2(bgDir * texel.x * (4.5f * offsetMultiplier), 0.0f);
                color = colorTex.sample(colorSampler, clamp(bgUV, 0.0f, 1.0f));
            }

            // 6. 輪郭オクルージョン保護モード別の精密フィルター処理
            if (u.edgeProtectionMode == 0) {
                // Mode 0: ソフト連続 (垂直チャタリング抑制 ＋ 水平ブレンド)
                float dUp   = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV - float2(0.0f, texel.y * 1.5f), 0.0f, 1.0f)).r, vers);
                float dDown = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV + float2(0.0f, texel.y * 1.5f), 0.0f, 1.0f)).r, vers);
                float dL    = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV - float2(texel.x * 2.0f, 0.0f), 0.0f, 1.0f)).r, vers);
                float dR    = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV + float2(texel.x * 2.0f, 0.0f), 0.0f, 1.0f)).r, vers);

                float vGrad = abs(dUp - dDown);
                float hGrad = abs(dR - dL);
                if (vGrad > 0.03f || hGrad > 0.04f) {
                    float4 cUp   = colorTex.sample(colorSampler, clamp(sampleUV - float2(0.0f, texel.y * 1.5f), 0.0f, 1.0f));
                    float4 cDown = colorTex.sample(colorSampler, clamp(sampleUV + float2(0.0f, texel.y * 1.5f), 0.0f, 1.0f));
                    float blendW = clamp(u.edgeSoftness, 0.1f, 1.0f) * 0.55f;
                    color = mix(color, 0.5f * (cUp + cDown), blendW);
                }
            } else if (u.edgeProtectionMode == 1) {
                // Mode 1: 2層LDI補完 (Layered Depth Image Inpainting エミュレーション: 2D背景サンプリング)
                float centerD = getNormDepth(depthTex.sample(colorSampler, sampleUV).r, vers);
                float dL = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV - float2(texel.x * 3.0f, 0.0f), 0.0f, 1.0f)).r, vers);
                float dR = getNormDepth(depthTex.sample(colorSampler, clamp(sampleUV + float2(texel.x * 3.0f, 0.0f), 0.0f, 1.0f)).r, vers);
                float maxD = max(dL, dR);
                float minD = min(dL, dR);
                if ((maxD - minD) > 0.06f && centerD < maxD - 0.02f) {
                    float dir = (dL > dR) ? -1.0f : 1.0f;
                    // 水平＋垂直の微小2Dオフセットでスダレ横線の複製を防止し、自然な背景色で穴を充填
                    float4 bgTap1 = colorTex.sample(colorSampler, clamp(sampleUV + float2(dir * texel.x * 3.0f, -texel.y * 1.0f), 0.0f, 1.0f));
                    float4 bgTap2 = colorTex.sample(colorSampler, clamp(sampleUV + float2(dir * texel.x * 5.5f,  0.0f),           0.0f, 1.0f));
                    float4 bgTap3 = colorTex.sample(colorSampler, clamp(sampleUV + float2(dir * texel.x * 8.0f,  texel.y * 1.0f), 0.0f, 1.0f));
                    float4 reconstructedBg = (bgTap1 * 0.35f + bgTap2 * 0.40f + bgTap3 * 0.25f);
                    float ldiWeight = smoothstep(0.06f, 0.22f, maxD - minD) * clamp(u.edgeSoftness, 0.2f, 1.0f);
                    color = mix(color, reconstructedBg, ldiWeight * 0.88f);
                }
            } else if (u.edgeProtectionMode == 2) {
                // Mode 2: 境界スマートブラー (広域 2D 十字バイラテラル・フィルタ: スダレ横線の完全平滑化)
                float centerD = getNormDepth(depthTex.sample(colorSampler, sampleUV).r, vers);
                float4 accumColor = color;
                float accumWeight = 1.0f;
                float radius = 1.0f + u.edgeSoftness * 4.5f;

                // 垂直方向 (Y軸) サンプリング: 水平スダレ縞の垂直チャタリングを集中的に平滑化 (9タップ)
                for (float vOffset = -4.0f; vOffset <= 4.0f; vOffset += 1.0f) {
                    if (abs(vOffset) < 0.5f) continue;
                    float2 tapUV = sampleUV + float2(0.0f, vOffset * texel.y * (radius * 0.35f));
                    if (tapUV.y < 0.0f || tapUV.y > 1.0f) continue;

                    float tapD = getNormDepth(depthTex.sample(colorSampler, tapUV).r, vers);
                    float depthDiff = abs(tapD - centerD);

                    float spatialWeight = exp(-0.5f * (vOffset * vOffset) / (radius * radius * 0.25f + 0.1f));
                    float depthWeight = exp(-0.5f * (depthDiff * depthDiff) / 0.0036f);
                    float w = spatialWeight * depthWeight * 1.8f; // 垂直平滑化を最優先

                    accumColor += colorTex.sample(colorSampler, tapUV) * w;
                    accumWeight += w;
                }

                // 水平方向 (X軸) サンプリング (7タップ)
                for (float hOffset = -3.0f; hOffset <= 3.0f; hOffset += 1.0f) {
                    if (abs(hOffset) < 0.5f) continue;
                    float2 tapUV = sampleUV + float2(hOffset * texel.x * (radius * 0.25f), 0.0f);
                    if (tapUV.x < 0.0f || tapUV.x > 1.0f) continue;

                    float tapD = getNormDepth(depthTex.sample(colorSampler, tapUV).r, vers);
                    float depthDiff = abs(tapD - centerD);

                    float spatialWeight = exp(-0.5f * (hOffset * hOffset) / (radius * radius * 0.25f + 0.1f));
                    float depthWeight = exp(-0.5f * (depthDiff * depthDiff) / 0.0036f);
                    float w = spatialWeight * depthWeight;

                    accumColor += colorTex.sample(colorSampler, tapUV) * w;
                    accumWeight += w;
                }

                color = accumColor / max(0.0001f, accumWeight);
            }

            color.rgb *= edgeAlpha;
            return float4(color.rgb, 1.0f);
        } else {
            // 前バージョン (OFF): 旧動作を完全再現（単純クランプ＆旧エッジブラーのみ）
            sampleUV = clamp(sampleUV, 0.0f, 1.0f);
            float4 color = colorTex.sample(colorSampler, sampleUV);
            if (u.edgeProtectionMode == 2) {
                float2 texel = float2(1.0f / float(max(1u, depthTex.get_width())),
                                      1.0f / float(max(1u, depthTex.get_height())));
                float dL = depthTex.sample(colorSampler, clamp(sampleUV - float2(texel.x, 0.0f), 0.0f, 1.0f)).r;
                float dR = depthTex.sample(colorSampler, clamp(sampleUV + float2(texel.x, 0.0f), 0.0f, 1.0f)).r;
                float grad = abs(dR - dL);
                if (grad > 0.05f) {
                    float4 cL = colorTex.sample(colorSampler, clamp(sampleUV - float2(texel.x * 1.5f, 0.0f), 0.0f, 1.0f));
                    float4 cR = colorTex.sample(colorSampler, clamp(sampleUV + float2(texel.x * 1.5f, 0.0f), 0.0f, 1.0f));
                    float blurWeight = smoothstep(0.05f, 0.20f, grad) * clamp(u.edgeSoftness, 0.1f, 1.0f);
                    color = mix(color, 0.5f * (cL + cR), blurWeight * 0.65f);
                }
            }
            return float4(color.rgb, 1.0f);
        }
    }
    """
}
