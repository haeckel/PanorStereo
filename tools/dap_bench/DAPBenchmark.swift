//
//  DAPBenchmark.swift
//  PANOR Stereo - DAP (Depth Any Panoramas) Core ML 実機ベンチマーク・検証ツール
//
//  機能:
//    1. DAP Core ML モデルの読み込み / コンパイル時間計測
//    2. コンピュートユニット別（.all, .cpuAndNeuralEngine, .cpuAndGPU）の推論レイテンシ比較
//    3. 単一パス推論（Single Pass）およびシーム補正デュアル推論（Seam Fix Dual Pass）の計測
//    4. プロセス常駐メモリ（Resident Memory / ピークメモリ）の追跡
//    5. 左右端（±180°）のシーム段差（境界不連続度）の定量評価
//    6. 16-bit Lossless Grayscale PNG および Turbo カラーマップ PNG の出力
//

import Foundation
import CoreML
import Vision
import CoreImage
import CoreGraphics
import AppKit
import Darwin

// MARK: - メモリ測定ユーティリティ

struct MemoryTracker {
    static func currentResidentMemoryMB() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / 4)
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        guard kerr == KERN_SUCCESS else { return 0.0 }
        return Double(info.resident_size) / (1024.0 * 1024.0)
    }
}

// MARK: - Turbo カラーマップ LUT (Google Turbo)

struct RGB8 {
    let r: UInt8
    let g: UInt8
    let b: UInt8
}

enum ColorMaps {
    static let turboLUT: [RGB8] = {
        func channel(_ t: Float, _ c: (Float, Float, Float, Float, Float, Float)) -> Float {
            let t2 = t * t, t3 = t2 * t, t4 = t3 * t, t5 = t4 * t
            return max(0, min(1, c.0 * t5 + c.1 * t4 + c.2 * t3 + c.3 * t2 + c.4 * t + c.5))
        }
        let rC = (-6.3733615 as Float, 15.04266179 as Float, -13.85162213 as Float,
                   5.08578778 as Float, -0.83861766 as Float, 0.16457028 as Float)
        let gC = ( 2.25531523 as Float, -11.37426878 as Float, 21.82122831 as Float,
                 -18.71443039 as Float,   6.26060447 as Float, -0.68049933 as Float)
        let bC = (-4.13513668 as Float,   6.56872416 as Float,  4.79961124 as Float,
                  -4.01387798 as Float,   1.33503302 as Float,  0.0088154  as Float)
        return (0...255).map { i in
            let t = Float(i) / 255.0
            return RGB8(
                r: UInt8(round(channel(t, rC) * 255)),
                g: UInt8(round(channel(t, gC) * 255)),
                b: UInt8(round(channel(t, bC) * 255))
            )
        }
    }()
}

// MARK: - 深度配列ゼロコピーアクセサ

final class DepthArrayAccessor {
    let multiArray: MLMultiArray
    let width: Int
    let height: Int
    let rowStride: Int
    let ptr: UnsafePointer<Float32>

    init(_ multiArray: MLMultiArray) {
        self.multiArray = multiArray
        self.width = multiArray.shape[3].intValue
        self.height = multiArray.shape[2].intValue
        self.rowStride = multiArray.strides[2].intValue
        self.ptr = UnsafePointer<Float32>(multiArray.dataPointer.bindMemory(to: Float32.self, capacity: height * rowStride))
    }

    @inline(__always)
    func get(x: Int, y: Int) -> Float32 {
        return ptr[y * rowStride + x]
    }

    func computeStatistics() -> (min: Float32, max: Float32, mean: Float32, seamDelta: Float32) {
        var minVal: Float32 = .greatestFiniteMagnitude
        var maxVal: Float32 = -.greatestFiniteMagnitude
        var sum: Double = 0.0
        var seamAbsDiffSum: Double = 0.0

        for y in 0..<height {
            let rowStart = y * rowStride
            let leftVal = ptr[rowStart]
            let rightVal = ptr[rowStart + (width - 1)]
            seamAbsDiffSum += Double(abs(leftVal - rightVal))

            for x in 0..<width {
                let v = ptr[rowStart + x]
                if v < minVal { minVal = v }
                if v > maxVal { maxVal = v }
                sum += Double(v)
            }
        }

        let count = Double(width * height)
        let meanVal = Float32(sum / max(1.0, count))
        let seamDelta = Float32(seamAbsDiffSum / Double(max(1, height)))
        return (minVal, maxVal, meanVal, seamDelta)
    }
}

