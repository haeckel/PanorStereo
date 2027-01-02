import Foundation
import SwiftUI
import StereoStudioCore

class AppSettings: ObservableObject, StereoErgonomicsSettings, StudioPresetDepthSettings {
    @AppStorage("modelPath") var modelPath: String = ""
    
    @Published var stereoMode: Int = UserDefaults.standard.object(forKey: "stereoMode") as? Int ?? 4 {
        didSet {
            UserDefaults.standard.set(stereoMode, forKey: "stereoMode")
            if stereoMode == 6 || stereoMode == 7 { // 2D または Depth表示モード時のみスワップ不要
                isSwapped = false
            }
        }
    }
    @Published var isSwapped: Bool = UserDefaults.standard.bool(forKey: "isSwapped") {
        didSet { UserDefaults.standard.set(isSwapped, forKey: "isSwapped") }
    }
    @AppStorage("isHalfSBS") var isHalfSBS: Bool = false
    @Published var displayMode: Int = UserDefaults.standard.object(forKey: "displayMode") as? Int ?? 7 {
        didSet { UserDefaults.standard.set(displayMode, forKey: "displayMode") }
    }
    @Published var isShowingTimeline: Bool = UserDefaults.standard.object(forKey: "isShowingTimeline") as? Bool ?? true {
        didSet { UserDefaults.standard.set(isShowingTimeline, forKey: "isShowingTimeline") }
    }
    @Published var isShowingInspector: Bool = UserDefaults.standard.object(forKey: "isShowingInspector") as? Bool ?? true {
        didSet { UserDefaults.standard.set(isShowingInspector, forKey: "isShowingInspector") }
    }
    
    @AppStorage("focus") var focus: Double = 0.0
    @AppStorage("depth") var depth: Double = 20.0
    @AppStorage("roll") var roll: Double = 0.0
    @AppStorage("backgroundColor") var backgroundColor: String = "#000000FF"
    @AppStorage("backgroundColorBottom") var backgroundColorBottom: String = "#333333FF"
    @AppStorage("bgMode") var bgMode: Int = 0 // 0: Solid, 1: Gradient
    @AppStorage("fov") var fov: Double = 35.0
    @AppStorage("zoomSensitivity") var zoomSensitivity: Double = 0.5
    @AppStorage("invertScrollZoom") var invertScrollZoom: Bool = false
    @AppStorage("modelOffset") var modelOffset: Double = 0.0
    @AppStorage("modelOffsetX") var modelOffsetX: Double = 0.0
    @AppStorage("modelOffsetY") var modelOffsetY: Double = 0.0
    @AppStorage("modelScale") var modelScale: Double = 1.0
    @AppStorage("blackPoint") var blackPoint: Double = 0.0
    @AppStorage("showFPS") var showFPS: Bool = false
    @AppStorage("previewResolutionScale") var previewResolutionScale: Double = 1.0
    @AppStorage("lightingEnabled") var lightingEnabled: Bool = false
    @AppStorage("lightAzimuth") var lightAzimuth: Double = 45.0
    @AppStorage("lightElevation") var lightElevation: Double = 50.0
    @AppStorage("lightIntensity") var lightIntensity: Double = 2.10
    @AppStorage("ambientIntensity") var ambientIntensity: Double = 2.20
    @AppStorage("shadowContrast") var shadowContrast: Double = 2.0
    @AppStorage("restoreBlackPointEnabled") var restoreBlackPointEnabled: Bool = false
    @Published var restoreBlackPoint: Double = 0.0
    @Published var brightness: Double = 0.0
    @Published var contrast: Double = 0.0

    @AppStorage("stereoBorderSize") var stereoBorderSize: Double = 5.0
    @AppStorage("stereoBorderColor") var stereoBorderColor: String = "#000000FF"
    /// 人間工学・パーシバル快適帯域（視差角最大約1.0°）に制限する安全リミッター
    @AppStorage("stereoSafetyLimitEnabled") var stereoSafetyLimitEnabled: Bool = false
    /// 動的フローティング・ウィンドウ (DFW: Dynamic Floating Window) モード
    /// 0: オフ, 1: 自動/動的 (飛び出し連動), 2: 常時固定
    @AppStorage("dfwMode") var dfwMode: Int = 0
    /// DFWの側端マスク幅比率 (0.01 ~ 0.08、標準 0.03 = 3%)
    @AppStorage("dfwAmount") var dfwAmount: Double = 0.03
    /// 飛び出し比率 (前駆空間比率: 0.0 ~ 0.25 = 0%〜25%、デフォルト 0.0 = 0%)
    /// 0%手前・100%奥をデフォルトとし、最大25%手前・75%奥まで任意設定可能
    @AppStorage("stereoPopOutRatio") var stereoPopOutRatio: Double = 0.0
    
