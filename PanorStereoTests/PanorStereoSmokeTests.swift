import CoreGraphics
import Foundation
import ImageIO
import StereoStudioCore
import UniformTypeIdentifiers
import XCTest
@testable import PanorStereo

final class PanorStereoSmokeTests: XCTestCase {

    override func tearDown() {
        DepthAnythingRunner.shared.clearRestoredProjectDepth()
        super.tearDown()
    }

    // MARK: - Helpers

    private func makeTestColorImage(width: Int, height: Int) throws -> CGImage {
        var rgba = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let i = (y * width + x) * 4
                rgba[i] = UInt8((x * 255) / max(1, width - 1))
                rgba[i + 1] = UInt8((y * 255) / max(1, height - 1))
                rgba[i + 2] = 160
                rgba[i + 3] = 255
            }
        }
        let cs = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        let ctx = try XCTUnwrap(CGContext(
            data: &rgba,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: cs,
            bitmapInfo: bitmapInfo
        ))
        return try XCTUnwrap(ctx.makeImage())
    }

    private func write16BitGrayscalePNG(u16Values: [UInt16], width: Int, height: Int, to url: URL) throws {
        var mutable = u16Values
        let rawData = mutable.withUnsafeMutableBufferPointer { Data(buffer: $0) }
        let provider = try XCTUnwrap(CGDataProvider(data: rawData as CFData))
        let cs = CGColorSpaceCreateDeviceGray()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue | CGBitmapInfo.byteOrder16Little.rawValue)
        let cgImage = try XCTUnwrap(CGImage(
            width: width,
            height: height,
            bitsPerComponent: 16,
            bitsPerPixel: 16,
            bytesPerRow: width * 2,
            space: cs,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ))
        let dest = try XCTUnwrap(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(dest, cgImage, nil)
        XCTAssertTrue(CGImageDestinationFinalize(dest))
    }

    private func parseLocalizationStringsFile(at url: URL) throws -> (keys: [String: String], duplicates: [String]) {
        let text = try String(contentsOf: url, encoding: .utf8)
        let pattern = #"^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;"#
        let regex = try NSRegularExpression(pattern: pattern)
        var map: [String: String] = [:]
        var duplicates: [String] = []
        for rawLine in text.components(separatedBy: .newlines) {
            let range = NSRange(rawLine.startIndex..<rawLine.endIndex, in: rawLine)
            guard let match = regex.firstMatch(in: rawLine, range: range),
                  let keyRange = Range(match.range(at: 1), in: rawLine),
                  let valRange = Range(match.range(at: 2), in: rawLine) else {
                continue
            }
            let key = String(rawLine[keyRange])
            let val = String(rawLine[valRange])
            if map[key] != nil {
                duplicates.append(key)
            } else {
                map[key] = val
            }
        }
        return (map, duplicates)
    }

    // MARK: - 1. 16-bit RGB+D Handoff 往復テスト (.depthNearLow 極性 & 16-bit 精度)

    func testRGBD16BitHandoffRoundTripPreservesDepthNearLowPolarityAndPrecision() throws {
        let fm = FileManager.default
        let stagingRoot = fm.temporaryDirectory
            .appendingPathComponent("PanorStereoSmokeTests-Handoff-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: stagingRoot, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: stagingRoot) }

        let w = 48
        let h = 24
        let colorCG = try makeTestColorImage(width: w, height: h)

        var srcDisparity = [Float](repeating: 0.0, count: w * h)
        for y in 0..<h {
            for x in 0..<w {
                let idx = y * w + x
                if y == 0 && x < 8 {
                    srcDisparity[idx] = Float(32768 + x * 16) / 65535.0
                } else {
                    srcDisparity[idx] = Float(idx) / Float(max(1, w * h - 1))
                }
            }
        }
        srcDisparity[w * h - 2] = 1.0 // 手前アンカー (.disparityNearHigh)
        srcDisparity[w * h - 1] = 0.0 // 奥アンカー (.disparityNearHigh)

        let pkg = try StudioHandoffManager.writePackage(
            sourceApp: "ViewStereo",
            sourceTitle: "panorstereo_smoke",
            colorImage: colorCG,
            depthValues: srcDisparity,
            depthConvention: .disparityNearHigh,
            stagingRootURL: stagingRoot
        )
        let openURL = try XCTUnwrap(StudioHandoffManager.handoffURL(for: .panorstereo, id: pkg.id))
        let resolvedURL = try XCTUnwrap(StudioHandoffManager.resolveHandoffOpenURLIfApplicable(
            openURL,
            for: .panorstereo,
            stagingRootURL: stagingRoot
        ))
        XCTAssertTrue(RGBDImageCodec.isLikelyRGBDFilename(resolvedURL))

        let split = try XCTUnwrap(RGBDImageCodec.prepareTemporaryRGBDImportIfApplicable(url: resolvedURL))
        defer { try? fm.removeItem(at: split.colorFileURL.deletingLastPathComponent()) }

        let decoded = try XCTUnwrap(DepthAnythingRunner.decodeDisparityFrom16BitPNG(data: split.depth16BitPNG))
        XCTAssertEqual(decoded.width, w)
        XCTAssertEqual(decoded.height, h)
        XCTAssertEqual(decoded.values.count, w * h)

        var maxAbsError: Float = 0.0
        for i in 0..<(w * h) {
            let expected = 1.0 - srcDisparity[i]
            maxAbsError = max(maxAbsError, abs(decoded.values[i] - expected))
        }
        XCTAssertLessThan(maxAbsError, 1e-4, "16-bit RGB+D Handoff 往復の最大誤差は 1e-4 未満であるべき")
        XCTAssertLessThan(decoded.values[w * h - 2], 0.001, "手前画素は .depthNearLow で 0.0 近傍であるべき")
        XCTAssertGreaterThan(decoded.values[w * h - 1], 0.999, "奥画素は .depthNearLow で 1.0 近傍であるべき")
    }

    // MARK: - 2. loadExternalDepthMap 16-bit 非量子化テスト

    func testLoadExternalDepthMapPreserves16BitGradationWithout8BitQuantization() throws {
        let fm = FileManager.default
        let tempDir = fm.temporaryDirectory
            .appendingPathComponent("PanorStereoSmokeTests-ExtDepth-\(UUID().uuidString)", isDirectory: true)
        try fm.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: tempDir) }

        let w = 32
        let h = 16
        let colorCG = try makeTestColorImage(width: w, height: h)

        var u16 = [UInt16](repeating: 32768, count: w * h)
        u16[0] = 0
        u16[1] = 65535
        let fineSteps: [UInt16] = [32768, 32784, 32800, 32816, 32832, 32848, 32864, 32880]
        for (idx, val) in fineSteps.enumerated() {
            u16[w + idx] = val
        }

        let depthURL = tempDir.appendingPathComponent("pano_fine_16bit_depth.png")
        try write16BitGrayscalePNG(u16Values: u16, width: w, height: h, to: depthURL)

        let result = try DepthAnythingRunner.shared.loadExternalDepthMap(from: depthURL, for: colorCG)
        XCTAssertEqual(result.sourceType, .externalDepthMap)
        XCTAssertEqual(result.depthWidth, w)
        XCTAssertEqual(result.depthHeight, h)

        let decodedFine = (0..<fineSteps.count).map { result.disparityValues[w + $0] }
        for i in 0..<(fineSteps.count - 1) {
            let delta = decodedFine[i] - decodedFine[i + 1]
            let expectedDelta: Float = 16.0 / 65535.0
            XCTAssertGreaterThan(delta, 1e-4, "8-bit 量子化に潰れず隣接 16-bit 階調差を保持すべき (step \(i))")
            XCTAssertEqual(delta, expectedDelta, accuracy: 5e-5)
        }
        let roundedTo1e5 = Set(decodedFine.map { Int(($0 * 100_000.0).rounded()) })
        XCTAssertEqual(roundedTo1e5.count, fineSteps.count)
    }

    // MARK: - 3. ローカライズ整合スモークテスト（生ファイル重複0 + バンドル両言語解決）

    func testLocalizationStringsHaveNoDuplicateKeysAndResolveImportantKeys() throws {
        let repoRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let enSourceURL = repoRoot.appendingPathComponent("SHARP/en.lproj/Localizable.strings")
        let jaSourceURL = repoRoot.appendingPathComponent("SHARP/ja.lproj/Localizable.strings")

        let enParsed = try parseLocalizationStringsFile(at: enSourceURL)
        let jaParsed = try parseLocalizationStringsFile(at: jaSourceURL)
        XCTAssertTrue(enParsed.duplicates.isEmpty, "en.lproj/Localizable.strings に重複キーがあります: \(enParsed.duplicates)")
        XCTAssertTrue(jaParsed.duplicates.isEmpty, "ja.lproj/Localizable.strings に重複キーがあります: \(jaParsed.duplicates)")
        XCTAssertEqual(Set(enParsed.keys.keys), Set(jaParsed.keys.keys), "EN/JA のキー集合が一致すべき")

        let enBundlePath = try XCTUnwrap(Bundle.main.path(forResource: "en", ofType: "lproj"))
        let jaBundlePath = try XCTUnwrap(Bundle.main.path(forResource: "ja", ofType: "lproj"))
        let enBundle = try XCTUnwrap(Bundle(path: enBundlePath))
        let jaBundle = try XCTUnwrap(Bundle(path: jaBundlePath))

        let requiredKeys = [
            "cancel_button",
            "menu_load_project",
            "menu_save_project",
            "toolbar_zone_project",
        ]
        for key in requiredKeys {
            let enVal = enBundle.localizedString(forKey: key, value: "__MISSING__", table: "Localizable")
            let jaVal = jaBundle.localizedString(forKey: key, value: "__MISSING__", table: "Localizable")
            XCTAssertNotEqual(enVal, "__MISSING__", "EN バンドルでキー未解決: \(key)")
            XCTAssertNotEqual(jaVal, "__MISSING__", "JA バンドルでキー未解決: \(key)")
            XCTAssertFalse(enVal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertFalse(jaVal.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            XCTAssertNotEqual(enVal, key)
            XCTAssertNotEqual(jaVal, key)
        }
    }

    // MARK: - 4. パノラマ / 2層 LDI / Equirectangular・APMP 既定値スモークテスト

    func testPanoramaLDIAndEquirectangularDefaults() {
        let flatDefaults = DepthMeshRenderer.DepthParameters()
        XCTAssertEqual(flatDefaults.edgeProtectionMode, 1, "既定エッジ保護モードは 1 (2層LDI) であるべき")
        XCTAssertFalse(flatDefaults.enableAILDIInpainting)
        XCTAssertFalse(flatDefaults.isPanoramaMode)
        XCTAssertEqual(flatDefaults.panoramaMix, 0.0, accuracy: 1e-6)
        XCTAssertEqual(flatDefaults.fovDegrees, 120.0, accuracy: 1e-6)
        XCTAssertEqual(flatDefaults.panoramaDistance, 606.0, accuracy: 1e-6)
        XCTAssertTrue(flatDefaults.enableNadirProtection)
        XCTAssertEqual(flatDefaults.nadirCutoffDegrees, -75.0, accuracy: 1e-6)
        XCTAssertFalse(flatDefaults.isEquirectangularOutput)

        let panoParams = DepthMeshRenderer.DepthParameters(
            enableEdgeProtection: true,
            enableAILDIInpainting: true,
            isPanoramaMode: true,
            panoramaProjection: 0,
            isEquirectangularOutput: true
        )
        XCTAssertTrue(panoParams.isPanoramaMode)
        XCTAssertEqual(panoParams.panoramaMix, 1.0, accuracy: 1e-6, "isPanoramaMode=true 時は panoramaMix が自動 1.0 になるべき")
        XCTAssertEqual(panoParams.toPanoramaProjection, 0)
        XCTAssertTrue(panoParams.isEquirectangularOutput)

        // StereoStudioCore 側の 360° APMP 投影モードが利用可能であること
        let apmpMode: VideoProjectionMode = .equirectangular360
        if case .equirectangular360 = apmpMode {
            // expected
        } else {
            XCTFail("Expected .equirectangular360 projection mode")
        }
    }

    // MARK: - 5. 360° ERP パッチ融合（シーム連続性・左右両半球ディテール・欠損フェザー・負相関保護）

    func testEquirectangular360WrapAroundPatchFusionEliminatesSeamAndPreservesBothHemispheres() throws {
        let gW = 256
        let gH = 128
        let outW = 512
        let outH = 256

        // 360° 水平周期の滑らかな大域深度 D_global (x=0 と x=gW-1 が連続)
        var globalVals = [Float](repeating: 0, count: gW * gH)
        for y in 0..<gH {
            let v = (Float(y) + 0.5) / Float(gH)
            for x in 0..<gW {
                let u = (Float(x) + 0.5) / Float(gW)
                let base = 0.5 + 0.25 * sin(2.0 * Float.pi * u) * sin(Float.pi * v) + 0.10 * cos(Float.pi * v)
                globalVals[y * gW + x] = base
            }
        }

        let specs = DepthAnythingRunner.makePanoramicPatchSpecs(aspect: 2.0, wrapHorizontal: true)
        XCTAssertEqual(specs.count, 4, "360° ERP は 4 枚の水平循環パッチを生成するべき")

        // 循環クロップ（x0Norm < 0 の 6 時シームまたぎパッチ）が正しく生成できることも検証
        let testImg = try makeTestColorImage(width: 256, height: 128)
        let seamPatchCG = DepthAnythingRunner.cropPanoramicPatch(from: testImg, spec: specs[0], wrapHorizontal: true)
        XCTAssertNotNil(seamPatchCG)
        XCTAssertGreaterThan(seamPatchCG?.width ?? 0, 80)

        // 各パッチに異なるスケール・オフセット＋左右両半球の高周波ディテールを付与して単眼パッチ推論を模擬
        let pW = 160
        let pH = 90
        let patchScales: [Float] = [0.75, 1.35, 0.90, 1.20]
        let patchOffsets: [Float] = [0.12, -0.18, 0.08, -0.05]

        var patches = [DepthAnythingRunner.PanoramicPatchResult]()
        for (idx, spec) in specs.enumerated() {
            var pVals = [Float](repeating: 0, count: pW * pH)
            let spanX = spec.x1Norm - spec.x0Norm
            for py in 0..<pH {
                let v = (Float(py) + 0.5) / Float(pH)
                for px in 0..<pW {
                    let uL = (Float(px) + 0.5) / Float(pW)
                    let uRaw = spec.x0Norm + uL * spanX
                    let uWrap = uRaw - floor(uRaw)
                    let base = 0.5 + 0.25 * sin(2.0 * Float.pi * uWrap) * sin(Float.pi * v) + 0.10 * cos(Float.pi * v)
                    // 左右両半球に共通の高周波ディテール（葉・手すり相当）を重畳
                    let detail: Float = 0.045 * sin(2.0 * Float.pi * 24.0 * uWrap) * sin(Float.pi * v)
                    pVals[py * pW + px] = (base + detail - patchOffsets[idx]) / patchScales[idx]
                }
            }
            patches.append(DepthAnythingRunner.PanoramicPatchResult(
                spec: spec,
                values: pVals,
                width: pW,
                height: pH
            ))
        }

        let fused = DepthAnythingRunner.fusePanoramicPatches(
            patches: patches,
            globalValues: globalVals,
            globalW: gW,
            globalH: gH,
            outW: outW,
            outH: outH,
            wrapHorizontal: true
        )
        XCTAssertEqual(fused.count, outW * outH)

        // 1. x = 0/W (6時シーム) および x = W/2 (12時境界) に不連続段差が出ないこと
        var seamJumpSum: Float = 0
        var midJumpSum: Float = 0
        let halfW = outW / 2
        for y in 0..<outH {
            let row = y * outW
            seamJumpSum += abs(fused[row] - fused[row + outW - 1])
            midJumpSum += abs(fused[row + halfW] - fused[row + halfW - 1])
        }
        let meanSeamJump = seamJumpSum / Float(outH)
        let meanMidJump = midJumpSum / Float(outH)
        XCTAssertLessThan(meanSeamJump, 0.015, "ERP 左右端シーム (x=0/W) に段差が残っている: \(meanSeamJump)")
        XCTAssertLessThan(meanMidJump, 0.015, "ERP 中央境界 (x=W/2) に段差が残っている: \(meanMidJump)")

        // 2. 左半球 (x < W/2) と右半球 (x >= W/2) の両方に高周波ディテール（水平勾配）が保持されていること
        var leftGradSum: Float = 0
        var rightGradSum: Float = 0
        let y0 = outH / 4
        let y1 = (outH * 3) / 4
        for y in y0..<y1 {
            let row = y * outW
            for x in 0..<(halfW - 1) {
                leftGradSum += abs(fused[row + x + 1] - fused[row + x])
            }
            for x in halfW..<(outW - 1) {
                rightGradSum += abs(fused[row + x + 1] - fused[row + x])
            }
        }
        let leftGrad = leftGradSum / Float((y1 - y0) * (halfW - 1))
        let rightGrad = rightGradSum / Float((y1 - y0) * (halfW - 1))
        XCTAssertGreaterThan(leftGrad, 0.004, "左半球の高周波ディテールが消失している: \(leftGrad)")
        XCTAssertGreaterThan(rightGrad, 0.004, "右半球の高周波ディテールが消失している: \(rightGrad)")
        let gradRatio = min(leftGrad, rightGrad) / max(leftGrad, rightGrad)
        XCTAssertGreaterThan(gradRatio, 0.80, "左右半球でディテール強度が大きく乖離している: L=\(leftGrad), R=\(rightGrad)")
    }

    func testPatchFusionMissingPatchFeathersSmoothlyWithoutZeroPixelStep() {
        let gW = 128
        let gH = 64
        let outW = 256
        let outH = 128

        let globalVals = [Float](repeating: 0.40, count: gW * gH)
        let specs = DepthAnythingRunner.makePanoramicPatchSpecs(aspect: 2.0, wrapHorizontal: true)

        // 右半分寄りのパッチ 2 枚のみ供給し、残り 2 枚が欠損した極端なケースを模擬
        let brightPatch = [Float](repeating: 0.80, count: 64 * 32)
        let partialPatches = [
            DepthAnythingRunner.PanoramicPatchResult(spec: specs[1], values: brightPatch, width: 64, height: 32),
            DepthAnythingRunner.PanoramicPatchResult(spec: specs[2], values: brightPatch, width: 64, height: 32)
        ]

        let fused = DepthAnythingRunner.fusePanoramicPatches(
            patches: partialPatches,
            globalValues: globalVals,
            globalW: gW,
            globalH: gH,
            outW: outW,
            outH: outH,
            wrapHorizontal: true
        )

        // 隣接ピクセル間の最大ジャンプが 0px ステップにならず滑らかであること
        let midRow = (outH / 2) * outW
        var maxStep: Float = 0
        for x in 0..<outW {
            let nextX = (x + 1) % outW
            maxStep = max(maxStep, abs(fused[midRow + nextX] - fused[midRow + x]))
        }
        XCTAssertLessThan(maxStep, 0.05, "パッチ欠損境界でフェザーが約分され鋭い段差が発生した: maxStep=\(maxStep)")
    }

    func testFitPatchToGlobalNegativeCorrelationRejectsCorruptedPatch() {
        let w = 64
        let h = 32
        var patchVals = [Float](repeating: 0, count: w * h)
        var globalVals = [Float](repeating: 0, count: w * h)
        for y in 0..<h {
            for x in 0..<w {
                let t = Float(x) / Float(w - 1)
                patchVals[y * w + x] = t
                globalVals[y * w + x] = 1.0 - t // 完全に負の相関（極性反転・破綻パッチ）
            }
        }
        let fit = DepthAnythingRunner.fitPatchToGlobalLeastSquares(
            patchValues: patchVals,
            patchW: w,
            patchH: h,
            globalValues: globalVals,
            globalW: w,
            globalH: h,
            x0Norm: 0.0,
            x1Norm: 1.0,
            y0Norm: 0.0,
            y1Norm: 1.0,
            wrapHorizontal: true
        )
        XCTAssertFalse(fit.isReliable, "負相関の破綻パッチは信頼性ゲートで棄却されるべき")

        // 実際に fusePanoramicPatches へ破綻パッチを混ぜても出力が [0, 1] 範囲内で破綻しないこと
        let specs = DepthAnythingRunner.makePanoramicPatchSpecs(aspect: 2.0, wrapHorizontal: true)
        XCTAssertGreaterThanOrEqual(specs[0].x1Norm - specs[0].x0Norm, 0.60, "360° ERP パッチは横長アスペクトを維持するべき")
        let corrupted = DepthAnythingRunner.PanoramicPatchResult(spec: specs[1], values: patchVals, width: w, height: h)
        let fused = DepthAnythingRunner.fusePanoramicPatches(
            patches: [corrupted],
            globalValues: globalVals,
            globalW: w,
            globalH: h,
            outW: 128,
            outH: 64,
            wrapHorizontal: true
        )
        XCTAssertTrue(fused.allSatisfy { $0 >= 0.0 && $0 <= 1.0 })
    }

    func testEquirectangular360ZenithPoleConvergenceDoesNotInjectGlobalArtifact() {
        let gW = 128
        let gH = 64
        let outW = 256
        let outH = 128

        // D_global (DAP) の天頂に異常な白丸 (1.0) + 黒欠け (0.0) アーティファクトがあるケースを模擬
        var globalVals = [Float](repeating: 0, count: gW * gH)
        for y in 0..<gH {
            let v = (Float(y) + 0.5) / Float(gH)
            for x in 0..<gW {
                let u = (Float(x) + 0.5) / Float(gW)
                if v < 0.08 {
                    globalVals[y * gW + x] = (u > 0.45 && u < 0.55) ? 0.0 : 1.0
                } else {
                    globalVals[y * gW + x] = 0.45 + 0.25 * sin(2.0 * Float.pi * u) * sin(Float.pi * v)
                }
            }
        }

        // パッチ側は全周とも自然な天頂 (0.55) ＋赤道帯の高精細ディテールを出力
        let specs = DepthAnythingRunner.makePanoramicPatchSpecs(aspect: 2.0, wrapHorizontal: true)
        let pW = 96
        let pH = 64
        var patches = [DepthAnythingRunner.PanoramicPatchResult]()
        for spec in specs {
            var pVals = [Float](repeating: 0, count: pW * pH)
            let spanX = spec.x1Norm - spec.x0Norm
            for py in 0..<pH {
                let v = (Float(py) + 0.5) / Float(pH)
                for px in 0..<pW {
                    let uL = (Float(px) + 0.5) / Float(pW)
                    let uRaw = spec.x0Norm + uL * spanX
                    let uWrap = uRaw - floor(uRaw)
                    let base: Float = (v < 0.12)
                        ? (0.55 + 0.02 * sin(2.0 * Float.pi * uWrap))
                        : (0.45 + 0.25 * sin(2.0 * Float.pi * uWrap) * sin(Float.pi * v))
                    let detail: Float = (v >= 0.15)
                        ? (0.05 * sin(2.0 * Float.pi * 20.0 * uWrap))
                        : 0.0
                    pVals[py * pW + px] = base + detail
                }
            }
            patches.append(DepthAnythingRunner.PanoramicPatchResult(spec: spec, values: pVals, width: pW, height: pH))
        }

        let fused = DepthAnythingRunner.fusePanoramicPatches(
            patches: patches,
            globalValues: globalVals,
            globalW: gW,
            globalH: gH,
            outW: outW,
            outH: outH,
            wrapHorizontal: true
        )

        // 1. D_global の白丸 (1.0) や黒欠け (0.0) が天頂へ転写されず、北極行 (oy = 0) が均一に収束すること
        let topRow = Array(fused[0..<outW])
        let topMin = topRow.min() ?? 0
        let topMax = topRow.max() ?? 1
        XCTAssertLessThan(topMax - topMin, 0.01, "北極行が水平円周で均一収束していない: min=\(topMin), max=\(topMax)")
        XCTAssertGreaterThan(topMin, 0.30, "D_global の黒欠け (0.0) が天頂に混入している: \(topMin)")
        XCTAssertLessThan(topMax, 0.80, "D_global の白丸 (1.0) が天頂に混入している: \(topMax)")

        // 2. 赤道帯 (v >= 0.15, oy = outH/2) のパッチ高精細ディテールが維持されていること
        let eqRow = (outH / 2) * outW
        var eqGrad: Float = 0
        for ox in 0..<(outW - 1) {
            eqGrad += abs(fused[eqRow + ox + 1] - fused[eqRow + ox])
        }
        eqGrad /= Float(outW - 1)
        XCTAssertGreaterThan(eqGrad, 0.01, "赤道帯の高精細ディテールが減衰している: \(eqGrad)")
    }

    func testDAPExplicitSelectionSkipsPatchHybridFor360ERP() {
        // DAP 360° を明示選択した 360° ERP (2:1 および 1.79:1) ではパッチハイブリッドで他エンジンを裏起動しないこと
        XCTAssertFalse(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .dapPanorama,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 0,
                aspect: 2.0,
                hasInstalledCandidates: true
            )
        )
        XCTAssertFalse(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .dapPanorama,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 0,
                aspect: 2752.0 / 1536.0,
                hasInstalledCandidates: true
            )
        )
        XCTAssertFalse(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .dapPanorama,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 1,
                aspect: 2.0,
                hasInstalledCandidates: true
            )
        )

        // 単眼エンジン (Depth Pro 2 H+ 等) 選択時はパッチハイブリッドが有効になること
        XCTAssertTrue(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .depthPro2Huge,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 0,
                aspect: 2752.0 / 1536.0,
                hasInstalledCandidates: true
            )
        )

        // 非 2:1 パノラマ (円筒 3:1 や半天球指定) では DAP 選択時でもパッチハイブリッドが有効になること
        XCTAssertTrue(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .dapPanorama,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 0,
                aspect: 3.0,
                hasInstalledCandidates: true
            )
        )
        XCTAssertTrue(
            DepthAnythingRunner.shouldUsePanoramicPatchHybrid(
                selectedEngine: .dapPanorama,
                allowPatchHybrid: true,
                enablePatchHybridInference: true,
                panoramaInputType: 2,
                aspect: 2.0,
                hasInstalledCandidates: true
            )
        )
    }

    func testResolveEngineStatusReflectsActualLastSourceTypeAndFallback() {
        let matched = DepthAnythingRunner.resolveEngineStatus(
            selectedEngine: .dapPanorama,
            isSelectedInstalled: true,
            isAnyInstalled: true,
            hasActiveDepth: true,
            isRestoredFromProject: false,
            lastSourceType: .dapPanorama
        )
        XCTAssertEqual(matched.tone, .active)
        XCTAssertTrue(matched.text.contains(DepthAnythingRunner.DepthEngine.dapPanorama.shortLabel))

        let fallback = DepthAnythingRunner.resolveEngineStatus(
            selectedEngine: .dapPanorama,
            isSelectedInstalled: true,
            isAnyInstalled: true,
            hasActiveDepth: true,
            isRestoredFromProject: false,
            lastSourceType: .depthPro2Huge
        )
        XCTAssertEqual(fallback.tone, .fallback)
        XCTAssertTrue(fallback.text.contains(DepthAnythingRunner.DepthSourceType.depthPro2Huge.rawValue))

        let notInstalledFallback = DepthAnythingRunner.resolveEngineStatus(
            selectedEngine: .depthPro2Huge,
            isSelectedInstalled: false,
            isAnyInstalled: true,
            hasActiveDepth: true,
            isRestoredFromProject: false,
            lastSourceType: .dapPanorama
        )
        XCTAssertEqual(notInstalledFallback.tone, .fallback)
        XCTAssertTrue(notInstalledFallback.text.contains(DepthAnythingRunner.DepthSourceType.dapPanorama.rawValue))
    }
}