// MARK: - DAP 深度推論エンジン

final class DAPRunner {
    private var model: MLModel?
    private var visionModel: VNCoreMLModel?
    private(set) var inputWidth: Int = 1536
    private(set) var inputHeight: Int = 768

    func loadModel(packageURL: URL, computeUnits: MLComputeUnits) throws -> Double {
        let start = CFAbsoluteTimeGetCurrent()
        let config = MLModelConfiguration()
        config.computeUnits = computeUnits

        let compiledURL: URL
        if packageURL.pathExtension.lowercased() == "mlmodelc" {
            compiledURL = packageURL
        } else {
            let cacheDir = FileManager.default.temporaryDirectory.appendingPathComponent("DAPCompiledCache")
            try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
            let cacheName = "\(packageURL.deletingPathExtension().lastPathComponent).mlmodelc"
            let targetCompiled = cacheDir.appendingPathComponent(cacheName)

            if FileManager.default.fileExists(atPath: targetCompiled.path) {
                compiledURL = targetCompiled
            } else {
                let tempCompiled = try MLModel.compileModel(at: packageURL)
                try? FileManager.default.removeItem(at: targetCompiled)
                try FileManager.default.moveItem(at: tempCompiled, to: targetCompiled)
                compiledURL = targetCompiled
            }
        }

        let loadedModel = try MLModel(contentsOf: compiledURL, configuration: config)
        self.model = loadedModel

        if let imageInput = loadedModel.modelDescription.inputDescriptionsByName.values.first(where: { $0.imageConstraint != nil }),
           let constraint = imageInput.imageConstraint {
            self.inputWidth = constraint.pixelsWide
            self.inputHeight = constraint.pixelsHigh
        }

        self.visionModel = try VNCoreMLModel(for: loadedModel)
        let elapsed = (CFAbsoluteTimeGetCurrent() - start) * 1000.0
        return elapsed
    }

    /// 単一パス推論
    func inferSingle(cgImage: CGImage) throws -> MLMultiArray {
        guard let visionModel = self.visionModel else {
            throw NSError(domain: "DAPRunner", code: 1, userInfo: [NSLocalizedDescriptionKey: "Model not loaded"])
        }

        let preparedImage: CGImage
        if cgImage.width != inputWidth || cgImage.height != inputHeight {
            preparedImage = try resizeImage(cgImage, toWidth: inputWidth, height: inputHeight)
        } else {
            preparedImage = cgImage
        }

        var resultMultiArray: MLMultiArray?
        var reqError: Error?

        let request = VNCoreMLRequest(model: visionModel) { req, err in
            if let err = err {
                reqError = err
                return
            }
            if let results = req.results as? [VNCoreMLFeatureValueObservation],
               let first = results.first,
               let ma = first.featureValue.multiArrayValue {
                resultMultiArray = ma
            }
        }
        request.imageCropAndScaleOption = .scaleFit

        let handler = VNImageRequestHandler(cgImage: preparedImage, options: [:])
        try handler.perform([request])

        if let err = reqError { throw err }
        guard let output = resultMultiArray else {
            throw NSError(domain: "DAPRunner", code: 2, userInfo: [NSLocalizedDescriptionKey: "No output array produced"])
        }
        return output
    }