    // MARK: - 案件4: 物理シネマ・リグ (Cinema Rig Mode) 設定
    /// 物理シネマ・リグモード（実寸mm/mベースのピュア平行光軸オフアキシス投影）の有効化
    @AppStorage("isCinemaRigMode") var isCinemaRigMode: Bool = false
    /// 基線長 (Interaxial Distance): mm単位 (デフォルト 64.0 mm = 人間の平均瞳孔間距離)
    @AppStorage("rigInteraxial") var rigInteraxial: Double = 64.0
    /// ゼロ視差面距離 (Convergence Distance / ZPP): メートル単位 (デフォルト 2.0 m)
    @AppStorage("rigConvergenceDistance") var rigConvergenceDistance: Double = 2.0
    /// 35mm換算焦点距離 (Focal Length): mm単位 (デフォルト 35.0 mm)
    @AppStorage("rigFocalLength") var rigFocalLength: Double = 35.0
    
    @AppStorage("customAspectWidth") var customAspectWidth: Double = 16.0
    @AppStorage("customAspectHeight") var customAspectHeight: Double = 9.0
    /// 読み込んだ元画像（オリジナル）の幅・高さ
    @AppStorage("originalImageWidth") var originalImageWidth: Double = 0.0
    @AppStorage("originalImageHeight") var originalImageHeight: Double = 0.0
    /// アスペクト比の表示フィット方式 (0: フィット / Fit / 余白あり, 1: フィル / Fill / 切り抜き)
    @Published var aspectFillMode: Int = UserDefaults.standard.object(forKey: "aspectFillMode") as? Int ?? 1 {
        didSet { UserDefaults.standard.set(aspectFillMode, forKey: "aspectFillMode") }
    }

    /// 各表示モードにおける基準アスペクト比を計算
    func baseAspectRatio(for mode: Int) -> Double {
        switch mode {
        case 1: return 16.0 / 9.0
        case 2: return 4.0 / 3.0
        case 3: return 1.0
        case 4: return 5.0 / 6.0
        case 6: return 9.0 / 16.0
        case 5:
            let w = max(0.1, customAspectWidth)
            let h = max(0.1, customAspectHeight)
            return w / h
        case 7:
            if originalImageWidth > 0 && originalImageHeight > 0 {
                return originalImageWidth / originalImageHeight
            }
            return 16.0 / 9.0
        default: return 16.0 / 9.0
        }
    }
    
    // Rendering Engine: Metal Native only (WebGL deprecated)
    var useMetalRenderer: Bool { true }
    
    // MARK: - DepthStereo (Depth Anything V2/V3, MoGe-2 & Apple Depth Pro Settings)
    /// 深度モデルエンジン:
    /// 0 = Depth Anything V2 Small (518px), 1 = Apple Depth Pro (1536px),
    /// 2 = Depth Anything 3 Mono-Large (504px), 3 = Depth Anything V2 Large (518px),
    /// 4 = MoGe-2 ViT-B Normal (504px), 5 = MoGe-2 ViT-L Normal (1104px),
    /// 6 = DAP Panorama 360° (1536x768),
    /// 7 = Depth Pro 2 S, 8 = Depth Pro 2 B, 9 = Depth Pro 2 L, 10 = Depth Pro 2 H+
    @AppStorage("depthModelEngine") var depthModelEngine: Int = 6
    /// Depth Pro 2 の高精細 720p 推論 (`res_1280x720`) を有効にする（大容量ユニファイドメモリ推奨）
    @AppStorage("depthPro2HighRes720p") var depthPro2HighRes720p: Bool = false
    @AppStorage("depthAnythingModelPath") var depthAnythingModelPath: String = ""
    @AppStorage("depthGamma") var depthGamma: Double = 1.0
    @AppStorage("depthContrast") var depthContrast: Double = 0.0
    @AppStorage("depthScale") var depthScale: Double = 1.0
    @AppStorage("invertDepth") var invertDepth: Bool = false
    /// 輪郭オクルージョン保護の有効/無効 (ON/OFF)
    @AppStorage("enableEdgeProtection") var enableEdgeProtection: Bool = false
    /// エッジ保護モード (0: ソフト連続メッシュ, 1: 2層LDIエッジ分離補完, 2: エッジブラー保護)
    @AppStorage("edgeProtectionMode") var edgeProtectionMode: Int = 1
    /// AI背景インペイント2層分離 (LaMa LDI) の有効/無効 (ON/OFF)
    @AppStorage("enableAILDIInpainting") var enableAILDIInpainting: Bool = false
    /// エッジの滑らかさ (0.0 ~ 1.0)
    @AppStorage("edgeSoftness") var edgeSoftness: Double = 0.35
    /// デプス可視化モード (0: 通常RGB, 1: Turboカラーマップ, 2: グレースケール視差)
    @Published var depthVisualizationMode: Int = 0
    /// HEIC内蔵ポートレートDisparityがある場合は優先使用する
    @AppStorage("preferEmbeddedHEICDepth") var preferEmbeddedHEICDepth: Bool = true
    