    /// シーム補正デュアル推論（オリジナル + 水平50%シフト推論のフェザーブレンド）
    func inferSeamFixed(cgImage: CGImage, patchHalfWidth: Int = 30, featherWidth: Int = 14) throws -> MLMultiArray {
        let preparedImage: CGImage
        if cgImage.width != inputWidth || cgImage.height != inputHeight {
            preparedImage = try resizeImage(cgImage, toWidth: inputWidth, height: inputHeight)
        } else {
            preparedImage = cgImage
        }

        let originalArray = try inferSingle(cgImage: preparedImage)
        guard let shiftedImage = shiftImageHorizontally(preparedImage, by: preparedImage.width / 2) else {
            return originalArray
        }
        let shiftedArray = try inferSingle(cgImage: shiftedImage)

        return try stitchSeam(original: originalArray, shifted: shiftedArray,
                              width: inputWidth, height: inputHeight,
                              patchHalfWidth: patchHalfWidth, featherWidth: featherWidth)
    }

    // MARK: - 内部画像ユーティリティ

    private func resizeImage(_ image: CGImage, toWidth targetWidth: Int, height targetHeight: Int) throws -> CGImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipLast.rawValue
        guard let ctx = CGContext(data: nil, width: targetWidth, height: targetHeight,
                                  bitsPerComponent: 8, bytesPerRow: 0,
                                  space: colorSpace, bitmapInfo: bitmapInfo) else {
            throw NSError(domain: "DAPRunner", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to create resize context"])
        }
        ctx.interpolationQuality = .high
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
        guard let outImage = ctx.makeImage() else {
            throw NSError(domain: "DAPRunner", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to make resized image"])
        }
        return outImage
    }

    private func shiftImageHorizontally(_ image: CGImage, by offset: Int) -> CGImage? {
        let w = image.width
        let h = image.height
        let actualOffset = offset % w
        guard actualOffset > 0 else { return image }

        let colorSpace = image.colorSpace ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.rawValue | CGImageAlphaInfo.noneSkipLast.rawValue
        guard let ctx = CGContext(data: nil, width: w, height: h,
                                  bitsPerComponent: 8, bytesPerRow: 0,
                                  space: colorSpace, bitmapInfo: bitmapInfo) else {
            return nil
        }
        ctx.translateBy(x: -CGFloat(actualOffset), y: 0)
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        ctx.translateBy(x: CGFloat(w), y: 0)
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        return ctx.makeImage()
    }

    private func stitchSeam(original: MLMultiArray, shifted: MLMultiArray,
                            width: Int, height: Int,
                            patchHalfWidth: Int, featherWidth: Int) throws -> MLMultiArray {
        let output = try MLMultiArray(shape: original.shape, dataType: .float32)
        let origView = DepthArrayAccessor(original)
        let shiftView = DepthArrayAccessor(shifted)

        let outStride = output.strides[2].intValue
        let outPtr = output.dataPointer.bindMemory(to: Float32.self, capacity: height * outStride)

        let depthHalf = width / 2
        let centerX = width / 2
        let dx = min(patchHalfWidth, centerX)
        let patchLeft = centerX - dx
        let patchRight = centerX + dx
        let maxFeather = max(0, dx - 1)
        let feather = min(max(0, featherWidth), maxFeather)
        let coreLeft = patchLeft + feather
        let coreRight = patchRight - feather
        let invFeather: Float32 = feather > 0 ? 1.0 / Float32(feather) : 0.0

        for y in 0..<height {
            let outRow = y * outStride
            for x in 0..<width {
                let shiftedCol = (x + depthHalf) % width
                if shiftedCol < patchLeft || shiftedCol >= patchRight {
                    outPtr[outRow + x] = origView.get(x: x, y: y)
                } else if shiftedCol >= coreLeft && shiftedCol < coreRight {
                    outPtr[outRow + x] = shiftView.get(x: shiftedCol, y: y)
                } else {
                    let w: Float32
                    if shiftedCol < coreLeft {
                        w = Float32(shiftedCol - patchLeft) * invFeather
                    } else {
                        w = Float32(patchRight - 1 - shiftedCol) * invFeather
                    }
                    let wClamped = max(0.0, min(1.0, w))
                    let origVal = origView.get(x: x, y: y)
                    let shiftVal = shiftView.get(x: shiftedCol, y: y)
                    outPtr[outRow + x] = origVal + (shiftVal - origVal) * wClamped
                }
            }
        }
        return output
    }
}

// MARK: - エクスポートユーティリティ

struct DepthExporter {
    static func save16BitGrayscalePNG(depthArray: MLMultiArray, to url: URL) throws {
        let accessor = DepthArrayAccessor(depthArray)
        let (minD, maxD, _, _) = accessor.computeStatistics()
        let range = maxD - minD
        let invRange: Float32 = range > 0 ? 1.0 / range : 1.0

        let byteCount = accessor.width * accessor.height * 2
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: byteCount)
        defer { buffer.deallocate() }

        for y in 0..<accessor.height {
            let outRow = y * accessor.width * 2
            for x in 0..<accessor.width {
                let norm = max(0.0, min(1.0, (accessor.get(x: x, y: y) - minD) * invRange))
                let val16 = UInt16(round(norm * 65535.0))
                let px = outRow + x * 2
                buffer[px] = UInt8(val16 >> 8)
                buffer[px + 1] = UInt8(val16 & 0xFF)
            }
        }

        let colorSpace = CGColorSpaceCreateDeviceGray()
        guard let ctx = CGContext(data: buffer, width: accessor.width, height: accessor.height,
                                  bitsPerComponent: 16, bytesPerRow: accessor.width * 2,
                                  space: colorSpace,
                                  bitmapInfo: CGImageAlphaInfo.none.rawValue | CGBitmapInfo.byteOrder16Big.rawValue),
              let cgImage = ctx.makeImage() else {
            throw NSError(domain: "DepthExporter", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to create 16-bit CGImage"])
        }

        let bitmapRep = NSBitmapImageRep(cgImage: cgImage)
        guard let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "DepthExporter", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
        }
        try pngData.write(to: url)
    }

    static func saveTurboColorPNG(depthArray: MLMultiArray, to url: URL) throws {
        let accessor = DepthArrayAccessor(depthArray)
        let (minD, maxD, _, _) = accessor.computeStatistics()
        let range = maxD - minD
        let invRange: Float32 = range > 0 ? 1.0 / range : 1.0

        let byteCount = accessor.width * accessor.height * 4
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: byteCount)
        defer { buffer.deallocate() }

        for y in 0..<accessor.height {
            let outRow = y * accessor.width * 4
            for x in 0..<accessor.width {
                let norm = max(0.0, min(1.0, (accessor.get(x: x, y: y) - minD) * invRange))
                let idx = min(255, max(0, Int(norm * 255.0)))
                let c = ColorMaps.turboLUT[idx]
                let px = outRow + x * 4
                buffer[px] = c.r
                buffer[px + 1] = c.g
                buffer[px + 2] = c.b
                buffer[px + 3] = 255
            }
        }

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: buffer, width: accessor.width, height: accessor.height,
                                  bitsPerComponent: 8, bytesPerRow: accessor.width * 4,
                                  space: colorSpace,
                                  bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.noneSkipLast.rawValue),
              let cgImage = ctx.makeImage() else {
            throw NSError(domain: "DepthExporter", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to create Turbo CGImage"])
        }

        let bitmapRep = NSBitmapImageRep(cgImage: cgImage)
        guard let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "DepthExporter", code: 4, userInfo: [NSLocalizedDescriptionKey: "Failed to encode Turbo PNG"])
        }
        try pngData.write(to: url)
    }
}

// MARK: - メインルーチン