    // MARK: - Gururin 方式 360° 全天球パノラマ設定
    /// 360° 全天球パノラマモード (0: 自動判定, 1: 全天球パノラマ強制ON, 2: 平面展開図OFF)
    @AppStorage("panoramaViewMode") var panoramaViewMode: Int = 0
    /// パノラマ視野角 (FOV: 1.0° ~ 179.0°, Gururin デフォルト 120.0°)
    @AppStorage("panoramaFov") var panoramaFov: Double = 120.0
    /// パノラマカメラ距離 (Gururin 球半径500基準: 0 ~ 1212, デフォルト 606)
    @AppStorage("panoramaDistance") var panoramaDistance: Double = 606.0
    /// パノラマ投影方式 (0: Gururin 単一 BackSide 球面投影固定)
    @AppStorage("panoramaProjection") var panoramaProjection: Int = 0
    /// 天底三脚マスク（Nadir Protection）の有効/無効
    @AppStorage("enableNadirProtection") var enableNadirProtection: Bool = true
    /// 天底三脚マスクのカットオフ仰角（度数: -88.0° ~ -55.0°, 既定 -75.0°）
    @AppStorage("nadirCutoffDegrees") var nadirCutoffDegrees: Double = -75.0
    /// パノラマ入力画角タイプ (0: 自動判定, 1: 360° 全天球 ERP, 2: 180° 半天球, 3: 円筒/広角パノラマ)
    @AppStorage("panoramaInputType") var panoramaInputType: Int = 0
    /// パノラマ入力水平画角（円筒/広角時の参照角度: 60° ~ 360°）
    @AppStorage("panoramaInputHFOV") var panoramaInputHFOV: Double = 360.0
    /// 非2:1（または手動ON）時に大域＋オーバーラップパッチ融合推論 (Mode B) を有効にする
    @AppStorage("enablePatchHybridInference") var enablePatchHybridInference: Bool = false

    // MARK: - 360° 全天球 Equirectangular 3D 出力設定
    /// 出力トラック (0: 構図切り出し出力, 1: 360° 全天球 ERP 出力) — 起動時・新規読込時は常に 0 (構図切り出し) をデフォルトとする
    @Published var exportOutputTrack: Int = 0
    /// 全天球 ERP 出力解像度 ("4k", "8k", "native", "custom")
    @AppStorage("erpExportResolution") var erpExportResolution: String = "4k"
    /// 全天球 ERP カスタム横解像度 (1眼あたり, 256 ~ 8192)
    @AppStorage("erpCustomEyeWidth") var erpCustomEyeWidth: Double = 4096.0
    /// 全天球 ERP 静止画レイアウト (0: TB Full, 1: TB Half, 2: SBS Full, 3: SBS Half, 4: Vision Pro 空間写真 HEIC)
    @AppStorage("erpImageLayout") var erpImageLayout: Int = 0
    /// 全天球 ERP 動画フォーマット (0: Vision Pro MV-HEVC + APMP, 1: Quest/YouTube MP4 Top-Bottom, 2: Quest/YouTube MP4 SBS)
    @AppStorage("erpVideoFormat") var erpVideoFormat: Int = 0
    /// キーフレームなし時の全天球動画尺（秒）
    @AppStorage("erpStillVideoDuration") var erpStillVideoDuration: Double = 5.0

    // MARK: - 書き出し限定：ビューポート出力フレーム毎 AI 3D コンバージョン設定
    /// 構図切り出し動画書き出し時にフレーム毎 AI 深度推定 → DIBR 3D 化を行うか（デフォルト OFF）
    @AppStorage("exportPerFrame3DEnabled") var exportPerFrame3DEnabled: Bool = false
    /// フレーム毎 3D 変換で使用する優先深度エンジン（既定: Apple Depth Pro 2 Small）
    @AppStorage("exportPerFrame3DEngine") var exportPerFrame3DEngine: Int = StudioDepthEngine.depthPro2Small.rawValue
    /// 時間的平滑化（EMA による Depth Pumping 抑制: 0.0 ~ 1.0, 既定 0.65）
    @AppStorage("exportPerFrame3DTemporalSmoothing") var exportPerFrame3DTemporalSmoothing: Double = 0.65
    /// 深度正規化レンジを先頭フレーム基準で固定する（固定カメラワーク向け）
    @AppStorage("exportPerFrame3DLockRange") var exportPerFrame3DLockRange: Bool = false
    /// ステレオウィンドウ（ゼロ視差面）の自動追従を有効にするか（false = 固定ウィンドウで安定、デフォルト false）
    @AppStorage("exportPerFrame3DAutoFocus") var exportPerFrame3DAutoFocus: Bool = false
    /// 固定ステレオウィンドウ位置（0.0 = 奥基準 ~ 1.0 = 手前基準、デフォルト 0.65）
    @AppStorage("exportPerFrame3DFocusRatio") var exportPerFrame3DFocusRatio: Double = 0.65