@main
struct DAPBenchmarkMain {
    static func main() {
        let args = CommandLine.arguments
        print("================================================================================")
        print("  PANOR Stereo - DAP (Depth Any Panoramas) Core ML 実機ベンチマーク")
        print("================================================================================")

        var modelPath: String?
        var imagePath: String?
        var outputDir: String = "./dap_bench_output"
        var iterations: Int = 5

        var idx = 1
        while idx < args.count {
            switch args[idx] {
            case "-m", "--model":
                if idx + 1 < args.count { modelPath = args[idx + 1]; idx += 1 }
            case "-i", "--input":
                if idx + 1 < args.count { imagePath = args[idx + 1]; idx += 1 }
            case "-o", "--output":
                if idx + 1 < args.count { outputDir = args[idx + 1]; idx += 1 }
            case "-n", "--iterations":
                if idx + 1 < args.count, let n = Int(args[idx + 1]) { iterations = n; idx += 1 }
            case "-h", "--help":
                printUsage()
                return
            default:
                break
            }
            idx += 1
        }

        // デフォルトパス探索
        let defaultModelPaths = [
            modelPath,
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/PanorStereo/Models/DAPModel.mlpackage").path,
            "/tmp/dap/DAPModel.mlpackage",
            "./DAPModel.mlpackage"
        ].compactMap { $0 }

        let resolvedModelPath = defaultModelPaths.first(where: { FileManager.default.fileExists(atPath: $0) })
        guard let mPath = resolvedModelPath else {
            print("❌ エラー: DAPModel.mlpackage が見つかりません。")
            print("   `./download_model.sh` を実行するか、-m <path> で指定してください。")
            return
        }

        guard let imgPath = imagePath, FileManager.default.fileExists(atPath: imgPath) else {
            print("❌ エラー: 入力パノラマ画像 (-i <path>) を指定してください。")
            printUsage()
            return
        }

        let modelURL = URL(fileURLWithPath: mPath)
        let imageURL = URL(fileURLWithPath: imgPath)
        let outDirURL = URL(fileURLWithPath: outputDir)
        try? FileManager.default.createDirectory(at: outDirURL, withIntermediateDirectories: true)

        print("• モデルパス: \(modelURL.path)")
        print("• 入力画像:   \(imageURL.path)")
        print("• 出力先:     \(outDirURL.path)")
        print("• 計測回数:   \(iterations) 回反復")
        print("• 起動時常駐メモリ: \(String(format: "%.1f", MemoryTracker.currentResidentMemoryMB())) MB")
        print("--------------------------------------------------------------------------------")

        guard let nsImg = NSImage(contentsOf: imageURL),
              let cgImage = nsImg.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            print("❌ エラー: 入力画像の読み込みに失敗しました。")
            return
        }
        print("• 入力画像解像度: \(cgImage.width) x \(cgImage.height)")

        // 1. 各ComputeUnitごとのテスト
        let unitConfigs: [(name: String, unit: MLComputeUnits)] = [
            ("All (ANE + GPU + CPU)", .all),
            ("CPU & Neural Engine", .cpuAndNeuralEngine),
            ("CPU & GPU", .cpuAndGPU)
        ]

        for config in unitConfigs {
            print("\n--------------------------------------------------------------------------------")
            print("▶︎ コンピュート構成テスト: \(config.name)")
            print("--------------------------------------------------------------------------------")

            let runner = DAPRunner()
            do {
                let loadTimeMs = try runner.loadModel(packageURL: modelURL, computeUnits: config.unit)
                print(String(format: "  - モデルロード/初期化時間: %.1f ms", loadTimeMs))
                print(String(format: "  - 入力期待解像度: %d x %d", runner.inputWidth, runner.inputHeight))
                print(String(format: "  - モデル読込後常駐メモリ: %.1f MB", MemoryTracker.currentResidentMemoryMB()))

                // Warmup
                print("  - ウォームアップ推論中...")
                let _ = try runner.inferSingle(cgImage: cgImage)

                // Single-Pass ベンチマーク
                var singlePassTimes: [Double] = []
                var lastOutput: MLMultiArray?
                for i in 1...iterations {
                    let t0 = CFAbsoluteTimeGetCurrent()
                    let out = try runner.inferSingle(cgImage: cgImage)
                    let el = (CFAbsoluteTimeGetCurrent() - t0) * 1000.0
                    singlePassTimes.append(el)
                    lastOutput = out
                    print(String(format: "    [Pass %d] %.1f ms", i, el))
                }

                let avgSingle = singlePassTimes.reduce(0, +) / Double(singlePassTimes.count)
                let minSingle = singlePassTimes.min() ?? 0
                let maxSingle = singlePassTimes.max() ?? 0
                let fps = 1000.0 / avgSingle
                print(String(format: "  ★ Single Pass 平均: %.1f ms (最速: %.1f ms, 最遅: %.1f ms, 換算: %.1f FPS)", avgSingle, minSingle, maxSingle, fps))
                print(String(format: "  - 推論中常駐メモリ: %.1f MB", MemoryTracker.currentResidentMemoryMB()))

                if let out = lastOutput {
                    let stats = DepthArrayAccessor(out).computeStatistics()
                    print(String(format: "  - 深度範囲: min=%.3f m, max=%.3f m, mean=%.3f m", stats.min, stats.max, stats.mean))
                    print(String(format: "  - シーム不連続度 (左右境界段差): %.4f m", stats.seamDelta))

                    // 出力保存 (.all のみ代表保存)
                    if config.unit == .all {
                        let singleGrayURL = outDirURL.appendingPathComponent("depth_single_16bit.png")
                        let singleColorURL = outDirURL.appendingPathComponent("depth_single_turbo.png")
                        try DepthExporter.save16BitGrayscalePNG(depthArray: out, to: singleGrayURL)
                        try DepthExporter.saveTurboColorPNG(depthArray: out, to: singleColorURL)
                        print("  ✓ 保存: \(singleGrayURL.lastPathComponent), \(singleColorURL.lastPathComponent)")
                    }
                }

                // Seam-Fixed (Dual Pass) ベンチマーク (.all 構成時のみ実行)
                if config.unit == .all {
                    print("\n  ▶︎ シーム補正デュアルパス（Dual-Pass Seam Fix）評価:")
                    var dualTimes: [Double] = []
                    var lastDualOutput: MLMultiArray?
                    for i in 1...max(2, iterations - 2) {
                        let t0 = CFAbsoluteTimeGetCurrent()
                        let outDual = try runner.inferSeamFixed(cgImage: cgImage)
                        let el = (CFAbsoluteTimeGetCurrent() - t0) * 1000.0
                        dualTimes.append(el)
                        lastDualOutput = outDual
                        print(String(format: "    [Dual Pass %d] %.1f ms", i, el))
                    }
                    let avgDual = dualTimes.reduce(0, +) / Double(dualTimes.count)
                    print(String(format: "  ★ Dual Pass 平均: %.1f ms (換算: %.1f FPS)", avgDual, 1000.0 / avgDual))

                    if let outDual = lastDualOutput {
                        let statsDual = DepthArrayAccessor(outDual).computeStatistics()
                        print(String(format: "  - シーム補正後不連続度 (左右境界段差): %.4f m", statsDual.seamDelta))
                        let dualGrayURL = outDirURL.appendingPathComponent("depth_seamfixed_16bit.png")
                        let dualColorURL = outDirURL.appendingPathComponent("depth_seamfixed_turbo.png")
                        try DepthExporter.save16BitGrayscalePNG(depthArray: outDual, to: dualGrayURL)
                        try DepthExporter.saveTurboColorPNG(depthArray: outDual, to: dualColorURL)
                        print("  ✓ 保存: \(dualGrayURL.lastPathComponent), \(dualColorURL.lastPathComponent)")
                    }
                }

            } catch {
                print("❌ この構成での実行中にエラーが発生しました: \(error)")
            }
        }

        print("\n================================================================================")
        print("  ベンチマーク終了 - 測定完了")
        print("================================================================================")
    }

    static func printUsage() {
        print("""
        使用方法:
          dap_benchmark -i <panorama.jpg/png> [-m <DAPModel.mlpackage>] [-o <output_dir>] [-n <iterations>]

        オプション:
          -i, --input PATH         入力Equirectangularパノラマ画像（2:1）
          -m, --model PATH         DAPModel.mlpackageのパス（省略時は標準パスを自動検出）
          -o, --output DIR         深度画像出力ディレクトリ（既定: ./dap_bench_output）
          -n, --iterations INT     推論ベンチマーク反復回数（既定: 5）
          -h, --help               このヘルプを表示
        """)
    }
}