    /// フレーム毎 3D 変換で実際に使用する実効視差強度 (%) — 「立体視」タブのステレオベース (depth) から算出
    var effectivePerFrame3DDisparityPercent: Double {
        min(6.0, max(0.0, depth * 0.1))
    }
    
    /// true: AI処理完了後にAIモデルを解放してメモリを返却（メモリ優先・デフォルト）
    /// false: AIモデルを常駐させ、連続処理を高速化（速度優先）
    @Published var releaseAIModelsAfterGeneration: Bool = UserDefaults.standard.object(forKey: "releaseAIModelsAfterGeneration") as? Bool ?? true {
        didSet { UserDefaults.standard.set(releaseAIModelsAfterGeneration, forKey: "releaseAIModelsAfterGeneration") }
    }
    
    @Published var useLargeTextMode: Bool = UserDefaults.standard.bool(forKey: "useLargeTextMode") {
        didSet {
            UserDefaults.standard.set(useLargeTextMode, forKey: "useLargeTextMode")
            StudioAccessibilityState.shared.useLargeTextMode = useLargeTextMode
        }
    }
    
    @Published var isModelLoaded: Bool = false
    @Published var isModelFileMissing: Bool = false
    @Published var isModelLoading: Bool = false
    @Published var currentProjectPath: String? = nil
    @Published var isDirty: Bool = false
    @Published var hasBookmarks: Bool = false
    @Published var isPreviewing: Bool = false
    @Published var isExportingVideo: Bool = false
    @Published var canUndo: Bool = false
    @Published var canRedo: Bool = false
    
    func updateUndoRedoState(from um: UndoManager?) {
        let u = um?.canUndo ?? false
        let r = um?.canRedo ?? false
        if self.canUndo != u { self.canUndo = u }
        if self.canRedo != r { self.canRedo = r }
    }
    
    var currentProjectURL: URL? {
        guard let path = currentProjectPath else { return nil }
        return URL(fileURLWithPath: path)
    }
    
    var isSharpMode: Bool {
        displayMode == 0
    }
    
    var isAIModelInstalled: Bool {
        DepthAnythingRunner.isAnyCoreMLModelInstalled
    }

    var isDepthAnythingModelInstalled: Bool {
        DepthAnythingRunner.isDefaultModelInstalled
    }
    
    init() {
        // Reset lighting defaults once for migration to the balanced defaults (v8)
        if !UserDefaults.standard.bool(forKey: "didMigrateLightingBalancedDefaults_v8") {
            self.lightIntensity = 2.10
            self.ambientIntensity = 2.20
            UserDefaults.standard.set(true, forKey: "didMigrateLightingBalancedDefaults_v8")
        }

        // Ensure releaseAIModelsAfterGeneration is true by default
        if UserDefaults.standard.object(forKey: "releaseAIModelsAfterGeneration") == nil {
            self.releaseAIModelsAfterGeneration = true
            UserDefaults.standard.set(true, forKey: "releaseAIModelsAfterGeneration")
        }

        // Gururin 単一表示仕様へのデフォルト移行 (v9)
        if !UserDefaults.standard.bool(forKey: "didMigrateGururinDefaults_v9") {
            self.panoramaFov = 120.0
            self.panoramaDistance = 606.0
            self.panoramaProjection = 0
            UserDefaults.standard.set(true, forKey: "didMigrateGururinDefaults_v9")
        }

        StudioAccessibilityState.shared.useLargeTextMode = self.useLargeTextMode
        StudioDirtyTracker.onMarkDirty = {
            AppSettings.shared.isDirty = true
        }
    }
    
    static let shared = AppSettings()
    
    var modelURL: URL? {
        guard !modelPath.isEmpty else { return nil }
        return URL(fileURLWithPath: modelPath)
    }

    func buildPanorPresetPayload() -> StudioPresetPayload {
        var payload = buildDepthPresetPayload(sourceApp: "PanorStereo")
        payload.panoramaDistance = panoramaDistance
        payload.panoramaViewMode = panoramaViewMode
        payload.panoramaProjection = panoramaProjection
        return payload
    }

    func applyPanorPresetPayload(_ payload: StudioPresetPayload) {
        applyDepthPresetPayload(payload, allowZeroDisplayMode: true)
        if let v = payload.panoramaDistance { panoramaDistance = v }
        if let v = payload.panoramaViewMode { panoramaViewMode = v }
        if let v = payload.panoramaProjection { panoramaProjection = v }
    }
}


