import SwiftUI
import UniformTypeIdentifiers


extension Color {
    static let palestineGreen = Color(red: 0.0, green: 0.48, blue: 0.24) // #007A3D
    static let palestineRed = Color(red: 0.81, green: 0.07, blue: 0.15) // #CE1126
    
    // 機能ごとの識別性を復元（国旗の緑と赤を取り入れつつ）
    static let darkBlue = Color(red: 0.0, green: 0.3, blue: 0.75) // 表示・ビューアー (Blue)
    static let keyframePurple = Color(red: 0.45, green: 0.3, blue: 0.9) // キーフレーム (Purple)
    static let darkPurple = Color(red: 0.35, green: 0.2, blue: 0.75) // 立体視・深度 (Dark Purple)
    static let motionPink = Color(red: 0.8, green: 0.25, blue: 0.6) // モーション (Pink)
    static let videoTeal = palestineGreen // 動画書き出し (Flag Green)
    static let brightGold = palestineRed // 画像書き出し (Flag Red)
    
    // 発光感のあるバリエーション
    static let brightBlue = Color(red: 0.4, green: 0.8, blue: 1.0)
    static let brightPurple = Color(red: 0.75, green: 0.65, blue: 1.0)
    static let brightPink = Color(red: 0.95, green: 0.5, blue: 0.8)
    static let brightTeal = Color(red: 0.0, green: 0.8, blue: 0.4)
}

// 3DGS 関連の拡張子定義
extension UTType {
    static var ply: UTType { UTType(filenameExtension: "ply")! }
    static var splat: UTType { UTType(filenameExtension: "splat")! }
    static var spz: UTType { UTType(filenameExtension: "spz")! }
    static var ksplat: UTType { UTType(filenameExtension: "ksplat")! }
}
/// キーフレーム・グローバル設定・レンダラー間で一貫して共有される表示・カメラ構図パラメータ（Single Source of Truth）
struct ViewParams: Codable, Equatable {
    var fov: Double
    var roll: Double
    var focus: Double
    var depth: Double
    var modelOffset: Double
    var modelOffsetX: Double
    var modelOffsetY: Double
    var modelScale: Double
    var stereoPopOutRatio: Double
    var isCinemaRigMode: Bool
    var rigInteraxial: Double
    var rigConvergenceDistance: Double
    var rigFocalLength: Double
    var lightingEnabled: Bool
    var lightAzimuth: Double
    var lightElevation: Double
    var lightIntensity: Double
    var ambientIntensity: Double
    var shadowContrast: Double
    var restoreBlackPoint: Double
    var brightness: Double
    var contrast: Double
    var panoramaDistance: Double
}

struct Bookmark: Identifiable, Codable, Equatable {
    var id: UUID
    var thumbnail: Data? // Base64 or raw data
    var position: [Double]
    var target: [Double]
    var up: [Double]
    var fov: Double
    var roll: Double
    var focus: Double
    var depth: Double
    var duration: Double = 5.0
    var waitTime: Double = 0.0
    var interpolation: String = "smooth"
    var fps: Int = 10
    var useFrameDrop: Bool = false
    var useCameraShake: Bool = false
    var shakeSpeed: Int = 5
    var videoPreset: String = "bookmark"
    var orbitAngle: Double = 15.0
    var orbitDirection: Int = 1
    var moveAxis: String = "horizontal"
    var moveAmount: Double = 0.75
    var repeats: Double = 1.0
    var modelOffset: Double = 0.0
    var modelOffsetX: Double = 0.0
    var modelOffsetY: Double = 0.0
    var modelScale: Double = 1.0
    var shakeAmount: Double = 0.30
    var swingPivot: Double = 0.0
    var pulseBeats: Int = 2
    var isLocked: Bool = false
    var stereoPopOutRatio: Double? = nil
    var isCinemaRigMode: Bool? = nil
    var rigInteraxial: Double? = nil
    var rigConvergenceDistance: Double? = nil
    var rigFocalLength: Double? = nil
    
    // リアルタイム陰影（ライティング）設定
    var lightingEnabled: Bool?
    var lightAzimuth: Double?
    var lightElevation: Double?
    var lightIntensity: Double?
    var ambientIntensity: Double?
    var shadowContrast: Double?
    
    // 画像調整設定
    var restoreBlackPoint: Double?
    var brightness: Double?
    var contrast: Double?
    var panoramaDistance: Double? = nil
    
    init(id: UUID, thumbnail: Data? = nil, position: [Double], target: [Double], up: [Double], fov: Double, roll: Double, focus: Double, depth: Double, duration: Double = 5.0, waitTime: Double = 0.0, interpolation: String = "smooth", fps: Int = 10, useFrameDrop: Bool = false, useCameraShake: Bool = false, shakeSpeed: Int = 5, shakeAmount: Double = 0.30, videoPreset: String = "bookmark", orbitAngle: Double = 15.0, orbitDirection: Int = 1, moveAxis: String = "horizontal", moveAmount: Double = 0.75, repeats: Double = 1.0, modelOffset: Double = 0.0, modelOffsetX: Double = 0.0, modelOffsetY: Double = 0.0, modelScale: Double = 1.0, swingPivot: Double = 0.0, isLocked: Bool = false, stereoPopOutRatio: Double? = nil, isCinemaRigMode: Bool? = nil, rigInteraxial: Double? = nil, rigConvergenceDistance: Double? = nil, rigFocalLength: Double? = nil, lightingEnabled: Bool? = nil, lightAzimuth: Double? = nil, lightElevation: Double? = nil, lightIntensity: Double? = nil, ambientIntensity: Double? = nil, shadowContrast: Double? = nil, restoreBlackPoint: Double? = nil, brightness: Double? = nil, contrast: Double? = nil, panoramaDistance: Double? = nil, pulseBeats: Int = 2) {
        self.id = id
        self.thumbnail = thumbnail
        self.position = position
        self.target = target
        self.up = up
        self.fov = fov
        self.roll = roll
        self.focus = focus
        self.depth = depth
        self.duration = duration
        self.waitTime = waitTime
        self.interpolation = interpolation
        self.fps = fps
        self.useFrameDrop = useFrameDrop
        self.useCameraShake = useCameraShake
        self.shakeSpeed = shakeSpeed
        self.videoPreset = videoPreset
        self.orbitAngle = orbitAngle
        self.orbitDirection = orbitDirection
        self.moveAxis = moveAxis
        self.moveAmount = moveAmount
        self.repeats = repeats
        self.modelOffset = modelOffset
        self.modelOffsetX = modelOffsetX
        self.modelOffsetY = modelOffsetY
        self.modelScale = modelScale
        self.shakeAmount = shakeAmount
        self.swingPivot = swingPivot
        self.pulseBeats = pulseBeats
        self.isLocked = isLocked
        self.stereoPopOutRatio = stereoPopOutRatio
        self.isCinemaRigMode = isCinemaRigMode
        self.rigInteraxial = rigInteraxial
        self.rigConvergenceDistance = rigConvergenceDistance
        self.rigFocalLength = rigFocalLength
        
        self.lightingEnabled = lightingEnabled
        self.lightAzimuth = lightAzimuth
        self.lightElevation = lightElevation
        self.lightIntensity = lightIntensity
        self.ambientIntensity = ambientIntensity
        self.shadowContrast = shadowContrast
        
        self.restoreBlackPoint = restoreBlackPoint
        self.brightness = brightness
        self.contrast = contrast
        self.panoramaDistance = panoramaDistance
    }

    enum CodingKeys: String, CodingKey {
        case id, thumbnail, position, target, up, fov, roll, focus, depth, duration, waitTime, interpolation, fps, useFrameDrop, useCameraShake, shakeSpeed, videoPreset, orbitAngle, orbitDirection, moveAxis, moveAmount, repeats, modelOffset, modelOffsetX, modelOffsetY, modelScale, swingPivot, shakeAmount, pulseBeats, isLocked, stereoPopOutRatio, isCinemaRigMode, rigInteraxial, rigConvergenceDistance, rigFocalLength
        case lightingEnabled, lightAzimuth, lightElevation, lightIntensity, ambientIntensity, shadowContrast
        case restoreBlackPoint, brightness, contrast, panoramaDistance
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        thumbnail = try container.decodeIfPresent(Data.self, forKey: .thumbnail)
        position = try container.decode([Double].self, forKey: .position)
        target = try container.decode([Double].self, forKey: .target)
        up = try container.decode([Double].self, forKey: .up)
        fov = try container.decode(Double.self, forKey: .fov)
        roll = try container.decode(Double.self, forKey: .roll)
        focus = try container.decode(Double.self, forKey: .focus)
        depth = try container.decode(Double.self, forKey: .depth)
        stereoPopOutRatio = try container.decodeIfPresent(Double.self, forKey: .stereoPopOutRatio)
        isCinemaRigMode = try container.decodeIfPresent(Bool.self, forKey: .isCinemaRigMode)
        rigInteraxial = try container.decodeIfPresent(Double.self, forKey: .rigInteraxial)
        rigConvergenceDistance = try container.decodeIfPresent(Double.self, forKey: .rigConvergenceDistance)
        rigFocalLength = try container.decodeIfPresent(Double.self, forKey: .rigFocalLength)
        duration = try container.decodeIfPresent(Double.self, forKey: .duration) ?? 5.0
        waitTime = try container.decodeIfPresent(Double.self, forKey: .waitTime) ?? 0.0
        interpolation = try container.decodeIfPresent(String.self, forKey: .interpolation) ?? "smooth"
        fps = try container.decodeIfPresent(Int.self, forKey: .fps) ?? 10
        useFrameDrop = try container.decodeIfPresent(Bool.self, forKey: .useFrameDrop) ?? false
        useCameraShake = try container.decodeIfPresent(Bool.self, forKey: .useCameraShake) ?? false
        shakeSpeed = try container.decodeIfPresent(Int.self, forKey: .shakeSpeed) ?? 5
        videoPreset = try container.decodeIfPresent(String.self, forKey: .videoPreset) ?? "bookmark"
        orbitAngle = try container.decodeIfPresent(Double.self, forKey: .orbitAngle) ?? 15.0
        orbitDirection = try container.decodeIfPresent(Int.self, forKey: .orbitDirection) ?? 1
        moveAxis = try container.decodeIfPresent(String.self, forKey: .moveAxis) ?? "horizontal"
        moveAmount = try container.decodeIfPresent(Double.self, forKey: .moveAmount) ?? 0.75
        repeats = try container.decodeIfPresent(Double.self, forKey: .repeats) ?? 1.0
        modelOffset = try container.decodeIfPresent(Double.self, forKey: .modelOffset) ?? 0.0
        modelOffsetX = try container.decodeIfPresent(Double.self, forKey: .modelOffsetX) ?? 0.0
        modelOffsetY = try container.decodeIfPresent(Double.self, forKey: .modelOffsetY) ?? 0.0
        modelScale = try container.decodeIfPresent(Double.self, forKey: .modelScale) ?? 1.0
        swingPivot = try container.decodeIfPresent(Double.self, forKey: .swingPivot) ?? 0.0
        shakeAmount = try container.decodeIfPresent(Double.self, forKey: .shakeAmount) ?? 0.30
        pulseBeats = try container.decodeIfPresent(Int.self, forKey: .pulseBeats) ?? 2
        isLocked = try container.decodeIfPresent(Bool.self, forKey: .isLocked) ?? false
        
        lightingEnabled = try container.decodeIfPresent(Bool.self, forKey: .lightingEnabled)
        lightAzimuth = try container.decodeIfPresent(Double.self, forKey: .lightAzimuth)
        lightElevation = try container.decodeIfPresent(Double.self, forKey: .lightElevation)
        lightIntensity = try container.decodeIfPresent(Double.self, forKey: .lightIntensity)
        ambientIntensity = try container.decodeIfPresent(Double.self, forKey: .ambientIntensity)
        shadowContrast = try container.decodeIfPresent(Double.self, forKey: .shadowContrast)
        
        restoreBlackPoint = try container.decodeIfPresent(Double.self, forKey: .restoreBlackPoint)
        brightness = try container.decodeIfPresent(Double.self, forKey: .brightness)
        contrast = try container.decodeIfPresent(Double.self, forKey: .contrast)
        panoramaDistance = try container.decodeIfPresent(Double.self, forKey: .panoramaDistance)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(thumbnail, forKey: .thumbnail)
        try container.encode(position, forKey: .position)
        try container.encode(target, forKey: .target)
        try container.encode(up, forKey: .up)
        try container.encode(fov, forKey: .fov)
        try container.encode(roll, forKey: .roll)
        try container.encode(focus, forKey: .focus)
        try container.encode(depth, forKey: .depth)
        try container.encodeIfPresent(stereoPopOutRatio, forKey: .stereoPopOutRatio)
        try container.encodeIfPresent(isCinemaRigMode, forKey: .isCinemaRigMode)
        try container.encodeIfPresent(rigInteraxial, forKey: .rigInteraxial)
        try container.encodeIfPresent(rigConvergenceDistance, forKey: .rigConvergenceDistance)
        try container.encodeIfPresent(rigFocalLength, forKey: .rigFocalLength)
        try container.encode(duration, forKey: .duration)
        try container.encode(waitTime, forKey: .waitTime)
        try container.encode(interpolation, forKey: .interpolation)
        try container.encode(fps, forKey: .fps)
        try container.encode(useFrameDrop, forKey: .useFrameDrop)
        try container.encode(useCameraShake, forKey: .useCameraShake)
        try container.encode(shakeSpeed, forKey: .shakeSpeed)
        try container.encode(videoPreset, forKey: .videoPreset)
        try container.encode(orbitAngle, forKey: .orbitAngle)
        try container.encode(orbitDirection, forKey: .orbitDirection)
        try container.encode(moveAxis, forKey: .moveAxis)
        try container.encode(moveAmount, forKey: .moveAmount)
        try container.encode(repeats, forKey: .repeats)
        try container.encode(modelOffset, forKey: .modelOffset)
        try container.encode(modelOffsetX, forKey: .modelOffsetX)
        try container.encode(modelOffsetY, forKey: .modelOffsetY)
        try container.encode(modelScale, forKey: .modelScale)
        try container.encode(swingPivot, forKey: .swingPivot)
        try container.encode(shakeAmount, forKey: .shakeAmount)
        try container.encode(pulseBeats, forKey: .pulseBeats)
        try container.encode(isLocked, forKey: .isLocked)
        
        try container.encodeIfPresent(lightingEnabled, forKey: .lightingEnabled)
        try container.encodeIfPresent(lightAzimuth, forKey: .lightAzimuth)
        try container.encodeIfPresent(lightElevation, forKey: .lightElevation)
        try container.encodeIfPresent(lightIntensity, forKey: .lightIntensity)
        try container.encodeIfPresent(ambientIntensity, forKey: .ambientIntensity)
        try container.encodeIfPresent(shadowContrast, forKey: .shadowContrast)
        
        try container.encodeIfPresent(restoreBlackPoint, forKey: .restoreBlackPoint)
        try container.encodeIfPresent(brightness, forKey: .brightness)
        try container.encodeIfPresent(contrast, forKey: .contrast)
        try container.encodeIfPresent(panoramaDistance, forKey: .panoramaDistance)
    }

    /// キーフレームが保持する表示・構図パラメータ一式（Single Source of Truth 変換）
    var viewParams: ViewParams {
        get {
            ViewParams(
                fov: fov,
                roll: roll,
                focus: focus,
                depth: depth,
                modelOffset: modelOffset,
                modelOffsetX: modelOffsetX,
                modelOffsetY: modelOffsetY,
                modelScale: modelScale,
                stereoPopOutRatio: stereoPopOutRatio ?? 0.0,
                isCinemaRigMode: isCinemaRigMode ?? false,
                rigInteraxial: rigInteraxial ?? StereoErgonomics.interaxialMmFromDepth(depth),
                rigConvergenceDistance: rigConvergenceDistance ?? 2.0,
                rigFocalLength: rigFocalLength ?? StereoErgonomics.focalLengthMmFromFovDegrees(fov),
                lightingEnabled: lightingEnabled ?? false,
                lightAzimuth: lightAzimuth ?? 45.0,
                lightElevation: lightElevation ?? 50.0,
                lightIntensity: lightIntensity ?? 2.10,
                ambientIntensity: ambientIntensity ?? 2.20,
                shadowContrast: shadowContrast ?? 2.0,
                restoreBlackPoint: restoreBlackPoint ?? 0.0,
                brightness: brightness ?? 0.0,
                contrast: contrast ?? 0.0,
                panoramaDistance: panoramaDistance ?? 0.0
            )
        }
        set {
            fov = newValue.fov
            roll = newValue.roll
            focus = newValue.focus
            depth = newValue.depth
            modelOffset = newValue.modelOffset
            modelOffsetX = newValue.modelOffsetX
            modelOffsetY = newValue.modelOffsetY
            modelScale = newValue.modelScale
            stereoPopOutRatio = newValue.stereoPopOutRatio
            isCinemaRigMode = newValue.isCinemaRigMode
            rigInteraxial = newValue.rigInteraxial
            rigConvergenceDistance = newValue.rigConvergenceDistance
            rigFocalLength = newValue.rigFocalLength
            lightingEnabled = newValue.lightingEnabled
            lightAzimuth = newValue.lightAzimuth
            lightElevation = newValue.lightElevation
            lightIntensity = newValue.lightIntensity
            ambientIntensity = newValue.ambientIntensity
            shadowContrast = newValue.shadowContrast
            restoreBlackPoint = newValue.restoreBlackPoint
            brightness = newValue.brightness
            contrast = newValue.contrast
            panoramaDistance = newValue.panoramaDistance
        }
    }

    /// 既存キーフレームのIDとモーション設定（duration等）を維持したまま、カメラ姿勢・サムネイル・表示パラメータを一括更新する
    mutating func applyVisualContent(from content: Bookmark) {
        thumbnail = content.thumbnail
        position = content.position
        target = content.target
        up = content.up
        viewParams = content.viewParams
    }

    /// 新しいUUIDでキーフレームの全フィールドを漏れなく複製する
    func duplicated(newId: UUID = UUID()) -> Bookmark {
        var copy = self
        copy.id = newId
        return copy
    }
}

struct ProjectSettings: Codable {
    let stereoMode: Int
    let focus: Double
    let depth: Double
    let roll: Double
    let bgMode: Int
    let backgroundColor: String
    let backgroundColorBottom: String
    let displayMode: Int
    let aspectFillMode: Int?
    let stereoBorderSize: Double
    let stereoBorderColor: String
    let stereoSafetyLimitEnabled: Bool?
    let dfwMode: Int?
    let dfwAmount: Double?
    let stereoPopOutRatio: Double?
    let isCinemaRigMode: Bool?
    let rigInteraxial: Double?
    let rigConvergenceDistance: Double?
    let rigFocalLength: Double?
    let fov: Double
    let isSwapped: Bool
    let modelOffset: Double
    let modelOffsetX: Double
    let modelOffsetY: Double
    let modelScale: Double
    
    // プロジェクト全体のライティング設定
    let lightingEnabled: Bool
    let lightAzimuth: Double
    let lightElevation: Double
    let lightIntensity: Double

    // DepthStereo トーンカーブ & 輪郭保護設定
    let depthGamma: Double?
    let depthContrast: Double?
    let depthScale: Double?
    let invertDepth: Bool?
    let enableEdgeProtection: Bool?
    let edgeProtectionMode: Int?
    let enableAILDIInpainting: Bool?
    let edgeSoftness: Double?
    let panoramaDistance: Double?
    let panoramaViewMode: Int?
    let panoramaProjection: Int?

    enum CodingKeys: String, CodingKey {
        case stereoMode, focus, depth, roll, bgMode, backgroundColor, backgroundColorBottom, displayMode, aspectFillMode, stereoBorderSize, stereoBorderColor, stereoSafetyLimitEnabled, dfwMode, dfwAmount, stereoPopOutRatio, isCinemaRigMode, rigInteraxial, rigConvergenceDistance, rigFocalLength, fov, isSwapped, modelOffset, modelOffsetX, modelOffsetY, modelScale
        case lightingEnabled, lightAzimuth, lightElevation, lightIntensity
        case depthGamma, depthContrast, depthScale, invertDepth, enableEdgeProtection, edgeProtectionMode, enableAILDIInpainting, edgeSoftness
        case panoramaDistance, panoramaViewMode, panoramaProjection
    }

    init(stereoMode: Int, focus: Double, depth: Double, roll: Double, bgMode: Int, backgroundColor: String, backgroundColorBottom: String, displayMode: Int, aspectFillMode: Int? = nil, stereoBorderSize: Double, stereoBorderColor: String, stereoSafetyLimitEnabled: Bool? = nil, dfwMode: Int? = nil, dfwAmount: Double? = nil, stereoPopOutRatio: Double? = nil, isCinemaRigMode: Bool? = nil, rigInteraxial: Double? = nil, rigConvergenceDistance: Double? = nil, rigFocalLength: Double? = nil, fov: Double, isSwapped: Bool, modelOffset: Double, modelOffsetX: Double, modelOffsetY: Double, modelScale: Double, lightingEnabled: Bool, lightAzimuth: Double, lightElevation: Double, lightIntensity: Double, depthGamma: Double? = nil, depthContrast: Double? = nil, depthScale: Double? = nil, invertDepth: Bool? = nil, enableEdgeProtection: Bool? = nil, edgeProtectionMode: Int? = nil, enableAILDIInpainting: Bool? = nil, edgeSoftness: Double? = nil, panoramaDistance: Double? = nil, panoramaViewMode: Int? = nil, panoramaProjection: Int? = nil) {
        self.stereoMode = stereoMode
        self.focus = focus
        self.depth = depth
        self.roll = roll
        self.bgMode = bgMode
        self.backgroundColor = backgroundColor
        self.backgroundColorBottom = backgroundColorBottom
        self.displayMode = displayMode
        self.aspectFillMode = aspectFillMode
        self.stereoBorderSize = stereoBorderSize
        self.stereoBorderColor = stereoBorderColor
        self.stereoSafetyLimitEnabled = stereoSafetyLimitEnabled
        self.dfwMode = dfwMode
        self.dfwAmount = dfwAmount
        self.stereoPopOutRatio = stereoPopOutRatio
        self.isCinemaRigMode = isCinemaRigMode
        self.rigInteraxial = rigInteraxial
        self.rigConvergenceDistance = rigConvergenceDistance
        self.rigFocalLength = rigFocalLength
        self.fov = fov
        self.isSwapped = isSwapped
        self.modelOffset = modelOffset
        self.modelOffsetX = modelOffsetX
        self.modelOffsetY = modelOffsetY
        self.modelScale = modelScale
        
        self.lightingEnabled = lightingEnabled
        self.lightAzimuth = lightAzimuth
        self.lightElevation = lightElevation
        self.lightIntensity = lightIntensity

        self.depthGamma = depthGamma
        self.depthContrast = depthContrast
        self.depthScale = depthScale
        self.invertDepth = invertDepth
        self.enableEdgeProtection = enableEdgeProtection
        self.edgeProtectionMode = edgeProtectionMode
        self.enableAILDIInpainting = enableAILDIInpainting
        self.edgeSoftness = edgeSoftness
        self.panoramaDistance = panoramaDistance
        self.panoramaViewMode = panoramaViewMode
        self.panoramaProjection = panoramaProjection
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        stereoMode = try container.decodeIfPresent(Int.self, forKey: .stereoMode) ?? 4
        focus = try container.decodeIfPresent(Double.self, forKey: .focus) ?? 0.0
        depth = try container.decodeIfPresent(Double.self, forKey: .depth) ?? 20.0
        roll = try container.decodeIfPresent(Double.self, forKey: .roll) ?? 0.0
        bgMode = try container.decodeIfPresent(Int.self, forKey: .bgMode) ?? 0
        backgroundColor = try container.decodeIfPresent(String.self, forKey: .backgroundColor) ?? "#000000FF"
        backgroundColorBottom = try container.decodeIfPresent(String.self, forKey: .backgroundColorBottom) ?? "#333333FF"
        displayMode = try container.decodeIfPresent(Int.self, forKey: .displayMode) ?? 7
        aspectFillMode = try container.decodeIfPresent(Int.self, forKey: .aspectFillMode)
        stereoBorderSize = try container.decodeIfPresent(Double.self, forKey: .stereoBorderSize) ?? 5.0
        stereoBorderColor = try container.decodeIfPresent(String.self, forKey: .stereoBorderColor) ?? "#000000FF"
        stereoSafetyLimitEnabled = try container.decodeIfPresent(Bool.self, forKey: .stereoSafetyLimitEnabled)
        dfwMode = try container.decodeIfPresent(Int.self, forKey: .dfwMode)
        dfwAmount = try container.decodeIfPresent(Double.self, forKey: .dfwAmount)
        stereoPopOutRatio = try container.decodeIfPresent(Double.self, forKey: .stereoPopOutRatio)
        isCinemaRigMode = try container.decodeIfPresent(Bool.self, forKey: .isCinemaRigMode)
        rigInteraxial = try container.decodeIfPresent(Double.self, forKey: .rigInteraxial)
        rigConvergenceDistance = try container.decodeIfPresent(Double.self, forKey: .rigConvergenceDistance)
        rigFocalLength = try container.decodeIfPresent(Double.self, forKey: .rigFocalLength)
        fov = try container.decodeIfPresent(Double.self, forKey: .fov) ?? 35.0
        isSwapped = try container.decodeIfPresent(Bool.self, forKey: .isSwapped) ?? false
        modelOffset = try container.decodeIfPresent(Double.self, forKey: .modelOffset) ?? 0.0
        modelOffsetX = try container.decodeIfPresent(Double.self, forKey: .modelOffsetX) ?? 0.0
        modelOffsetY = try container.decodeIfPresent(Double.self, forKey: .modelOffsetY) ?? 0.0
        modelScale = try container.decodeIfPresent(Double.self, forKey: .modelScale) ?? 1.0
        
        lightingEnabled = try container.decodeIfPresent(Bool.self, forKey: .lightingEnabled) ?? false
        lightAzimuth = try container.decodeIfPresent(Double.self, forKey: .lightAzimuth) ?? 45.0
        lightElevation = try container.decodeIfPresent(Double.self, forKey: .lightElevation) ?? 50.0
        lightIntensity = try container.decodeIfPresent(Double.self, forKey: .lightIntensity) ?? 2.10

        depthGamma = try container.decodeIfPresent(Double.self, forKey: .depthGamma)
        depthContrast = try container.decodeIfPresent(Double.self, forKey: .depthContrast)
        depthScale = try container.decodeIfPresent(Double.self, forKey: .depthScale)
        invertDepth = try container.decodeIfPresent(Bool.self, forKey: .invertDepth)
        enableEdgeProtection = try container.decodeIfPresent(Bool.self, forKey: .enableEdgeProtection)
        edgeProtectionMode = try container.decodeIfPresent(Int.self, forKey: .edgeProtectionMode)
        enableAILDIInpainting = try container.decodeIfPresent(Bool.self, forKey: .enableAILDIInpainting)
        edgeSoftness = try container.decodeIfPresent(Double.self, forKey: .edgeSoftness)
        panoramaDistance = try container.decodeIfPresent(Double.self, forKey: .panoramaDistance)
        panoramaViewMode = try container.decodeIfPresent(Int.self, forKey: .panoramaViewMode)
        panoramaProjection = try container.decodeIfPresent(Int.self, forKey: .panoramaProjection)
    }

    /// プロジェクト保存設定を AppSettings へ漏れなく一括復元する
    func applyToAppSettings(_ settings: AppSettings) {
        settings.stereoMode = stereoMode
        settings.bgMode = bgMode
        settings.backgroundColor = backgroundColor
        settings.backgroundColorBottom = backgroundColorBottom
        settings.displayMode = displayMode
        if let aspectFillMode = aspectFillMode { settings.aspectFillMode = aspectFillMode }
        settings.stereoBorderSize = stereoBorderSize
        settings.stereoBorderColor = stereoBorderColor
        settings.stereoSafetyLimitEnabled = stereoSafetyLimitEnabled ?? false
        if let dfwMode = dfwMode { settings.dfwMode = dfwMode }
        if let dfwAmount = dfwAmount { settings.dfwAmount = dfwAmount }
        settings.isSwapped = isSwapped

        if let depthGamma = depthGamma { settings.depthGamma = depthGamma }
        if let depthContrast = depthContrast { settings.depthContrast = depthContrast }
        if let depthScale = depthScale { settings.depthScale = depthScale }
        if let invertDepth = invertDepth { settings.invertDepth = invertDepth }
        if let enableEdgeProtection = enableEdgeProtection { settings.enableEdgeProtection = enableEdgeProtection }
        if let edgeProtectionMode = edgeProtectionMode { settings.edgeProtectionMode = edgeProtectionMode }
        if let enableAILDIInpainting = enableAILDIInpainting { settings.enableAILDIInpainting = enableAILDIInpainting }
        if let edgeSoftness = edgeSoftness { settings.edgeSoftness = edgeSoftness }
        if let panoramaViewMode = panoramaViewMode { settings.panoramaViewMode = panoramaViewMode }
        if let panoramaProjection = panoramaProjection { settings.panoramaProjection = panoramaProjection }

        settings.viewParams = ViewParams(
            fov: fov,
            roll: roll,
            focus: focus,
            depth: depth,
            modelOffset: modelOffset,
            modelOffsetX: modelOffsetX,
            modelOffsetY: modelOffsetY,
            modelScale: modelScale,
            stereoPopOutRatio: stereoPopOutRatio ?? 0.0,
            isCinemaRigMode: isCinemaRigMode ?? false,
            rigInteraxial: rigInteraxial ?? StereoErgonomics.interaxialMmFromDepth(depth),
            rigConvergenceDistance: rigConvergenceDistance ?? 2.0,
            rigFocalLength: rigFocalLength ?? StereoErgonomics.focalLengthMmFromFovDegrees(fov),
            lightingEnabled: lightingEnabled,
            lightAzimuth: lightAzimuth,
            lightElevation: lightElevation,
            lightIntensity: lightIntensity,
            ambientIntensity: 2.20,
            shadowContrast: 2.0,
            restoreBlackPoint: 0.0,
            brightness: 0.0,
            contrast: 0.0,
            panoramaDistance: panoramaDistance ?? 0.0
        )
    }
}

extension AppSettings {
    /// グローバル設定と ViewParams の双方向一括変換（Single Source of Truth）
    var viewParams: ViewParams {
        get {
            ViewParams(
                fov: fov,
                roll: roll,
                focus: focus,
                depth: depth,
                modelOffset: modelOffset,
                modelOffsetX: modelOffsetX,
                modelOffsetY: modelOffsetY,
                modelScale: modelScale,
                stereoPopOutRatio: stereoPopOutRatio,
                isCinemaRigMode: isCinemaRigMode,
                rigInteraxial: rigInteraxial,
                rigConvergenceDistance: rigConvergenceDistance,
                rigFocalLength: rigFocalLength,
                lightingEnabled: lightingEnabled,
                lightAzimuth: lightAzimuth,
                lightElevation: lightElevation,
                lightIntensity: lightIntensity,
                ambientIntensity: ambientIntensity,
                shadowContrast: shadowContrast,
                restoreBlackPoint: restoreBlackPoint,
                brightness: brightness,
                contrast: contrast,
                panoramaDistance: panoramaDistance
            )
        }
        set {
            focus = newValue.focus
            depth = newValue.depth
            stereoPopOutRatio = newValue.stereoPopOutRatio
            isCinemaRigMode = newValue.isCinemaRigMode
            rigInteraxial = newValue.rigInteraxial
            rigConvergenceDistance = newValue.rigConvergenceDistance
            rigFocalLength = newValue.rigFocalLength
            roll = newValue.roll
            fov = newValue.fov
            panoramaFov = newValue.fov
            panoramaDistance = newValue.panoramaDistance
            modelOffset = newValue.modelOffset
            modelOffsetX = newValue.modelOffsetX
            modelOffsetY = newValue.modelOffsetY
            modelScale = newValue.modelScale
            lightingEnabled = newValue.lightingEnabled
            lightAzimuth = newValue.lightAzimuth
            lightElevation = newValue.lightElevation
            lightIntensity = newValue.lightIntensity
            ambientIntensity = newValue.ambientIntensity
            shadowContrast = newValue.shadowContrast
            restoreBlackPoint = newValue.restoreBlackPoint
            brightness = newValue.brightness
            contrast = newValue.contrast
        }
    }
}

struct ProjectData: Codable {
    let plyPath: String?
    let bookmarks: [Bookmark]
    let settings: ProjectSettings
    let exportPreset: String
    let exportDuration: Double
    let exportRepeats: Int
    let isSmoothTransition: Bool
    let isPlayContinuously: Bool
    let isLoopSequence: Bool
    let exportFrameDrop: Int
    let useFrameDrop: Bool
    let depthMapData: Data?
    let depthSourceType: String?

    enum CodingKeys: String, CodingKey {
        case plyPath, bookmarks, settings, exportPreset, exportDuration, exportRepeats, isSmoothTransition, isPlayContinuously, isLoopSequence, exportFrameDrop, useFrameDrop
        case depthMapData, depthSourceType
    }

    init(plyPath: String?, bookmarks: [Bookmark], settings: ProjectSettings, exportPreset: String, exportDuration: Double, exportRepeats: Int, isSmoothTransition: Bool, isPlayContinuously: Bool, isLoopSequence: Bool, exportFrameDrop: Int, useFrameDrop: Bool, depthMapData: Data? = nil, depthSourceType: String? = nil) {
        self.plyPath = plyPath
        self.bookmarks = bookmarks
        self.settings = settings
        self.exportPreset = exportPreset
        self.exportDuration = exportDuration
        self.exportRepeats = exportRepeats
        self.isSmoothTransition = isSmoothTransition
        self.isPlayContinuously = isPlayContinuously
        self.isLoopSequence = isLoopSequence
        self.exportFrameDrop = exportFrameDrop
        self.useFrameDrop = useFrameDrop
        self.depthMapData = depthMapData
        self.depthSourceType = depthSourceType
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        plyPath = try container.decodeIfPresent(String.self, forKey: .plyPath)
        bookmarks = try container.decode([Bookmark].self, forKey: .bookmarks)
        settings = try container.decode(ProjectSettings.self, forKey: .settings)
        exportPreset = try container.decodeIfPresent(String.self, forKey: .exportPreset) ?? "bookmark"
        exportDuration = try container.decodeIfPresent(Double.self, forKey: .exportDuration) ?? 5.0
        
        // Handle legacy Double repeats or Int
        if let d = try? container.decodeIfPresent(Double.self, forKey: .exportRepeats) {
            exportRepeats = Int(d)
        } else {
            exportRepeats = try container.decodeIfPresent(Int.self, forKey: .exportRepeats) ?? 1
        }
        
        isSmoothTransition = try container.decodeIfPresent(Bool.self, forKey: .isSmoothTransition) ?? true
        isPlayContinuously = try container.decodeIfPresent(Bool.self, forKey: .isPlayContinuously) ?? true
        isLoopSequence = try container.decodeIfPresent(Bool.self, forKey: .isLoopSequence) ?? true
        exportFrameDrop = try container.decodeIfPresent(Int.self, forKey: .exportFrameDrop) ?? 60
        useFrameDrop = try container.decodeIfPresent(Bool.self, forKey: .useFrameDrop) ?? false
        depthMapData = try container.decodeIfPresent(Data.self, forKey: .depthMapData)
        depthSourceType = try container.decodeIfPresent(String.self, forKey: .depthSourceType)
    }
}


struct ContentView: View {
    @StateObject fileprivate var runner = SHARPModelRunner()
    @StateObject fileprivate var settings = AppSettings.shared
    @Environment(\.undoManager) fileprivate var undoManager
    @StateObject fileprivate var updateManager = UpdateManager.shared
    @State fileprivate var isShowingUpdateSheet = false
    
    @State fileprivate var outputPLYURL: URL?
    @State fileprivate var missingPLYPath: String?
    @State fileprivate var errorMessage: String?
    @State fileprivate var isAutoCapturingInitialKeyframe = false
    
    // Viewer States
    @State fileprivate var saveImageSignal: Int = 0
    @State fileprivate var depthExportFormat: String = "depthOnly"
    @State fileprivate var exportDepthVideo: Bool = false
    @State fileprivate var exportRGBDVideo: Bool = false
    @State fileprivate var isShowingPLYPreview = false
    @State fileprivate var cameraX: Double = 0.0
    @State fileprivate var cameraY: Double = 0.0
    @State fileprivate var cameraZ: Double = 0.0
    @State fileprivate var cameraTheta: Double = 180.0
    @State fileprivate var cameraPhi: Double = 90.0
    
    // Sheet States
    
    // UI States
    @AppStorage("selectedInspectorTab") fileprivate var selectedInspectorTab: Int = 0
    @State fileprivate var isAdjustingRoll = false
    @State fileprivate var lastStereoMode: Int = 0
    @State fileprivate var isViewerControlsExpanded = true
    @State fileprivate var isKeyframeSettingsExpanded = true
    @State fileprivate var isKeyframeMotionExpanded = true
    @State fileprivate var isExportSettingsExpanded = true
    @State fileprivate var scrollTarget: String? = nil
    @State fileprivate var isInteractingWithPreview = false
    @State fileprivate var wasActuallyInteracted = false // Tracks genuine physical user drag/scroll events
    @State fileprivate var autoSaveEnabled = false // Master switch to temporarily suspend auto-saving during boot/loading stabilization
    @State fileprivate var isCinemaRigExpanded = false
    @State fileprivate var isColorGradingExpanded = false
    @State fileprivate var batchApplyFeedback: String? = nil
    
    // Video Export States
    @StateObject fileprivate var videoExporter = VideoExporter()
    @State fileprivate var isShowingVideoExportSheet = false
    @State fileprivate var exportFrameSignal: Int = 0
    @State fileprivate var exportProgress = 0.0
    @State fileprivate var exportPreset: String = "bookmark" // Default to bookmark sequence
    @State fileprivate var exportFrameDrop: Int = 6 // Default to 6fps when enabled
    @State fileprivate var useFrameDrop: Bool = false
    @State fileprivate var isExportingVideo = false
    @State fileprivate var exportOrbitAngle: Double = 15.0
    @State fileprivate var exportOrbitDirection: Double = 1.0 // 1.0: CCW, -1.0: CW
    @State fileprivate var exportMoveAmount: Double = 0.75 // Added for intensity
    @State fileprivate var exportShakeAmount: Double = 0.30 // Added for handheld shake amount
    @State fileprivate var exportMoveAxis: String = "horizontal" // horizontal or vertical
    @State fileprivate var exportSwingPivot: Double = 0.0
    @State private var isPivotEyedropperActive: Bool = false
    @State fileprivate var exportRepeats: Int = 1 // Added for cycle count
    @State fileprivate var exportShakeSpeed: Int = 5
    @State fileprivate var exportUseShake: Bool = false
    @State fileprivate var exportPrepareSignal: Int = 0 // Added
    @State fileprivate var captureBookmarkSignal: Int = 0 // Added
    @State fileprivate var shouldBypassDebounce: Bool = false
    @State fileprivate var autofocusSignal: Int = 0 // Added
    @State fileprivate var autoDepthBudgetSignal: Int = 0 // 20:80 Golden Ratio Auto Depth Budget signal
    @State fileprivate var autoViewMatchSignal: Int = 0 // Auto View Match signal
    @State fileprivate var autoBercovitzSignal: Int = 0 // Bercovitz Cinema Rig Auto signal
    @State fileprivate var matchSubjectSignal: Int = 0 // Match Subject Distance signal
    @State fileprivate var isAutofocusActive = false
    @State fileprivate var isAutoDepthBudgetActive = false

    
    // Video Settings
    @State fileprivate var exportDuration: Double = 5.0
    
    // Undo helper states
    @State private var initialSliderValues: [String: Double] = [:]

    // Tutorial popover states
    @State private var isShowingStep1Tutorial = false
    @State private var isShowingStep2Tutorial = false
    @State private var isShowingStep3Tutorial = false
    @State private var isShowingStep4Tutorial = false
    @State private var isHoveringWelcomeIcon = false


    @State fileprivate var exportFPS: Int = 30
    @State fileprivate var exportResolution = "720p"
    @State fileprivate var customExportVideoLongSide: Double = 1920
    @State fileprivate var exportSpatialVideo = false
    @State fileprivate var exportSpatialPhoto = false
    @State fileprivate var exportPortraitPhoto = false
    @State fileprivate var exportRGBDPhoto = false
    @State fileprivate var exportDepthPhoto = false
    @State fileprivate var imageExportResolution = "2160p"
    @State fileprivate var customExportImageLongSide: Double = 3840
    @State fileprivate var isPreviewing = false
    @State fileprivate var isIndividualExportMode = false
    @State fileprivate var previewTimer: Timer? = nil

    // Bookmark States
    @State fileprivate var bookmarks: [Bookmark] = []
    @State fileprivate var isSmoothTransition = true
    @State fileprivate var isPlayContinuously = true
    @State fileprivate var isLoopSequence = true
    @State fileprivate var playbackSpeed: Double = 1.0
    @State fileprivate var draggedBookmark: Bookmark? = nil
    @State fileprivate var dragOffset: CGSize = .zero
    @State fileprivate var initialDraggingIndex: Int? = nil
    @State fileprivate var hoverIndex: Int? = nil
    @State fileprivate var bookmarksSnapshotBeforeDrag: [Bookmark]? = nil

    // Duration editing
    @State fileprivate var editingBookmarkId: IdentifiableUUID? = nil
    @State fileprivate var tempDuration: Double = 5.0
    @State fileprivate var tempDurationString: String = "5.0"
    @State fileprivate var tempWaitTime: Double = 0.0
    @State fileprivate var tempWaitTimeString: String = "0.0"
    @State fileprivate var copiedBookmarkTiming: (duration: Double, waitTime: Double)? = nil
    @State fileprivate var jumpToBookmark: Bookmark? = nil
    @State fileprivate var selectedBookmarkId: UUID? = nil
    @State fileprivate var selectedBookmarkIds: Set<UUID> = []
    @State fileprivate var previewPreselectedBookmarkId: UUID? = nil
    @State fileprivate var previewPreselectedBookmarkIds: Set<UUID> = []
    @State fileprivate var updatingBookmarkId: UUID? = nil
    @State fileprivate var lastJumpedBookmarkId: UUID? = nil // Added for safety check
    @State fileprivate var flashBookmarkId: UUID? = nil // Added for visual feedback
    @State fileprivate var isFullScreenPreview = false
    @State fileprivate var isHoveringRelinkLarge = false
    @State fileprivate var wasInspectorShowingBeforeFullScreen = true
    @State fileprivate var isShowingUnsavedChangesAlert = false
    @State fileprivate var isShowingNoKeyframesAlert = false
    @State fileprivate var hasAutoCapturedInitial = false
    @State fileprivate var isWaitingForInitialCapture = false
    @State fileprivate var hasInitializedOnLaunch = false
    @State fileprivate var pendingAction: PendingProjectAction? = nil
    
    enum PendingProjectAction {
        case new, load(URL), selectModel, selectProject, quit
    }
    
    fileprivate enum FileSelectMode {
        case model, project, all
    }

    // MARK: - Body
    var body: some View {
        let inspectorWidth: CGFloat = settings.useLargeTextMode ? 450 : 400

        HStack(spacing: 0) {
            detailView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .layoutPriority(1)

            if settings.isShowingInspector && !isFullScreenPreview {
                Divider()
                    .opacity(0.25)

                sidebarView(width: inspectorWidth)
                    .frame(width: inspectorWidth, alignment: .topLeading)
                    .layoutPriority(2)
                    .clipped()
                    .environment(\.dynamicTypeSize, settings.useLargeTextMode ? .accessibility3 : .medium)
                    .background(Color(nsColor: .windowBackgroundColor))
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
            .toolbar(isFullScreenPreview ? .hidden : .visible, for: .windowToolbar)
            .toolbarBackground(isFullScreenPreview ? .hidden : .visible, for: .windowToolbar)
        .navigationTitle(settings.currentProjectURL?.lastPathComponent ?? (outputPLYURL?.lastPathComponent ?? String(localized: "toolbar_new_project")))
        .applySheetModifiers(parent: self)
        .applyNotificationModifiers(parent: self)
        .background {
            // Hidden buttons for shortcuts that might be swallowed by the WebView
            Group {
                Button("") {
                    NotificationCenter.default.post(name: NSNotification.Name("ToggleFullScreen"), object: nil)
                }
                .keyboardShortcut("f", modifiers: [.command, .control])
                
                Button("") {
                    NotificationCenter.default.post(name: NSNotification.Name("ToggleFullScreen"), object: nil)
                }
                .keyboardShortcut("f", modifiers: [])
                
                Button("") {
                    self.previewSelectedKeyframe()
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])
                
                Button("") {
                    NotificationCenter.default.post(name: NSNotification.Name("TriggerPreview"), object: nil)
                }
                .keyboardShortcut(.space, modifiers: [])
                
                Button("") {
                    AppSettings.shared.isShowingTimeline.toggle()
                }
                .keyboardShortcut("t", modifiers: .command)
            }
            .opacity(0)
            .allowsHitTesting(false)
        }
        .applyProjectChangeModifiers(parent: self)
        .applyDirtyCheckModifiers(parent: self)
        .alert(
            String(localized: "no_keyframes_title"),
            isPresented: $isShowingNoKeyframesAlert
        ) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("no_keyframes_message")
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private func sidebarView(width: CGFloat) -> some View {
        let sidePadding: CGFloat = 12
        // コンテンツ幅を厳格に固定（左右均等 12pt パディングを除いた確定幅）
        let contentWidth = width - (sidePadding * 2)

        VStack(alignment: .leading, spacing: 0) {
            // 1. Stylish App Header (Fixed at top)
            sidebarBranding
                .padding(.top, 8)
                .padding(.horizontal, sidePadding)
                .padding(.bottom, 6)
                .frame(width: width, alignment: .leading)
            
            // 2. Segmented Tab Bar (Fixed at top)
            inspectorTabBar(width: contentWidth)
                .padding(.horizontal, sidePadding)
                .padding(.bottom, 10)

            Divider()
                .opacity(0.15)
            
            // 3. Tab Contents (Scrollable)
            ScrollView([.vertical], showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    // Status Guidance
                    if settings.isModelLoading || (outputPLYURL != nil && !isShowingPLYPreview) || (isShowingPLYPreview && bookmarks.isEmpty) {
                        HStack(spacing: 8) {
                            if settings.isModelLoading || (outputPLYURL != nil && !isShowingPLYPreview) {
                                ProgressView().controlSize(.small)
                                Text("status_loading_model")
                            } else if isShowingPLYPreview && bookmarks.isEmpty {
                                ProgressView().controlSize(.small)
                                Text("status_preparing_keyframes")
                            }
                        }
                        .appSemanticFont(.body, weight: .bold)
                        .foregroundColor(.orange)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    switch selectedInspectorTab {
                    case 0:
                        tabGeneralView
                    case 1:
                        tabFramingView
                    case 2:
                        tabMotionView
                    case 3:
                        tabExportView
                    default:
                        tabGeneralView
                    }
                    
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, sidePadding)
                .padding(.top, 10)
                .padding(.bottom, 14)
                .frame(width: width, alignment: .topLeading)
                .disabled(!isShowingPLYPreview || bookmarks.isEmpty || settings.isModelFileMissing)
                .opacity((isShowingPLYPreview && !bookmarks.isEmpty && !settings.isModelFileMissing) ? 1.0 : 0.5)
                .animation(.easeInOut, value: isShowingPLYPreview && !bookmarks.isEmpty)
                .onChange(of: bookmarks) { _, newValue in
                    let has = !newValue.isEmpty
                    if settings.hasBookmarks != has {
                        settings.hasBookmarks = has
                    }
                    if newValue.isEmpty && settings.isModelLoaded && !settings.isModelLoading && isShowingPLYPreview {
                        print("[Swift] WARNING: Bookmarks became empty while model is loaded. Auto-recovering initial keyframe...")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            if self.bookmarks.isEmpty && self.settings.isModelLoaded && !self.settings.isModelLoading {
                                self.isAutoCapturingInitialKeyframe = true
                                self.captureBookmarkSignal += 1
                            }
                        }
                    }
                }
                .background(ScrollViewAntiJitterConfigurator())
            }
            .scrollIndicators(.never)
            .frame(width: width, alignment: .topLeading)
            .clipped()
        }
        .frame(width: width, alignment: .topLeading)
        .clipped()
    }

    // MARK: - Inspector Segmented Tab Bar
    private func inspectorTabBar(width: CGFloat) -> some View {
        let tabs: [(index: Int, titleKey: String, icon: String, darkColor: Color, brightColor: Color, shortcut: String)] = [
            (0, "inspector_tab_general_short", "slider.horizontal.3", Color.darkPurple, Color.brightPurple, "⌘1"),
            (1, "inspector_tab_framing_short", "camera.viewfinder", Color.darkBlue, Color.brightBlue, "⌘2"),
            (2, "inspector_tab_motion_short", "sparkles", Color.motionPink, Color.brightPink, "⌘3"),
            (3, "inspector_tab_export_short", "square.and.arrow.up.fill", Color.videoTeal, Color.brightTeal, "⌘4")
        ]
        
        return HStack(spacing: 6) {
            ForEach(tabs, id: \.index) { tab in
                InspectorTabButton(
                    titleKey: tab.titleKey,
                    icon: tab.icon,
                    darkColor: tab.darkColor,
                    brightColor: tab.brightColor,
                    shortcut: tab.shortcut,
                    isSelected: selectedInspectorTab == tab.index
                ) {
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                        selectedInspectorTab = tab.index
                    }
                }
            }
        }
        .frame(width: width)
    }

    // MARK: - Scope Badges, Keyframe Batch Apply & Shared Look Sections
    private var isSelectedKeyframeLocked: Bool {
        guard let selId = selectedBookmarkId,
              let bm = bookmarks.first(where: { $0.id == selId }) else { return false }
        return bm.isLocked
    }

    private var selectedKeyframeBannerInfo: (title: String, thumbnail: Data?, isLocked: Bool) {
        if selectedBookmarkIds.count > 1 {
            return (
                String(format: NSLocalizedString("scope_keyframe_multi_fmt %lld", comment: ""), selectedBookmarkIds.count),
                nil,
                false
            )
        }
        if let selId = selectedBookmarkId,
           let idx = bookmarks.firstIndex(where: { $0.id == selId }) {
            let bm = bookmarks[idx]
            return (
                String(format: NSLocalizedString("scope_keyframe_editing_fmt %lld %lld", comment: ""), idx + 1, bookmarks.count),
                bm.thumbnail,
                bm.isLocked
            )
        }
        return (String(localized: "scope_keyframe_badge"), nil, false)
    }

    private func globalScopeBanner(accentColor: Color, subtitleKey: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(accentColor)
                Text("scope_global_badge")
                    .appSemanticFont(.caption, weight: .bold)
                    .foregroundColor(accentColor)
                Spacer()
            }
            Text(LocalizedStringKey(subtitleKey))
                .appSemanticFont(.caption2)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(accentColor.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(accentColor.opacity(0.28), lineWidth: 1)
                )
        )
    }

    private func keyframeScopeBanner(accentColor: Color, subtitleKey: String) -> some View {
        let info = selectedKeyframeBannerInfo
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 6) {
                if let thumbData = info.thumbnail, let thumbImage = NSImage(data: thumbData) {
                    Image(nsImage: thumbImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 28, height: 20)
                        .clipped()
                        .cornerRadius(4)
                } else {
                    Image(systemName: "diamond.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(selectedBookmarkIds.count > 1 ? .orange : accentColor)
                }
                Text(info.title)
                    .appSemanticFont(.caption, weight: .bold)
                    .foregroundColor(selectedBookmarkIds.count > 1 ? .orange : .primary)
                    .lineLimit(1)
                Spacer()
                if info.isLocked {
                    HStack(spacing: 3) {
                        Image(systemName: "lock.fill")
                        Text("scope_keyframe_locked_badge")
                    }
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.orange)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.orange.opacity(0.16))
                    .cornerRadius(4)
                } else {
                    Text("scope_keyframe_badge")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(accentColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(accentColor.opacity(0.14))
                        .cornerRadius(4)
                }
            }
            Text(LocalizedStringKey(subtitleKey))
                .appSemanticFont(.caption2)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if let feedback = batchApplyFeedback {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                    Text(feedback)
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.green)
                .padding(.top, 1)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(accentColor.opacity(0.09))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke((selectedBookmarkIds.count > 1 ? Color.orange : accentColor).opacity(0.32), lineWidth: 1)
                )
        )
    }

    private func keyframeSectionHeader(
        titleKey: String,
        accentColor: Color,
        applyAllHelpKey: String,
        isActionDisabled: Bool = false,
        onApplyAll: @escaping () -> Void
    ) -> some View {
        keyframeSectionHeader(
            titleKey: titleKey,
            accentColor: accentColor,
            applyAllHelpKey: applyAllHelpKey,
            isActionDisabled: isActionDisabled,
            onApplyAll: onApplyAll
        ) {
            EmptyView()
        }
    }

    private func keyframeSectionHeader<ExtraContent: View>(
        titleKey: String,
        accentColor: Color,
        applyAllHelpKey: String,
        isActionDisabled: Bool = false,
        onApplyAll: @escaping () -> Void,
        @ViewBuilder extraActions: () -> ExtraContent
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(LocalizedStringKey(titleKey))
                    .appSemanticFont(.headline, weight: .bold)
                    .foregroundColor(.primary)
                Spacer()
                extraActions()
                Button(action: onApplyAll) {
                    HStack(spacing: 3) {
                        Image(systemName: "square.stack.3d.down.right")
                        Text("btn_apply_all_keyframes")
                    }
                    .font(.system(size: 10, weight: .bold))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(accentColor.opacity(0.16))
                .foregroundColor(accentColor)
                .cornerRadius(5)
                .disabled(isActionDisabled || bookmarks.isEmpty || isPreviewing || selectedBookmarkIds.count > 1)
                .opacity((isActionDisabled || bookmarks.isEmpty || isPreviewing || selectedBookmarkIds.count > 1) ? 0.45 : 1.0)
                .help(NSLocalizedString(applyAllHelpKey, comment: ""))
            }
            HStack(spacing: 4) {
                Image(systemName: "diamond.fill")
                    .font(.system(size: 7))
                Text("scope_keyframe_badge")
                    .font(.system(size: 9, weight: .semibold))
            }
            .foregroundColor(accentColor.opacity(0.9))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(accentColor.opacity(0.10))
            .cornerRadius(4)
        }
    }

    fileprivate func applyToAllKeyframes(_ transform: (inout Bookmark) -> Void) {
        guard !bookmarks.isEmpty else { return }
        var updated = bookmarks
        var updatedIds: [UUID] = []
        for i in updated.indices {
            if updated[i].isLocked { continue }
            transform(&updated[i])
            updatedIds.append(updated[i].id)
        }
        guard !updatedIds.isEmpty else { return }
        applyBookmarkChange(updated, registerUndo: true)
        for id in updatedIds {
            triggerKeyframeFlash(id: id)
        }
        let message = String(format: NSLocalizedString("toast_applied_all_keyframes %lld", comment: ""), updatedIds.count)
        withAnimation(.easeInOut(duration: 0.2)) {
            batchApplyFeedback = message
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            if self.batchApplyFeedback == message {
                withAnimation(.easeOut(duration: 0.3)) {
                    self.batchApplyFeedback = nil
                }
            }
        }
    }

    private func colorGradingSliderRow(
        titleKey: String,
        undoKey: String,
        keyPath: ReferenceWritableKeyPath<AppSettings, Double>
    ) -> some View {
        let currentVal = settings[keyPath: keyPath]
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(LocalizedStringKey(titleKey))
                    .appSemanticFont(.subheadline, weight: .bold)
                    .foregroundColor(.primary)
                Spacer()
                ResetButton(isModified: abs(currentVal) > 0.005) {
                    settings[keyPath: keyPath] = 0.0
                    settings.isDirty = true
                    syncSelectedKeyframeFromGlobalSettings()
                }
                NumericInput(
                    value: Binding(
                        get: { settings[keyPath: keyPath] },
                        set: { settings[keyPath: keyPath] = $0 }
                    ),
                    range: -0.50...0.50,
                    format: "%.2f"
                ) {
                    settings.isDirty = true
                    syncSelectedKeyframeFromGlobalSettings()
                }
            }
            Slider(
                value: Binding(
                    get: { settings[keyPath: keyPath] },
                    set: { settings[keyPath: keyPath] = $0 }
                ),
                in: -0.50...0.50,
                step: 0.01,
                onEditingChanged: { editing in
                    if editing {
                        startSliderUndo(for: undoKey, value: settings[keyPath: keyPath])
                    } else {
                        endSliderUndo(for: undoKey, property: keyPath)
                        settings.isDirty = true
                        syncSelectedKeyframeFromGlobalSettings()
                    }
                }
            )
            .tint(.brightBlue)
        }
    }

    private func stereoLookSectionView(isEditingDisabled: Bool) -> some View {
        let is2DOrDepth = (settings.stereoMode == 6 || settings.stereoMode == 7)
        return VStack(alignment: .leading, spacing: 10) {
            keyframeSectionHeader(
                titleKey: "section_stereo_framing",
                accentColor: .brightBlue,
                applyAllHelpKey: "help_apply_all_stereo",
                isActionDisabled: is2DOrDepth || isEditingDisabled,
                onApplyAll: {
                    applyToAllKeyframes { bm in
                        var vp = bm.viewParams
                        vp.focus = settings.focus
                        vp.depth = settings.depth
                        vp.rigInteraxial = StereoErgonomics.interaxialMmFromDepth(settings.depth)
                        bm.viewParams = vp
                    }
                }
            )

            if is2DOrDepth {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                    Text("stereo_disabled_2d_hint")
                        .appSemanticFont(.caption2)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.08))
                .cornerRadius(6)
            }

            VStack(alignment: .leading, spacing: 10) {
                // ステレオウィンドウ (Focus)
                VStack(alignment: .leading, spacing: 4) {
                    let defaultFocus = 0.0
                    HStack {
                        Text("viewer_focus")
                            .appSemanticFont(.subheadline, weight: .bold)
                            .foregroundColor(.primary)
                            .help(String(localized: "viewer_focus") + " (⌘[ / ⌘])")
                        Spacer()
                        ResetButton(isModified: abs(settings.focus - defaultFocus) > 0.5) {
                            settings.focus = defaultFocus
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                        NumericInput(value: $settings.focus, range: -60...180, format: "%.0f") {
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                    }
                    Slider(value: $settings.focus, in: -60...180, step: 1, onEditingChanged: { editing in
                        if editing { startSliderUndo(for: "focus", value: settings.focus) }
                        else {
                            endSliderUndo(for: "focus", property: \.focus)
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                    })
                    .tint(.brightBlue)

                    Button(action: {
                        isAutofocusActive = true
                        autofocusSignal += 1
                        let currentSignal = autofocusSignal
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            if isAutofocusActive && autofocusSignal == currentSignal {
                                isAutofocusActive = false
                            }
                        }
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "scope")
                                .font(.system(size: 11, weight: .bold))
                            Text("auto_stereo_window_adjustment")
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundColor(.brightBlue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.brightBlue.opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6)
                                        .stroke(Color.brightBlue.opacity(0.4), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .help(String(localized: "auto_stereo_window_adjustment_help"))
                }

                // 視差強度 (Depth)
                VStack(alignment: .leading, spacing: 4) {
                    let maxDepthRange: Double = settings.stereoSafetyLimitEnabled ? StereoErgonomics.safetyLimitMaxDepth : StereoErgonomics.maxAllowedDepth
                    HStack {
                        Text("viewer_depth")
                            .appSemanticFont(.subheadline, weight: .bold)
                            .foregroundColor(.primary)
                            .help(String(localized: "viewer_depth") + " (⌥⌘[ / ⌥⌘])")
                        Spacer()
                        ResetButton(isModified: settings.depth != 20.0) {
                            settings.depth = 20.0
                            settings.rigInteraxial = StereoErgonomics.interaxialMmFromDepth(20.0)
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                        NumericInput(
                            value: Binding(
                                get: { settings.depth },
                                set: { newVal in
                                    settings.depth = newVal
                                    settings.rigInteraxial = StereoErgonomics.interaxialMmFromDepth(newVal)
                                }
                            ),
                            range: 0...maxDepthRange,
                            format: "%.0f"
                        ) {
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                    }
                    Slider(
                        value: Binding(
                            get: { min(maxDepthRange, settings.depth) },
                            set: { newVal in
                                settings.depth = newVal
                                settings.rigInteraxial = StereoErgonomics.interaxialMmFromDepth(newVal)
                            }
                        ),
                        in: 0...maxDepthRange,
                        step: 1,
                        onEditingChanged: { editing in
                            if editing { startSliderUndo(for: "depth", value: settings.depth) }
                            else {
                                endSliderUndo(for: "depth", property: \.depth)
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                    )
                    .tint(.brightBlue)

                    StereoSafetyIndicatorView(settings: settings, onSettingsChanged: {
                        syncSelectedKeyframeFromGlobalSettings()
                    })
                    .padding(.top, 2)
                }
            }
            .disabled(is2DOrDepth || isEditingDisabled)
            .opacity((is2DOrDepth || isEditingDisabled) ? 0.5 : 1.0)
        }
    }

    private func colorLookSectionView(isEditingDisabled: Bool) -> some View {
        let isAnyModified = abs(settings.brightness) > 0.005 ||
                            abs(settings.contrast) > 0.005 ||
                            abs(settings.restoreBlackPoint) > 0.005
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isColorGradingExpanded.toggle()
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: isColorGradingExpanded ? "chevron.down" : "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.brightBlue)
                            .frame(width: 12)
                        Label("section_color_look", systemImage: "sun.max.fill")
                            .appSemanticFont(.headline, weight: .bold)
                            .foregroundColor(.primary)
                        if !isColorGradingExpanded && isAnyModified {
                            Circle()
                                .fill(Color.brightBlue)
                                .frame(width: 6, height: 6)
                        }
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Button(action: {
                    applyToAllKeyframes { bm in
                        var vp = bm.viewParams
                        vp.brightness = settings.brightness
                        vp.contrast = settings.contrast
                        vp.restoreBlackPoint = settings.restoreBlackPoint
                        bm.viewParams = vp
                    }
                }) {
                    HStack(spacing: 3) {
                        Image(systemName: "square.stack.3d.down.right")
                        Text("btn_apply_all_keyframes")
                    }
                    .font(.system(size: 10, weight: .bold))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(Color.brightBlue.opacity(0.16))
                .foregroundColor(.brightBlue)
                .cornerRadius(5)
                .disabled(isEditingDisabled || bookmarks.isEmpty || isPreviewing || selectedBookmarkIds.count > 1)
                .opacity((isEditingDisabled || bookmarks.isEmpty || isPreviewing || selectedBookmarkIds.count > 1) ? 0.45 : 1.0)
                .help(String(localized: "help_apply_all_color"))
            }

            HStack(spacing: 4) {
                Image(systemName: "diamond.fill")
                    .font(.system(size: 7))
                Text("scope_keyframe_badge")
                    .font(.system(size: 9, weight: .semibold))
            }
            .foregroundColor(Color.brightBlue.opacity(0.9))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.brightBlue.opacity(0.10))
            .cornerRadius(4)

            if isColorGradingExpanded {
                VStack(alignment: .leading, spacing: 10) {
                    colorGradingSliderRow(titleKey: "brightness_label", undoKey: "brightness", keyPath: \.brightness)
                    colorGradingSliderRow(titleKey: "contrast_label", undoKey: "contrast", keyPath: \.contrast)
                    colorGradingSliderRow(titleKey: "restore_black_point_label", undoKey: "restoreBlackPoint", keyPath: \.restoreBlackPoint)
                }
                .disabled(isEditingDisabled)
                .opacity(isEditingDisabled ? 0.5 : 1.0)
                .padding(.top, 2)
                .transition(.opacity)
            }
        }
    }

    // MARK: - Tab 0: 基本設定 (Global General Settings)
    private var tabGeneralView: some View {
        VStack(alignment: .leading, spacing: 14) {
            globalScopeBanner(accentColor: .brightPurple, subtitleKey: "scope_global_general_desc")

            // 投影スタイル
            VStack(alignment: .leading, spacing: 6) {
                Text("360° 全天球パノラマ")
                    .appSemanticFont(.headline, weight: .bold)
                    .foregroundColor(.primary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    InspectorGridButton(
                        titleKey: "360° 全天球",
                        iconName: "globe.asia.australia.fill",
                        ratio: nil,
                        isSelected: (settings.panoramaViewMode == 1 || settings.panoramaViewMode == 0) && settings.panoramaDistance <= 0.05,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        settings.panoramaViewMode = 1
                        settings.panoramaDistance = 0.0
                        syncSelectedKeyframeFromGlobalSettings()
                    }
                    InspectorGridButton(
                        titleKey: "トンネル",
                        iconName: "circle.circle.fill",
                        ratio: nil,
                        isSelected: settings.panoramaViewMode == 1 && settings.panoramaProjection == 0 && settings.panoramaDistance > 0.05,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        settings.panoramaViewMode = 1
                        updateSettingsWithUndo(\.panoramaProjection, to: 0)
                        if settings.panoramaDistance <= 0.05 { settings.panoramaDistance = 0.5 }
                        syncSelectedKeyframeFromGlobalSettings()
                    }
                    InspectorGridButton(
                        titleKey: "3D惑星",
                        iconName: "globe.americas.fill",
                        ratio: nil,
                        isSelected: settings.panoramaViewMode == 1 && settings.panoramaProjection == 1,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        settings.panoramaViewMode = 1
                        updateSettingsWithUndo(\.panoramaProjection, to: 1)
                        if settings.panoramaDistance <= 0.05 { settings.panoramaDistance = 1.0 }
                        syncSelectedKeyframeFromGlobalSettings()
                    }
                    InspectorGridButton(
                        titleKey: "平射プラネット",
                        iconName: "circle.dashed.inset.filled",
                        ratio: nil,
                        isSelected: settings.panoramaViewMode == 1 && settings.panoramaProjection == 2,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        settings.panoramaViewMode = 1
                        updateSettingsWithUndo(\.panoramaProjection, to: 2)
                        if settings.panoramaDistance <= 0.05 { settings.panoramaDistance = 1.2 }
                        syncSelectedKeyframeFromGlobalSettings()
                    }
                    InspectorGridButton(
                        titleKey: "平面展開図",
                        iconName: "map.fill",
                        ratio: nil,
                        isSelected: settings.panoramaViewMode == 2,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        updateSettingsWithUndo(\.panoramaViewMode, to: 2)
                    }
                    InspectorGridButton(
                        titleKey: "自動判定",
                        iconName: "sparkles",
                        ratio: nil,
                        isSelected: settings.panoramaViewMode == 0,
                        colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        shadowColor: Color.brightPurple,
                        strokeColor: Color.brightPurple
                    ) {
                        updateSettingsWithUndo(\.panoramaViewMode, to: 0)
                    }
                }

                Text("panorama_distance_sync_hint")
                    .font(.system(size: 9))
                    .foregroundColor(.secondary)
                    .padding(.top, 1)
            }

            Divider().opacity(0.15)

            // アスペクト比ガイド
            VStack(alignment: .leading, spacing: 6) {
                Text("aspect_ratio")
                    .appSemanticFont(.headline, weight: .bold)
                    .foregroundColor(.primary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    InspectorGridButton(titleKey: "aspect_16_9", iconName: nil, ratio: 16.0/9.0, isSelected: settings.displayMode == 1, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 1)
                    }
                    InspectorGridButton(titleKey: "aspect_9_16", iconName: nil, ratio: 9.0/16.0, isSelected: settings.displayMode == 6, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 6)
                    }
                    InspectorGridButton(titleKey: "aspect_1_1", iconName: nil, ratio: 1.0, isSelected: settings.displayMode == 3, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 3)
                    }
                    InspectorGridButton(titleKey: "aspect_4_3", iconName: nil, ratio: 4.0/3.0, isSelected: settings.displayMode == 2, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 2)
                    }
                    InspectorGridButton(titleKey: "aspect_native", iconName: nil, ratio: 0, isSelected: settings.displayMode == 0, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 0)
                    }
                    InspectorGridButton(titleKey: "aspect_custom", iconName: nil, ratio: -1, isSelected: settings.displayMode == 5, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.displayMode, to: 5)
                    }
                }

                Picker("aspect_fill_mode", selection: Binding(
                    get: { settings.aspectFillMode },
                    set: { updateSettingsWithUndo(\.aspectFillMode, to: $0) }
                )) {
                    Text("aspect_mode_fit").tag(0)
                    Text("aspect_mode_fill").tag(1)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .padding(.top, 2)

                if settings.displayMode == 5 {
                    HStack(spacing: 8) {
                        Text("W:")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                        TextField("", value: Binding(
                            get: { settings.customAspectWidth },
                            set: { settings.customAspectWidth = $0; settings.isDirty = true }
                        ), format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 50)
                            .font(.system(size: 11))
                            .onSubmit {
                                DispatchQueue.main.async { NSApp.keyWindow?.makeFirstResponder(nil) }
                            }

                        Text("H:")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.secondary)
                        TextField("", value: Binding(
                            get: { settings.customAspectHeight },
                            set: { settings.customAspectHeight = $0; settings.isDirty = true }
                        ), format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 50)
                            .font(.system(size: 11))
                            .onSubmit {
                                DispatchQueue.main.async { NSApp.keyWindow?.makeFirstResponder(nil) }
                            }

                        Spacer()
                    }
                    .padding(.top, 2)
                    .transition(.opacity)
                }
            }

            Divider().opacity(0.15)

            // 立体視方式
            VStack(alignment: .leading, spacing: 6) {
                Text("stereo_mode")
                    .appSemanticFont(.headline, weight: .bold)
                    .foregroundColor(.primary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                    InspectorGridButton(titleKey: "stereo_2d", iconName: "square", ratio: nil, isSelected: settings.stereoMode == 6, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 6)
                    }
                    InspectorGridButton(titleKey: "stereo_sbs", iconName: "rectangle.split.2x1", ratio: nil, isSelected: settings.stereoMode == 0, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 0)
                    }
                    InspectorGridButton(titleKey: "stereo_lrrl", iconName: "square.grid.2x2", ratio: nil, isSelected: settings.stereoMode == 1, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 1)
                    }
                    InspectorGridButton(titleKey: "stereo_dubois", iconName: "eyeglasses", ratio: nil, isSelected: settings.stereoMode == 2, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 2)
                    }
                    InspectorGridButton(titleKey: "stereo_color_anaglyph", iconName: "eyeglasses", ratio: nil, isSelected: settings.stereoMode == 3, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 3)
                    }
                    InspectorGridButton(titleKey: "stereo_gray_anaglyph", iconName: "eyeglasses", ratio: nil, isSelected: settings.stereoMode == 4, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 4)
                    }
                    InspectorGridButton(titleKey: "stereo_interlaced", iconName: "polarized.glasses", ratio: nil, isSelected: settings.stereoMode == 5, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 5)
                    }
                    InspectorGridButton(titleKey: "stereo_depth", iconName: "square.stack.3d.up.fill", ratio: nil, isSelected: settings.stereoMode == 7, colorTheme: LinearGradient(colors: [Color.darkPurple, Color.brightPurple], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPurple, strokeColor: Color.brightPurple) {
                        updateSettingsWithUndo(\.stereoMode, to: 7)
                    }
                }
            }

            // 左右眼スワップ
            Toggle(isOn: Binding(
                get: { settings.isSwapped },
                set: { updateSettingsWithUndo(\.isSwapped, to: $0) }
            )) {
                Label("swap_lr", systemImage: "arrow.left.and.right.square")
                    .appSemanticFont(.subheadline, weight: .bold)
            }
            .toggleStyle(.switch)
            .tint(.brightPurple)
            .disabled(settings.stereoMode == 6 || settings.stereoMode == 7)
            .opacity(settings.stereoMode == 6 || settings.stereoMode == 7 ? 0.5 : 1.0)
            .help(String(localized: "swap_lr") + " (X)")

            if settings.stereoMode == 1 {
                VStack(alignment: .leading, spacing: 8) {
                    Text("stereo_border_settings")
                        .appSemanticFont(.headline, weight: .bold)
                        .foregroundColor(.primary)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("stereo_border_size")
                                .appSemanticFont(.headline, weight: .bold)
                                .foregroundColor(.primary)
                            Spacer()
                            ResetButton(isModified: settings.stereoBorderSize != 5.0) {
                                settings.stereoBorderSize = 5.0
                            }
                            NumericInput(value: $settings.stereoBorderSize, range: 0...10, format: "%.1f")
                        }
                        Slider(value: $settings.stereoBorderSize, in: 0...10, step: 0.5, onEditingChanged: { editing in
                            if editing { startSliderUndo(for: "border_size", value: settings.stereoBorderSize) }
                            else { endSliderUndo(for: "border_size", property: \.stereoBorderSize) }
                        })
                        .tint(.brightPurple)
                    }

                    HStack {
                        Text("stereo_border_color")
                            .appSemanticFont(.callout)
                        Spacer()
                        ColorPicker("", selection: Binding(
                            get: { Color(hex: settings.stereoBorderColor) ?? .black },
                            set: { updateSettingsWithUndo(\.stereoBorderColor, to: $0.toHex() ?? "#000000FF") }
                        ), supportsOpacity: true)
                        .labelsHidden()
                    }
                }
                .padding(.top, 4)
                .transition(.opacity)
            }

            // デプス・トーンカーブ & 輪郭保護（デフォルト折り畳み）
            DepthToneCurveSectionView()

            Divider().opacity(0.15)

            // 深度モデル可視化 & エンジン管理
            DepthVisualizationSectionView(
                currentModelURL: outputPLYURL,
                onReloadDepthRequested: {
                    if let currentURL = outputPLYURL {
                        DepthAnythingRunner.shared.clearRestoredProjectDepth()
                        settings.isDirty = true
                        outputPLYURL = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            self.processDroppedURL(currentURL, shouldReset: false)
                        }
                    }
                }
            )
        }
    }

    // MARK: - Tab 1: 構図 (Keyframe Framing, Stereo & Look)
    private var tabFramingView: some View {
        let isEditingDisabled = isPreviewing || selectedBookmarkIds.count > 1 || isSelectedKeyframeLocked
        return VStack(alignment: .leading, spacing: 14) {
            keyframeScopeBanner(accentColor: .brightBlue, subtitleKey: "scope_keyframe_framing_desc")

            // 1. カメラ構図5軸 (見回し・チルト・ロール・視野角・引き距離)
            VStack(alignment: .leading, spacing: 10) {
                keyframeSectionHeader(
                    titleKey: "camera_framing_section",
                    accentColor: .brightBlue,
                    applyAllHelpKey: "help_apply_all_framing",
                    isActionDisabled: isEditingDisabled,
                    onApplyAll: {
                        applyToAllKeyframes { bm in
                            var vp = bm.viewParams
                            vp.roll = settings.roll
                            vp.fov = settings.panoramaFov
                            vp.rigFocalLength = StereoErgonomics.focalLengthMmFromFovDegrees(settings.panoramaFov)
                            vp.panoramaDistance = settings.panoramaDistance
                            bm.viewParams = vp
                            let rad = settings.roll * .pi / 180.0
                            bm.up = [Double(sin(rad)), Double(-cos(rad)), 0.0]
                        }
                    }
                ) {
                    Button(action: {
                        resetPanoramaFraming()
                    }) {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("btn_reset_front_horizon_short")
                        }
                        .font(.system(size: 10, weight: .bold))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Color.brightBlue.opacity(0.16))
                    .foregroundColor(.brightBlue)
                    .cornerRadius(5)
                    .disabled(isEditingDisabled)
                    .opacity(isEditingDisabled ? 0.45 : 1.0)
                    .help(String(localized: "btn_reset_front_horizon_help"))
                }

                VStack(alignment: .leading, spacing: 10) {
                    // 1. 水平見回し (Yaw) 0°〜360° (リセット: 180°)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("camera_yaw")
                                .appSemanticFont(.subheadline, weight: .semibold)
                                .foregroundColor(.secondary)
                            Spacer()
                            ResetButton(isModified: abs(cameraTheta - 180.0) > 0.1) {
                                cameraTheta = 180.0
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                            NumericInput(value: $cameraTheta, range: 0...360, format: "%.1f°") {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                        Slider(value: $cameraTheta, in: 0...360, step: 0.5, onEditingChanged: { editing in
                            if !editing {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        })
                        .tint(.brightBlue)
                    }

                    // 2. 仰角チルト (Pitch) -90°〜+90° (リセット: 0°)
                    let pitchBinding = Binding<Double>(
                        get: { 90.0 - cameraPhi },
                        set: {
                            cameraPhi = 90.0 - $0
                            syncSelectedKeyframeFromGlobalSettings()
                        }
                    )
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("camera_pitch")
                                .appSemanticFont(.subheadline, weight: .semibold)
                                .foregroundColor(.secondary)
                            Spacer()
                            ResetButton(isModified: abs(pitchBinding.wrappedValue) > 0.1) {
                                cameraPhi = 90.0
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                            NumericInput(value: pitchBinding, range: -90...90, format: "%.1f°") {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                        Slider(value: pitchBinding, in: -90...90, step: 0.5, onEditingChanged: { editing in
                            if !editing {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        })
                        .tint(.brightBlue)
                    }

                    // 3. 視軸傾き (Roll) -180°〜+180° (リセット: 0°)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("camera_roll_full")
                                .appSemanticFont(.subheadline, weight: .semibold)
                                .foregroundColor(.secondary)
                            Spacer()
                            ResetButton(isModified: abs(settings.roll) > 0.1) {
                                settings.roll = 0.0
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                            NumericInput(value: $settings.roll, range: -180...180, format: "%.1f°") {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                        Slider(value: $settings.roll, in: -180...180, step: 0.5, onEditingChanged: { editing in
                            if !editing {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        })
                        .tint(.brightBlue)
                    }

                    // 4. 視野角 (FOV) 1°〜175° (リセット: 75°)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("camera_fov_full")
                                .appSemanticFont(.subheadline, weight: .semibold)
                                .foregroundColor(.secondary)
                            Spacer()
                            ResetButton(isModified: abs(settings.panoramaFov - 75.0) > 0.5) {
                                settings.panoramaFov = 75.0
                                settings.fov = 75.0
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                            NumericInput(value: Binding(
                                get: { settings.panoramaFov },
                                set: {
                                    settings.panoramaFov = $0
                                    settings.fov = $0
                                    syncSelectedKeyframeFromGlobalSettings()
                                }
                            ), range: 1...175, format: "%.0f°") {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                        Slider(value: Binding(
                            get: { settings.panoramaFov },
                            set: {
                                settings.panoramaFov = $0
                                settings.fov = $0
                            }
                        ), in: 1...175, step: 1.0, onEditingChanged: { editing in
                            if !editing {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        })
                        .tint(.brightBlue)
                    }

                    // 5. カメラ引き距離 (Distance) 0.00〜2.50 (リセット: 0.00)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text("camera_distance_full")
                                .appSemanticFont(.subheadline, weight: .semibold)
                                .foregroundColor(.secondary)
                            Spacer()
                            ResetButton(isModified: settings.panoramaDistance > 0.005) {
                                settings.panoramaDistance = 0.0
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                            NumericInput(value: $settings.panoramaDistance, range: 0.0...2.5, format: "%.2f") {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        }
                        Slider(value: $settings.panoramaDistance, in: 0.0...2.5, step: 0.01, onEditingChanged: { editing in
                            if !editing {
                                syncSelectedKeyframeFromGlobalSettings()
                            }
                        })
                        .tint(.brightBlue)

                        Text("camera_distance_hint")
                            .font(.system(size: 9))
                            .foregroundColor(.secondary)
                            .padding(.top, 1)
                    }
                }
                .disabled(isEditingDisabled)
                .opacity(isEditingDisabled ? 0.5 : 1.0)
            }

            // アクションボタン（キーフレーム追加 / 更新）
            VStack(spacing: 8) {
                Button(action: {
                    exportPrepareSignal += 1
                    captureBookmarkSignal += 1
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text("btn_add_keyframe_from_framing")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.brightBlue)
                    .cornerRadius(7)
                }
                .buttonStyle(.plain)
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.5 : 1.0)
                .help(String(localized: "btn_add_keyframe_from_framing") + " (⌘K)")

                if let selectedId = selectedBookmarkId {
                    Button(action: {
                        updatingBookmarkId = selectedId
                        exportPrepareSignal += 1
                        captureBookmarkSignal += 1
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                            Text("選択キーフレームの構図を更新 (⌘U)")
                        }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.brightBlue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(Color.brightBlue.opacity(0.12))
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                    .disabled(isEditingDisabled)
                    .opacity(isEditingDisabled ? 0.45 : 1.0)
                }
            }

            Divider().opacity(0.15)

            // 2. 立体演出 (Focus & Depth) - キーフレーム対象
            stereoLookSectionView(isEditingDisabled: isEditingDisabled)

            Divider().opacity(0.15)

            // 3. ルック・色調演出 (Brightness / Contrast / RestoreBlackPoint) - デフォルト折り畳み・キーフレーム対象
            colorLookSectionView(isEditingDisabled: isEditingDisabled)
        }
    }

    private func resetPanoramaFraming() {
        guard !isSelectedKeyframeLocked, selectedBookmarkIds.count <= 1 else { return }
        cameraTheta = 180.0
        cameraPhi = 90.0
        settings.roll = 0.0
        settings.panoramaFov = 75.0
        settings.fov = 75.0
        settings.panoramaDistance = 0.0
        syncSelectedKeyframeFromGlobalSettings()
        if let id = selectedBookmarkId {
            updatingBookmarkId = id
            exportPrepareSignal += 1
            captureBookmarkSignal += 1
        }
    }

    // MARK: - Tab 2: 動画演出 (Keyframe Motion)
    private var tabMotionView: some View {
        VStack(alignment: .leading, spacing: 14) {
            keyframeScopeBanner(accentColor: .brightPink, subtitleKey: "scope_keyframe_motion_desc")

            // タイムライン表示トグル & プレビュー再生
            HStack(spacing: 8) {
                Toggle(isOn: $settings.isShowingTimeline) {
                    Label("show_timeline", systemImage: "timeline.selection")
                        .appSemanticFont(.subheadline, weight: .bold)
                }
                .toggleStyle(.button)
                .tint(.motionPink)
                .help(String(localized: "show_timeline") + " (⌘T)")
                
                Spacer()
                
                Button(action: {
                    NotificationCenter.default.post(name: NSNotification.Name("TriggerPreview"), object: nil)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: isPreviewing ? "stop.fill" : "play.fill")
                        Text(isPreviewing ? "停止 (Space)" : "再生 (Space)")
                    }
                    .font(.system(size: 11, weight: .bold))
                }
                .buttonStyle(.borderedProminent)
                .tint(isPreviewing ? .red : .motionPink)
            }
            .padding(.bottom, 2)

            Divider().opacity(0.15)

            // キーフレーム演出設定
            bookmarkMotionInspectorView
                .disabled(isPreviewing || selectedBookmarkIds.count > 1)
                .opacity((isPreviewing || selectedBookmarkIds.count > 1) ? 0.6 : 1.0)
        }
    }

    // MARK: - Tab 3: 書き出し (Export)
    private var tabExportView: some View {
        VStack(alignment: .leading, spacing: 16) {
            globalScopeBanner(accentColor: .brightTeal, subtitleKey: "scope_global_export_desc")

            // A. 動画書き出し
            VStack(alignment: .leading, spacing: 12) {
                Text("video_export_section")
                    .appSemanticFont(.subheadline, weight: .bold)
                    .foregroundColor(.primary)
                    .padding(.bottom, 2)
                
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("video_loop_sequence", isOn: Binding(
                            get: { isLoopSequence },
                            set: { updateWithUndo(\.isLoopSequence, to: $0) }
                        ))
                        .appSemanticFont(.subheadline)
                        .tint(.brightTeal)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("video_sequence_loop_count")
                                .appSemanticFont(.headline, weight: .bold)
                                .foregroundColor(.primary)
                            Spacer()
                            ResetButton(isModified: exportRepeats != 1) {
                                updateWithUndo(\.exportRepeats, to: 1)
                            }
                            NumericInput(value: .init(get: { Double(exportRepeats) }, set: { updateWithUndo(\.exportRepeats, to: Int($0)) }), range: 1...10, format: "%.0f")
                        }
                        Slider(value: .init(get: { Double(exportRepeats) }, set: { exportRepeats = Int($0) }), in: 1...10, step: 1, onEditingChanged: { editing in
                            if editing { startSliderUndo(for: "exportRepeats", value: Double(exportRepeats)) }
                            else {
                                endStateSliderUndo(for: "exportRepeats", property: \.exportRepeats)
                                settings.isDirty = true
                            }
                        })
                        .tint(.brightTeal)
                    }
                    .disabled(!isLoopSequence)
                    .opacity(isLoopSequence ? 1.0 : 0.5)
                }
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.6 : 1.0)

                Text(String(format: NSLocalizedString("video_total_label %.1f", comment: ""), totalSequenceDuration))
                    .appSemanticFont(.headline, weight: .bold)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("video_res")
                            .appSemanticFont(.headline, weight: .bold)
                        Picker("", selection: Binding(
                            get: { exportResolution },
                            set: { updateWithUndo(\.exportResolution, to: $0) }
                        )) {
                            Text("720p(HD)").tag("720p")
                            Text("1080p(FHD)").tag("1080p")
                            Text("2160p(4K)").tag("2160p")
                            Text("数値入力").tag("custom")
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        
                        if exportResolution == "custom" {
                            HStack(spacing: 4) {
                                NumericInput(value: $customExportVideoLongSide, range: 256...3840, format: "%.0f")
                                Text("px (1眼長辺: 256〜3840)")
                                    .appSemanticFont(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("video_fps")
                            .appSemanticFont(.headline, weight: .bold)
                        Picker("video_fps", selection: Binding(
                            get: { exportFPS },
                            set: { updateWithUndo(\.exportFPS, to: $0) }
                        )) {
                            Text("30").tag(30)
                            Text("60").tag(60)
                        }
                        .pickerStyle(.menu)
                    }
                }
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.6 : 1.0)
                
                if settings.stereoMode == 0 {
                    Toggle(isOn: Binding(
                        get: { settings.isHalfSBS },
                        set: { updateSettingsWithUndo(\.isHalfSBS, to: $0) }
                    )) {
                        HStack {
                            Text("stereo_half_sbs")
                                .appSemanticFont(.subheadline, weight: .bold)
                                .foregroundColor(.primary)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .brightTeal))
                    .padding(.vertical, 4)
                    .disabled(isPreviewing)
                    .opacity(isPreviewing ? 0.6 : 1.0)
                }
                
                Toggle(isOn: $exportSpatialVideo) {
                    HStack {
                        Text("video_spatial_toggle")
                            .appSemanticFont(.subheadline, weight: .bold)
                            .foregroundColor(.primary)
                        Image(systemName: "visionpro")
                            .foregroundColor(.brightTeal)
                    }
                }
                .toggleStyle(SwitchToggleStyle(tint: .brightTeal))
                .padding(.vertical, 2)
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.6 : 1.0)
                .onChange(of: exportSpatialVideo) { _, newValue in
                    if newValue {
                        exportRGBDVideo = false
                        exportDepthVideo = false
                    }
                }
                
                Toggle(isOn: $exportRGBDVideo) {
                    HStack {
                        Text("export_rgbd_video")
                            .appSemanticFont(.subheadline, weight: .bold)
                            .foregroundColor(.primary)
                        Image(systemName: "square.split.2x1.fill")
                            .foregroundColor(.brightPurple)
                    }
                }
                .toggleStyle(SwitchToggleStyle(tint: .brightPurple))
                .padding(.vertical, 2)
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.6 : 1.0)
                .onChange(of: exportRGBDVideo) { _, newValue in
                    if newValue {
                        exportSpatialVideo = false
                        exportDepthVideo = false
                    }
                }
                
                Toggle(isOn: $exportDepthVideo) {
                    HStack {
                        Text("export_depth_video")
                            .appSemanticFont(.subheadline, weight: .bold)
                            .foregroundColor(.primary)
                        Image(systemName: "square.stack.3d.up.fill")
                            .foregroundColor(.brightPurple)
                    }
                }
                .toggleStyle(SwitchToggleStyle(tint: .brightPurple))
                .padding(.vertical, 2)
                .disabled(isPreviewing)
                .opacity(isPreviewing ? 0.6 : 1.0)
                .onChange(of: exportDepthVideo) { _, newValue in
                    if newValue {
                        exportSpatialVideo = false
                        exportRGBDVideo = false
                    }
                }
                
                VStack(spacing: 8) {
                    Button(action: startVideoExport) {
                        Label("video_export_btn", systemImage: "video.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.brightTeal)
                    .disabled(isPreviewing || videoExporter.isExporting || bookmarks.isEmpty)
                    .customTooltip(String(localized: "video_export_btn") + " (⌘E)", offsetY: 36)
                    
                    Button(action: startSelectedVideoExport) {
                        Label("export_selected_video_dots", systemImage: "video.badge.plus")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.brightTeal)
                    .disabled(isPreviewing || videoExporter.isExporting || selectedBookmarkId == nil)
                    .customTooltip(String(localized: "export_selected_video_dots") + " (⇧⌘E)", offsetY: 36)
                }
            }
            
            Divider()
                .padding(.vertical, 6)
            
            // B. 画像書き出し
            VStack(alignment: .leading, spacing: 12) {
                Text("image_export_section")
                    .appSemanticFont(.subheadline, weight: .bold)
                    .foregroundColor(.primary)
                    .padding(.bottom, 2)
                
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("image_res")
                            .appSemanticFont(.headline, weight: .bold)
                            .foregroundColor(.primary)
                        Picker("", selection: $imageExportResolution) {
                            Text("720p(HD)").tag("720p")
                            Text("1080p(FHD)").tag("1080p")
                            Text("2160p(4K)").tag("2160p")
                            Text("数値入力").tag("custom")
                        }
                        .pickerStyle(.menu)
                        .labelsHidden()
                        
                        if imageExportResolution == "custom" {
                            HStack(spacing: 4) {
                                NumericInput(value: $customExportImageLongSide, range: 256...3840, format: "%.0f")
                                Text("px (1眼長辺: 256〜3840)")
                                    .appSemanticFont(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    if settings.stereoMode == 0 {
                        Toggle(isOn: Binding(
                            get: { settings.isHalfSBS },
                            set: { updateSettingsWithUndo(\.isHalfSBS, to: $0) }
                        )) {
                            HStack {
                                Text("stereo_half_sbs")
                                    .appSemanticFont(.subheadline, weight: .bold)
                                    .foregroundColor(.primary)
                            }
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .brightTeal))
                        .padding(.vertical, 4)
                    }
                    
                    Toggle(isOn: $exportSpatialPhoto) {
                        HStack {
                            Text("photo_spatial_toggle")
                                .appSemanticFont(.subheadline, weight: .bold)
                                 .foregroundColor(.primary)
                            Image(systemName: "visionpro")
                                 .foregroundColor(.brightTeal)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .brightTeal))
                    .disabled(settings.stereoMode == 6 || settings.stereoMode == 7)
                    .opacity((settings.stereoMode == 6 || settings.stereoMode == 7) ? 0.5 : 1.0)
                    .onChange(of: exportSpatialPhoto) { _, newValue in
                        if newValue {
                            exportPortraitPhoto = false
                            exportRGBDPhoto = false
                            exportDepthPhoto = false
                        }
                    }
                    
                    Toggle(isOn: $exportPortraitPhoto) {
                        HStack {
                            Text("photo_portrait_toggle")
                                .appSemanticFont(.subheadline, weight: .bold)
                                 .foregroundColor(.primary)
                            Image(systemName: "camera.aperture")
                                 .foregroundColor(.brightTeal)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .brightTeal))
                    .onChange(of: exportPortraitPhoto) { _, newValue in
                        if newValue {
                            exportSpatialPhoto = false
                            exportRGBDPhoto = false
                            exportDepthPhoto = false
                        }
                    }
                    
                    Toggle(isOn: $exportRGBDPhoto) {
                        HStack {
                            Text("photo_rgbd_toggle")
                                .appSemanticFont(.subheadline, weight: .bold)
                                .foregroundColor(.primary)
                            Image(systemName: "square.split.2x1.fill")
                                .foregroundColor(.brightPurple)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .brightPurple))
                    .onChange(of: exportRGBDPhoto) { _, newValue in
                        if newValue {
                            exportSpatialPhoto = false
                            exportPortraitPhoto = false
                            exportDepthPhoto = false
                        }
                    }
                    
                    Toggle(isOn: $exportDepthPhoto) {
                        HStack {
                            Text("photo_depth_toggle")
                                .appSemanticFont(.subheadline, weight: .bold)
                                .foregroundColor(.primary)
                            Image(systemName: "square.stack.3d.up.fill")
                                .foregroundColor(.brightPurple)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .brightPurple))
                    .onChange(of: exportDepthPhoto) { _, newValue in
                        if newValue {
                            exportSpatialPhoto = false
                            exportPortraitPhoto = false
                            exportRGBDPhoto = false
                        }
                    }
                    
                    Button(action: { saveImageSignal += 1 }) {
                        Label("save_image", systemImage: "camera")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.brightTeal)
                    .customTooltip(String(localized: "save_image") + " (⌥⇧⌘S)", offsetY: 36)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("depth_export_format_title")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.top, 2)
                        
                        Picker("", selection: $depthExportFormat) {
                            Text("depth_format_depth_only").tag("depthOnly")
                            Text("depth_format_rgbd").tag("rgbd")
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                    .padding(.top, 4)
                    
                    Button(action: {
                        let isRGBD = depthExportFormat == "rgbd"
                        exportDepthMap(asRGBD: isRGBD)
                    }) {
                        Label(depthExportFormat == "rgbd" ? "export_rgbd" : "export_depth_map",
                              systemImage: depthExportFormat == "rgbd" ? "square.split.2x1.fill" : "square.stack.3d.up.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.brightPurple)
                    .customTooltip(String(localized: depthExportFormat == "rgbd" ? "export_rgbd" : "export_depth_map"), offsetY: 36)
                }
            }
        }
    }

    
    @ViewBuilder
    private var detailView: some View {
        ZStack {
            Color(white: 0.25).edgesIgnoringSafeArea(.all)
            
            if isShowingPLYPreview {
                GeometryReader { geometry in
                    let safeWidth = max(1.0, geometry.size.width)
                    let safeHeight = max(1.0, geometry.size.height)
                    
                    // Timeline visibility flag
                    let isShowingTimelineBar = !bookmarks.isEmpty && !isPreviewing && settings.isShowingTimeline && !isFullScreenPreview
                    
                    // Deduct timeline height to calculate correct preview aspect ratio (timeline height is approx 120pt)
                    let timelineHeight: CGFloat = isShowingTimelineBar ? 120 : 0
                    let previewHeight = max(1.0, safeHeight - timelineHeight)
                    
                    let effectiveRatio: CGFloat = {
                        if settings.displayMode != 0 {
                            return currentAspectRatio ?? (16.0 / 9.0)
                        } else {
                            let rawRatio = safeWidth / previewHeight
                            if settings.stereoMode == 0 && settings.isHalfSBS {
                                return rawRatio / 2.0
                            }
                            return rawRatio
                        }
                    }()
                    let exportH: Double = {
                        switch exportResolution {
                        case "720p": return 720
                        case "2160p": return 2160
                        case "custom":
                            let maxDim = customExportVideoLongSide
                            let baseRatio = Double(effectiveRatio)
                            return (baseRatio >= 1.0) ? (maxDim / baseRatio) : maxDim
                        default: return 1080
                        }
                    }()
                    let exportRatio: Double = {
                        if exportSpatialVideo {
                            return settings.baseAspectRatio(for: settings.displayMode)
                        } else {
                            return Double(currentAspectRatio ?? (16.0 / 9.0))
                        }
                    }()
                    let exportRawW = exportH * exportRatio + 1.0
                    let exportEvenW = (Int(exportRawW) / 2) * 2
                    let computedExportWidth: Double = max(128.0, Double(exportEvenW))
                    let computedExportHeight: Double = max(128.0, exportH)
                    let previewConfig = PreviewExportConfig(
                        exportPreset: exportPreset,
                        orbitAngle: exportOrbitAngle,
                        orbitDirection: Int(exportOrbitDirection),
                        moveAmount: exportMoveAmount,
                        repeats: Double(exportRepeats),
                        moveAxis: exportMoveAxis,
                        swingPivot: exportSwingPivot,
                        isSmoothTransition: isSmoothTransition,
                        isPlayContinuously: isPlayContinuously,
                        isLoopSequence: isLoopSequence,
                        exportFrameDrop: exportFrameDrop,
                        useFrameDrop: useFrameDrop,
                        exportShakeAmount: exportShakeAmount,
                        playbackSpeed: playbackSpeed,
                        totalSequenceDuration: totalSequenceDuration,
                        playbackStartOffset: playbackStartOffset,
                        shakeSpeed: Double(exportShakeSpeed),
                        useShake: exportUseShake,
                        exportWidth: computedExportWidth,
                        exportHeight: computedExportHeight,
                        exportFrameSignal: exportFrameSignal,
                        exportProgress: exportProgress,
                        isSpatialVideo: exportSpatialVideo
                    )

                    VStack(spacing: 0) {
                        ZStack {
                            metalSceneLayer(config: previewConfig)
                            
                            CameraGuideGrid()
                                .opacity((isAdjustingRoll || isInteractingWithPreview) ? 1 : 0)
                            
                            autoCaptureWaitingOverlay
                            
                            // Full Screen Toggles
                            VStack {
                                HStack {
                                    Spacer()
                                    if isFullScreenPreview {
                                        Button(action: { toggleFullScreen() }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: "xmark.circle.fill")
                                                Text("exit_full_screen")
                                                    .font(.system(size: 13, weight: .bold))
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(.ultraThinMaterial)
                                            .cornerRadius(20)
                                            .shadow(radius: 10)
                                        }
                                        .buttonStyle(.plain)
                                        .keyboardShortcut(.cancelAction)
                                        .padding(isFullScreenPreview ? 12 : 24)
                                    } else {
                                        Button(action: { toggleFullScreen() }) {
                                            Image(systemName: "arrow.up.left.and.arrow.down.right.circle.fill")
                                                .font(.system(size: 28))
                                                .symbolRenderingMode(.hierarchical)
                                                .foregroundColor(.white.opacity(0.8))
                                        }
                                        .buttonStyle(.plain)
                                        .help("menu_toggle_fullscreen")
                                        .padding(16)
                                    }
                                }
                                Spacer()
                            }
                        }
                        .aspectRatio(effectiveRatio, contentMode: .fit)
                        .frame(minWidth: settings.displayMode != 0 ? 400 : nil, minHeight: settings.displayMode != 0 ? 300 : nil)
                        .background(settings.displayMode != 0 ? Color.black.opacity(0.1) : Color.clear)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        
                        // Timeline Bar (Vertical Bottom)
                        if isShowingTimelineBar {
                            bookmarkTimelineView
                                .disabled(settings.isModelLoading)
                                .fixedSize(horizontal: false, vertical: true)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .frame(width: safeWidth, height: safeHeight)
                }
                .ignoresSafeArea(isFullScreenPreview ? .all : [])
            } else if missingPLYPath != nil {
                missingFileView
                    .transition(.opacity)
            } else {
                premiumLandingView
            }
            
            if let error = errorMessage {
                VStack {
                    Spacer()
                    HStack(spacing: 12) {
                        Text(error)
                            .font(.system(.subheadline, design: .rounded).bold())
                        
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Color.red.opacity(0.9))
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    )
                    .foregroundColor(.white)
                    .onTapGesture {
                        withAnimation {
                            errorMessage = nil
                        }
                    }
                    .padding(.bottom, 24)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(999)
            }
        }
        .dropDestination(for: URL.self) { items, location in
            let isAnySheetPresented = isShowingVideoExportSheet
            // シート表示中、プロジェクトファイルが開かれている時、または3DGSモデルが読み込まれている時はドラッグ＆ドロップを禁止
            guard !isAnySheetPresented && settings.currentProjectPath == nil && !settings.isModelLoaded else { return false }
            if let url = items.first {
                processDroppedURL(url, shouldReset: true)
                return true
            }
            return false
        }
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button(action: {
                    withAnimation {
                    settings.isShowingInspector.toggle()
                    }
                }) {
                    Label("toolbar_sidebar", systemImage: "sidebar.right")
                }
                .disabled(isPreviewing)
            }
            
            // MARK: - Principal Action Items (Centered)
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    // Zone 0: Project Operations (Far left)
                    ControlGroup {
                        Button(action: {
                            handleUnsavedChanges(before: .new)
                        }) {
                            Label("toolbar_new_project_short", systemImage: "plus.square.dashed")
                        }
                        .customTooltip(String(localized: "toolbar_new_project") + " (⌘N)")
                        .disabled(!settings.isModelLoaded)

                        Button(action: {
                            handleUnsavedChanges(before: .selectProject)
                        }) {
                            Label("toolbar_project_open_short", systemImage: "archivebox")
                        }
                        .customTooltip(String(localized: "toolbar_project_open") + " (⌘O)")
                    } label: {
                        Text("toolbar_zone_project")
                    }
                    .controlGroupStyle(.automatic)
                    .labelStyle(.titleAndIcon)
                    .disabled(isPreviewing)
                    


                    Rectangle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 1, height: 24)
                    
                    // Zone 2: Open Panorama Image
                    ControlGroup {
                        Button(action: {
                            handleUnsavedChanges(before: .selectModel)
                        }) {
                            Label("toolbar_open_short", systemImage: "photo.badge.plus")
                        }
                        .customTooltip(String(localized: "toolbar_open") + " (⇧⌘O)")
                    } label: {
                        Text("toolbar_zone_open")
                    }
                    .controlGroupStyle(.automatic)
                    .labelStyle(.titleAndIcon)
                    .disabled(settings.isModelLoaded || isPreviewing)
                    
                    Rectangle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 1, height: 24)
                    
                    // Zone 3: Viewing Controls
                    ControlGroup {
                        let isMultiSelected = selectedBookmarkIds.count >= 2
                        Button(action: {
                            if !isPreviewing {
                                if isMultiSelected {
                                    previewSelectedKeyframe()
                                } else {
                                    togglePreview()
                                }
                            }
                        }) {
                            if isMultiSelected {
                                Label("toolbar_playback_selected_short", systemImage: "play.circle.fill")
                            } else {
                                Label("toolbar_playback_short", systemImage: "play.fill")
                            }
                        }
                        .customTooltip(
                            isMultiSelected
                                ? (String(localized: "menu_preview_selected") + " (⌘P)")
                                : (String(localized: "toolbar_playback") + " (⌘P)")
                        )
                        .disabled(isPreviewing || !isShowingPLYPreview || bookmarks.isEmpty || settings.isModelFileMissing)

                        Button(action: { stopPreview() }) {
                            Label("menu_stop_preview", systemImage: "stop.fill")
                        }
                        .customTooltip(String(localized: "menu_stop_preview") + " (⌘.)")
                        .disabled(!isPreviewing || !isShowingPLYPreview || bookmarks.isEmpty || settings.isModelFileMissing)
                    } label: {
                        Text("toolbar_zone_view")
                    }
                    .controlGroupStyle(.automatic)
                    .labelStyle(.titleAndIcon)

                    Rectangle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: 1, height: 24)
                    
                    // Zone 4: Inspector Tab Navigation
                    HStack(spacing: 4) {
                        Button(action: { navigateToTab(0) }) {
                            Label("inspector_tab_general_short", systemImage: "slider.horizontal.3")
                        }
                        .foregroundStyle(selectedInspectorTab == 0 ? Color.white : Color.brightPurple)
                        .background(selectedInspectorTab == 0 ? Color.brightPurple.opacity(0.3) : Color.clear)
                        .cornerRadius(5)
                        .customTooltip(String(localized: "inspector_tab_general") + " (⌘1)")

                        Button(action: { navigateToTab(1) }) {
                            Label("inspector_tab_framing_short", systemImage: "camera.viewfinder")
                        }
                        .foregroundStyle(selectedInspectorTab == 1 ? Color.white : Color.brightBlue)
                        .background(selectedInspectorTab == 1 ? Color.brightBlue.opacity(0.3) : Color.clear)
                        .cornerRadius(5)
                        .customTooltip(String(localized: "inspector_tab_framing") + " (⌘2)")
                        
                        Button(action: { navigateToTab(2) }) {
                            Label("inspector_tab_motion_short", systemImage: "sparkles")
                        }
                        .foregroundStyle(selectedInspectorTab == 2 ? Color.white : Color.brightPink)
                        .background(selectedInspectorTab == 2 ? Color.brightPink.opacity(0.3) : Color.clear)
                        .cornerRadius(5)
                        .customTooltip(String(localized: "inspector_tab_motion") + " (⌘3)")

                        Button(action: { navigateToTab(3) }) {
                            Label("inspector_tab_export_short", systemImage: "square.and.arrow.up.fill")
                        }
                        .foregroundStyle(selectedInspectorTab == 3 ? Color.white : Color.brightTeal)
                        .background(selectedInspectorTab == 3 ? Color.brightTeal.opacity(0.3) : Color.clear)
                        .cornerRadius(5)
                        .customTooltip(String(localized: "inspector_tab_export") + " (⌘4)")
                    }
                    .disabled(!isShowingPLYPreview || bookmarks.isEmpty || isPreviewing || settings.isModelFileMissing)
                }
                .disabled(settings.isModelLoading)
            }
        }
        .labelStyle(.titleAndIcon)
        .onChange(of: isPreviewing) { _, newValue in
            AppSettings.shared.isPreviewing = newValue
            if newValue {
                // プレビュー開始時に、現在のキーフレーム選択状態を退避保存
                previewPreselectedBookmarkId = selectedBookmarkId
                previewPreselectedBookmarkIds = selectedBookmarkIds
            } else {
                // プレビュー終了時
                if let preselectedId = previewPreselectedBookmarkId,
                   let preselected = bookmarks.first(where: { $0.id == preselectedId }) {
                    selectedBookmarkId = preselectedId
                    selectedBookmarkIds = previewPreselectedBookmarkIds
                    applyBookmarkToState(preselected, updateExportPreset: true)
                } else if let firstBookmark = bookmarks.first {
                    selectedBookmarkId = firstBookmark.id
                    selectedBookmarkIds = [firstBookmark.id]
                    applyBookmarkToState(firstBookmark, updateExportPreset: true)
                }
                // 退避データをクリア
                previewPreselectedBookmarkId = nil
                previewPreselectedBookmarkIds = []
            }
        }
        .onChange(of: isExportingVideo) { _, newValue in
            AppSettings.shared.isExportingVideo = newValue
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSUndoManagerDidUndoChange)) { _ in
            self.settings.updateUndoRedoState(from: self.undoManager)
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSUndoManagerDidRedoChange)) { _ in
            self.settings.updateUndoRedoState(from: self.undoManager)
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSUndoManagerDidCloseUndoGroup)) { _ in
            self.settings.updateUndoRedoState(from: self.undoManager)
        }
        .onReceive(NotificationCenter.default.publisher(for: .undoApplyBookmarks)) { notification in
            if let newBookmarks = notification.object as? [Bookmark] {
                // セーフガード: モデルが読み込まれている状態でキーフレームを0個に消去しようとするUndoは無視する
                if newBookmarks.isEmpty && (self.settings.isModelLoaded || self.isShowingPLYPreview) {
                    print("[Swift] WARNING: Intercepted undo that would leave bookmarks empty while model is loaded. Ignoring to prevent UI freeze.")
                    return
                }
                self.applyBookmarkChange(newBookmarks)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .undoApplyCameraTheta)) { notification in
            if let val = notification.object as? Double {
                let old = self.cameraTheta
                self.cameraTheta = val
                self.syncSelectedKeyframeFromGlobalSettings()
                self.registerCameraThetaUndo(from: old, to: val)
                DispatchQueue.main.async {
                    if let id = self.selectedBookmarkId {
                        self.updatingBookmarkId = id
                        self.shouldBypassDebounce = true
                        self.captureBookmarkSignal += 1
                    }
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .undoApplyCameraPhi)) { notification in
            if let val = notification.object as? Double {
                let old = self.cameraPhi
                self.cameraPhi = val
                self.syncSelectedKeyframeFromGlobalSettings()
                self.registerCameraPhiUndo(from: old, to: val)
                DispatchQueue.main.async {
                    if let id = self.selectedBookmarkId {
                        self.updatingBookmarkId = id
                        self.shouldBypassDebounce = true
                        self.captureBookmarkSignal += 1
                    }
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .undoApplyExportSwingPivot)) { notification in
            if let val = notification.object as? Double {
                let old = self.exportSwingPivot
                self.exportSwingPivot = val
                self.syncSelectedKeyframeFromGlobalSettings()
                self.registerExportSwingPivotUndo(from: old, to: val)
            }
        }
        .onChange(of: settings.focus) { oldValue, newValue in
            if isAutofocusActive || isAutoDepthBudgetActive {
                if isAutofocusActive { isAutofocusActive = false }
                self.syncSelectedKeyframeFromGlobalSettings()
                let um = undoManager
                let s = settings
                if oldValue != newValue {
                    um?.registerUndo(withTarget: s) { target in
                        let curr = target.focus
                        target.focus = oldValue
                        target.isDirty = true
                        um?.registerUndo(withTarget: target) { t in
                            t.focus = curr
                            t.isDirty = true
                        }
                    }
                }
            }
        }
        .onChange(of: settings.depth) { oldValue, newValue in
            if isAutoDepthBudgetActive {
                isAutoDepthBudgetActive = false
                self.syncSelectedKeyframeFromGlobalSettings()
                let um = undoManager
                let s = settings
                if oldValue != newValue {
                    um?.registerUndo(withTarget: s) { target in
                        let curr = target.depth
                        target.depth = oldValue
                        target.isDirty = true
                        um?.registerUndo(withTarget: target) { t in
                            t.depth = curr
                            t.isDirty = true
                        }
                    }
                }
            }
        }
        // For "At a glance" with text, we could use .titleAndIcon if the toolbar allows, 
        // but grouping and icons already make it much clearer.
    }
    
    private var premiumLandingView: some View {
        VStack(spacing: 48) {
            // Background visual (Refined Sapphire & Ice Blue Glow)
            ZStack {
                // Outer ambient glow
                Circle()
                    .fill(LinearGradient(colors: [Color(red: 0.2, green: 0.5, blue: 0.9).opacity(0.4), Color(red: 0.4, green: 0.8, blue: 1.0).opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 400, height: 400)
                    .blur(radius: 80)
                
                // Inner core glow
                Circle()
                    .fill(Color(red: 0.3, green: 0.6, blue: 1.0).opacity(0.2))
                    .frame(width: 260, height: 260)
                    .blur(radius: 40)
                
                // App Icon (High-definition fixed asset for maximum clarity)
                Button(action: {
                    handleUnsavedChanges(before: .selectProject)
                }) {
                    Image("WelcomeIcon")
                        .resizable()
                        .interpolation(.high)
                        .antialiased(true)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 330, height: 330) // 220 * 1.5 = 330
                        .clipShape(RoundedRectangle(cornerRadius: 72)) // Adjusted corner radius
                        .shadow(color: .black.opacity(0.35), radius: 30, x: 0, y: 20)
                        .scaleEffect(isHoveringWelcomeIcon ? 1.02 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHoveringWelcomeIcon)
                }
                .buttonStyle(.plain)
                .onHover { isHoveringWelcomeIcon = $0 }
                .help(String(localized: "toolbar_project_open") + " (⌘O)")
            }
            .padding(.top, 20)
            
            VStack(spacing: 44) {
                Text(String(localized: "premium_subtitle"))
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, .white.opacity(0.6)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 60)
                
                // Quick Start Guide - Black Recovery Card
                HStack(alignment: .top, spacing: 0) {
                    GuideItemButton(icon: "photo.on.rectangle.angled", 
                                    title: "guide_step_1_title", 
                                    desc: "guide_step_1_desc", 
                                    color: Color(red: 0.2, green: 0.65, blue: 0.95)) {
                        isShowingStep1Tutorial = true
                    }
                    .popover(isPresented: $isShowingStep1Tutorial, arrowEdge: .bottom) {
                        tutorialPopoverContent(
                            title: "tutorial_step1_title",
                            detail: "tutorial_step1_detail",
                            actionTitle: "tutorial_step1_action",
                            icon: "photo.on.rectangle.angled",
                            color: Color(red: 0.2, green: 0.65, blue: 0.95)
                        ) {
                            isShowingStep1Tutorial = false
                            handleUnsavedChanges(before: .selectModel)
                        }
                    }
                    
                    chevronSpacer

                    GuideItemButton(icon: "waveform.path.ecg", 
                                    title: "guide_step_2_title", 
                                    desc: "guide_step_2_desc", 
                                    color: Color(red: 0.2, green: 0.78, blue: 0.55)) {
                        isShowingStep2Tutorial = true
                    }
                    .popover(isPresented: $isShowingStep2Tutorial, arrowEdge: .bottom) {
                        tutorialPopoverContent(
                            title: "tutorial_step2_title",
                            detail: "tutorial_step2_detail",
                            actionTitle: "tutorial_step2_action",
                            icon: "waveform.path.ecg",
                            color: Color(red: 0.2, green: 0.78, blue: 0.55)
                        ) {
                            isShowingStep2Tutorial = false
                            handleUnsavedChanges(before: .selectModel)
                        }
                    }
                    
                    chevronSpacer

                    GuideItemButton(icon: "eyeglasses", 
                                    title: "guide_step_3_title", 
                                    desc: "guide_step_3_desc", 
                                    color: Color(red: 0.3, green: 0.55, blue: 0.95)) {
                        isShowingStep3Tutorial = true
                    }
                    .popover(isPresented: $isShowingStep3Tutorial, arrowEdge: .bottom) {
                        tutorialPopoverContent(
                            title: "tutorial_step3_title",
                            detail: "tutorial_step3_detail",
                            actionTitle: nil,
                            icon: "eyeglasses",
                            color: Color(red: 0.3, green: 0.55, blue: 0.95)
                        )
                    }

                    chevronSpacer

                    GuideItemButton(icon: "visionpro", 
                                    title: "guide_step_4_title", 
                                    desc: "guide_step_4_desc", 
                                    color: Color(red: 0.55, green: 0.4, blue: 0.95)) {
                        isShowingStep4Tutorial = true
                    }
                    .popover(isPresented: $isShowingStep4Tutorial, arrowEdge: .bottom) {
                        tutorialPopoverContent(
                            title: "tutorial_step4_title",
                            detail: "tutorial_step4_detail",
                            actionTitle: nil,
                            icon: "visionpro",
                            color: Color(red: 0.55, green: 0.4, blue: 0.95)
                        )
                    }
                }
                .padding(.vertical, 32)
                .padding(.horizontal, 24)
                .background(
                    ZStack {
                        // Glass background
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.ultraThinMaterial)
                            .opacity(0.8)
                        
                        // Subtle Metallic Border
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.5), 
                                        .blue.opacity(0.2), 
                                        .white.opacity(0.1), 
                                        .blue.opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    }
                )
                .shadow(color: .black.opacity(0.2), radius: 30, x: 0, y: 20)
            }
            .padding(.horizontal, 20)
            

            
            VStack(spacing: 6) {
                Text("Supports .jpg, .png, .heic, .tiff, .webp & .pstereo (PanorStereo Project)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.secondary.opacity(0.8))
                
                // Version or status indicator
                HStack(spacing: 8) {
                    Circle().fill(.green).frame(width: 6, height: 6)
                    Text("Ready for Depth Stereo")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.secondary.opacity(0.6))
                        .kerning(1.0)
                        .textCase(.uppercase)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                Image("HeroBackground")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea()
                
                // Darkening overlay for contrast
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
            }
        )
    }

    private var chevronSpacer: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .black))
            .foregroundColor(.secondary.opacity(0.3))
            .padding(.top, 22)
            .padding(.horizontal, 8)
    }

    private var missingFileView: some View {
        VStack(spacing: 32) {
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.15))
                    .frame(width: 240, height: 240)
                    .blur(radius: 40)
                
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 80))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.orange)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            }
            
            VStack(spacing: 12) {
                Text("file_missing")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundColor(.primary)
                
                if let path = missingPLYPath {
                    Text(URL(fileURLWithPath: path).lastPathComponent)
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Text(String(localized: "missing_file_description_text", defaultValue: "プロジェクトに関連付けられたパノラマ画像ファイルが見つかりません。\nファイルを移動または削除した可能性があります。"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Button(action: relinkPLY) {
                HStack(spacing: 10) {
                    Image(systemName: "link.badge.plus")
                        .font(.headline)
                    Text("relink_button")
                        .font(.system(.headline, design: .rounded).bold())
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.orange, .red],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(16)
                .shadow(color: .orange.opacity(0.4), radius: 20, x: 0, y: 10)
                .scaleEffect(isHoveringRelinkLarge ? 1.05 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHoveringRelinkLarge)
            }
            .buttonStyle(.plain)
            .onHover { isHoveringRelinkLarge = $0 }
            
            Button(action: { handleUnsavedChanges(before: .new) }) {
                Text(String(localized: "relink_reset_to_new_text", defaultValue: "新しいプロジェクトとしてリセット"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .underline()
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                Color.black.opacity(0.05)
                Circle()
                    .fill(Color.orange.opacity(0.05))
                    .frame(width: 500, height: 500)
                    .blur(radius: 100)
                    .offset(x: 200, y: -200)
            }
        )
    }
    
    @ViewBuilder
    private func tutorialPopoverContent(
        title: String,
        detail: String,
        actionTitle: String?,
        icon: String,
        color: Color,
        action: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(color)
                }
                
                Text(NSLocalizedString(title, comment: ""))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Text(NSLocalizedString(detail, comment: ""))
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.secondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 280, alignment: .leading)
            
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    HStack(spacing: 8) {
                        Text(NSLocalizedString(actionTitle, comment: ""))
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 14))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(color: color.opacity(0.3), radius: 6, x: 0, y: 3)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
        }
        .padding(20)
        .background(VisualEffectView(material: .popover, blendingMode: .withinWindow))
    }

    
    // MARK: - Helper Methods

    private func registerCameraThetaUndo(from oldValue: Double, to newValue: Double) {
        undoManager?.registerUndo(withTarget: undoManager!) { _ in
            NotificationCenter.default.post(name: .undoApplyCameraTheta, object: oldValue)
        }
    }

    private func registerCameraPhiUndo(from oldValue: Double, to newValue: Double) {
        undoManager?.registerUndo(withTarget: undoManager!) { _ in
            NotificationCenter.default.post(name: .undoApplyCameraPhi, object: oldValue)
        }
    }

    private func registerExportSwingPivotUndo(from oldValue: Double, to newValue: Double) {
        undoManager?.registerUndo(withTarget: undoManager!) { _ in
            NotificationCenter.default.post(name: .undoApplyExportSwingPivot, object: oldValue)
        }
    }

    /// For ContentView @State vars: just mutate (no undo target available for struct)
    private func updateWithUndo<T: Equatable>(_ property: ReferenceWritableKeyPath<ContentView, T>, to newValue: T) {
        self[keyPath: property] = newValue
        settings.isDirty = true
    }

    /// For AppSettings (class) properties: use settings object as undo target
    private func updateSettingsWithUndo<T: Equatable>(_ property: ReferenceWritableKeyPath<AppSettings, T>, to newValue: T) {
        let s = settings
        let oldValue = s[keyPath: property]
        if oldValue == newValue { return }
        
        // 特殊対応: stereoModeが0, 1, 5 (SBS, LR/RL, 偏光) 以外になる場合、isSwappedをfalseにする
        var isSwappedOldValue: Bool? = nil
        if property == \.stereoMode, let newStereoMode = newValue as? Int, newStereoMode != 0, newStereoMode != 1, newStereoMode != 5 {
            if s.isSwapped {
                isSwappedOldValue = s.isSwapped
            }
        }
        
        let um = undoManager
        um?.registerUndo(withTarget: s) { target in
            let curr = target[keyPath: property]
            target[keyPath: property] = oldValue
            
            // Undo時のスワップ復元
            if let oldSwapped = isSwappedOldValue {
                target.isSwapped = oldSwapped
            }
            
            target.isDirty = true
            um?.registerUndo(withTarget: target) { t in
                t[keyPath: property] = curr
                if isSwappedOldValue != nil {
                    t.isSwapped = false
                }
                t.isDirty = true
            }
        }
        s[keyPath: property] = newValue
        if isSwappedOldValue != nil {
            s.isSwapped = false
        }
        s.isDirty = true
    }

    private func startSliderUndo(for key: String, value: Double) {
        initialSliderValues[key] = value
    }

    /// Slider undo for AppSettings Double/Float properties
    private func endSliderUndo<T: BinaryFloatingPoint>(for key: String, property: ReferenceWritableKeyPath<AppSettings, T>) {
        guard let oldValue = initialSliderValues[key] else { return }
        let newValue = Double(settings[keyPath: property])
        if oldValue != newValue {
            let s = settings
            let oldT = T(oldValue)
            let newT = T(newValue)
            let um = undoManager
            um?.registerUndo(withTarget: s) { target in
                target[keyPath: property] = oldT
                target.isDirty = true
                um?.registerUndo(withTarget: target) { t in
                    t[keyPath: property] = newT
                    t.isDirty = true
                }
            }
        }
        initialSliderValues.removeValue(forKey: key)
    }

    /// Slider undo for ContentView @State — no undo target possible; just clear tracker
    private func endStateSliderUndo<T>(for key: String, property: ReferenceWritableKeyPath<ContentView, T>) {
        initialSliderValues.removeValue(forKey: key)
    }
    
    private var currentAspectRatio: CGFloat? {
        let baseRatio = CGFloat(settings.baseAspectRatio(for: settings.displayMode))
        if settings.stereoMode == 0 {
            return settings.isHalfSBS ? baseRatio : baseRatio * 2.0
        }
        return baseRatio
    }
    
    private func resetViewer() {
        isShowingPLYPreview = false
        outputPLYURL = nil
        settings.isModelLoading = false
        settings.isModelFileMissing = false
    }
    
    private func toggle2D3D() {
        if settings.stereoMode == 6 {
            // Restore last 3D mode
            settings.stereoMode = lastStereoMode
        } else {
            // Save current 3D mode and switch to 2D
            lastStereoMode = settings.stereoMode
            settings.stereoMode = 6
        }
    }
    
    fileprivate func navigateToTab(_ index: Int) {
        let wasInspectorHidden = !settings.isShowingInspector
        
        // 1. Ensure the sidebar is visible
        if wasInspectorHidden {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                settings.isShowingInspector = true
            }
        }
        
        let switchDelay = wasInspectorHidden ? 0.12 : 0.0
        DispatchQueue.main.asyncAfter(deadline: .now() + switchDelay) {
            withAnimation(.easeInOut(duration: 0.2)) {
                self.selectedInspectorTab = index
            }
        }
    }
    
    fileprivate func navigateToSection(_ id: String) {
        switch id {
        case "viewer_controls", "general", "stereo":
            navigateToTab(0)
        case "keyframe_settings", "framing":
            navigateToTab(1)
        case "keyframe_motion", "motion":
            navigateToTab(2)
        case "export_settings", "export":
            navigateToTab(3)
        default:
            navigateToTab(0)
        }
    }

    fileprivate func expandAllSections() {
        if !settings.isShowingInspector {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                settings.isShowingInspector = true
            }
        }
        
        scrollTarget = nil
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.easeInOut(duration: 0.3)) {
                self.isViewerControlsExpanded = true
                self.isKeyframeSettingsExpanded = true
                self.isKeyframeMotionExpanded = true
                self.isExportSettingsExpanded = true
            }
            
            // On "Show All", jump to top
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.scrollTarget = "viewer_controls"
            }
        }
    }

    fileprivate func collapseAllSections() {
        withAnimation(.easeInOut(duration: 0.3)) {
            self.isViewerControlsExpanded = false
            self.isKeyframeSettingsExpanded = false
            self.isKeyframeMotionExpanded = false
            self.isExportSettingsExpanded = false
        }
    }
    
    // MARK: - Video Support
    
    fileprivate func togglePreview() {
        if isPreviewing {
            stopPreview()
        } else {
            if bookmarks.isEmpty {
                isShowingNoKeyframesAlert = true
            } else {
                // If multiple keyframes are selected, preview the selected range
                if selectedBookmarkIds.count >= 2 {
                    previewSelectedKeyframe()
                    return
                }
                
                // Force reset to the first keyframe for full sequence playback
                if let firstBookmark = bookmarks.first {
                    if bookmarks.count == 1 {
                        // Redirect to individual preview function which uses linear orbit/etc paths
                        selectedBookmarkIds = [firstBookmark.id]
                        selectedBookmarkId = firstBookmark.id
                        previewSelectedKeyframe()
                    } else {
                        selectBookmark(firstBookmark, forceSingle: true)
                        jumpToBookmark = firstBookmark
                        lastJumpedBookmarkId = firstBookmark.id
                        self.isIndividualExportMode = false
                        self.exportPreset = "bookmark"
                        startPreview()
                    }
                }
            }
        }
    }
    
    fileprivate func previewSelectedKeyframe() {
        guard !selectedBookmarkIds.isEmpty else { return }
        
        // 1. Sync settings and determine preset
        if selectedBookmarkIds.count > 1 {
            // Multiple selection: Force bookmark interpolation mode
            self.exportPreset = "bookmark"
            if let primaryId = selectedBookmarkId, let primary = bookmarks.first(where: { $0.id == primaryId }) {
                self.jumpToBookmark = primary
                self.lastJumpedBookmarkId = primary.id
            }
        } else if let primaryId = selectedBookmarkId, let primary = bookmarks.first(where: { $0.id == primaryId }) {
            // Single selection: Sync ALL keyframe settings (preserve global exportRepeats)
            self.exportPreset = primary.videoPreset
            self.exportOrbitAngle = primary.orbitAngle
            self.exportOrbitDirection = Double(primary.orbitDirection)
            self.exportMoveAmount = primary.moveAmount
            self.exportMoveAxis = primary.moveAxis
            self.exportSwingPivot = primary.swingPivot
            self.exportShakeSpeed = primary.shakeSpeed
            self.exportUseShake = primary.useCameraShake
            self.exportShakeAmount = primary.shakeAmount
            
            // Ensure we jump to the correct state first
            self.jumpToBookmark = primary
            self.lastJumpedBookmarkId = primary.id
        }
        
        // 2. Start previewing in individual mode
        self.isIndividualExportMode = true
        if isPreviewing {
            // Already previewing, restart from the beginning of this animation
            exportProgress = 0.0
        } else {
            startPreview()
        }
    }
    
    private func startPreview() {
        exportPrepareSignal += 1
        isPreviewing = true
        isExportingVideo = false
        exportProgress = 0.0
    }
    
    fileprivate func stopPreview(resetProgress: Bool = true) {
        isPreviewing = false
        isIndividualExportMode = false
        if resetProgress {
            exportProgress = 0.0
        }
        exportFrameSignal += 1
    }
    
    fileprivate func toggleFullScreen() {
        // システム標準の全画面表示を切り替える
        // keyWindow が存在しない場合は何もしない
        if let window = NSApp.mainWindow ?? NSApp.keyWindow {
            window.toggleFullScreen(nil)
        }
    }
    
    fileprivate func exportDepthMap(asRGBD: Bool? = nil) {
        guard isShowingPLYPreview else { return }
        let isRGBD = asRGBD ?? (depthExportFormat == "rgbd")
        
        let depthPayloadOpt: (pngData: Data, suggestedFileName: String)?
        if isRGBD {
            depthPayloadOpt = DepthAnythingRunner.shared.currentRGBDSideBySidePNG()
        } else {
            depthPayloadOpt = DepthAnythingRunner.shared.currentDepth16BitPNG()
        }
        
        if let depthPayload = depthPayloadOpt {
            let savePanel = NSSavePanel()
            if #available(macOS 11.0, *) {
                savePanel.allowedContentTypes = [.png]
            } else {
                savePanel.allowedFileTypes = ["png"]
            }
            let baseName = settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? outputPLYURL?.deletingPathExtension().lastPathComponent
            let suffix = isRGBD ? "_rgbd.png" : "_depth.png"
            let initialName = baseName != nil ? "\(baseName!)\(suffix)" : depthPayload.suggestedFileName
            savePanel.nameFieldStringValue = initialName
            savePanel.canCreateDirectories = true
            savePanel.isExtensionHidden = false
            savePanel.title = String(localized: isRGBD ? "export_rgbd" : "export_depth_map")
            
            if savePanel.runModal() == .OK, let targetURL = savePanel.url {
                do {
                    try depthPayload.pngData.write(to: targetURL)
                    print("[Export] \(isRGBD ? "RGBD" : "Depth map") successfully saved to: \(targetURL.path)")
                } catch {
                    print("[Export] Failed to save depth/rgbd map: \(error.localizedDescription)")
                    let alert = NSAlert()
                    alert.messageText = String(localized: isRGBD ? "export_rgbd_failed" : "export_depth_map_failed")
                    alert.informativeText = error.localizedDescription
                    alert.alertStyle = .warning
                    alert.runModal()
                }
            }
        } else {
            let alert = NSAlert()
            alert.messageText = String(localized: "depth_map_not_available_title")
            alert.informativeText = String(localized: "depth_map_not_available_message")
            alert.alertStyle = .informational
            alert.runModal()
        }
    }
    
    fileprivate func saveViewpointDepth(asRGBD: Bool) {
        guard isShowingPLYPreview else { return }
        if asRGBD {
            exportRGBDPhoto = true
            exportSpatialPhoto = false
            exportPortraitPhoto = false
            exportDepthPhoto = false
        } else {
            exportDepthPhoto = true
            exportSpatialPhoto = false
            exportPortraitPhoto = false
            exportRGBDPhoto = false
        }
        saveImageSignal += 1
    }
    
    fileprivate func startVideoExport() {
        stopPreview()
        
        // Jump to the first keyframe to ensure we start from the beginning of the timeline
        if let firstBookmark = bookmarks.first {
            if bookmarks.count == 1 {
                // Redirect to individual export mode for single keyframe loop
                selectedBookmarkIds = [firstBookmark.id]
                selectedBookmarkId = firstBookmark.id
                startSelectedVideoExport()
                return
            } else {
                selectedBookmarkId = firstBookmark.id
                jumpToBookmark = firstBookmark
                lastJumpedBookmarkId = firstBookmark.id
                
                isIndividualExportMode = false
                exportPreset = "bookmark"
            }
        }
        
        exportPrepareSignal += 1
        
        let savePanel = NSSavePanel()
        if exportSpatialVideo {
            savePanel.allowedContentTypes = [.quickTimeMovie]
        } else {
            savePanel.allowedContentTypes = [.mpeg4Movie]
        }
        
        let baseName = settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? outputPLYURL?.deletingPathExtension().lastPathComponent ?? "video"
        let suffix: String
        if exportSpatialVideo {
            suffix = "_spatial"
        } else if exportDepthVideo {
            suffix = "_depth"
        } else if exportRGBDVideo {
            suffix = "_rgbd"
        } else {
            let baseSuffix: String
            switch settings.stereoMode {
            case 0: baseSuffix = settings.isHalfSBS ? "_hsbs" : "_sbs"
            case 1: baseSuffix = "_lrrl"
            case 2: baseSuffix = "_ana_dubois"
            case 3: baseSuffix = "_ana_color"
            case 4: baseSuffix = "_ana_gray"
            case 5: baseSuffix = "_intl"
            default: baseSuffix = "_2d"
            }
            suffix = baseSuffix + (settings.isSwapped ? "_x" : "")
        }
        let ext = exportSpatialVideo ? ".mov" : ".mp4"
        savePanel.nameFieldStringValue = baseName + suffix + ext
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            let width: CGFloat
            let height: CGFloat
            
            if exportSpatialVideo {
                // 空間ビデオの場合: 1眼分映像の最大長辺を 720p=1280px, 1080p=1920px, 2160p=3840px, custom=指定値 とする
                let maxDim: CGFloat
                switch exportResolution {
                case "720p": maxDim = 1280
                case "2160p": maxDim = 3840
                case "custom": maxDim = CGFloat(customExportVideoLongSide)
                default: maxDim = 1920
                }
                
                let ratio = CGFloat(settings.baseAspectRatio(for: settings.displayMode))
                
                if ratio >= 1.0 {
                    width = maxDim
                    height = round(maxDim / ratio)
                } else {
                    width = round(maxDim * ratio)
                    height = maxDim
                }
                print("[Swift] 空間ビデオ書き出し解像度決定 (1眼分長辺 \(maxDim)px, 比率 \(ratio)) -> \(width)x\(height)")
            } else {
                // 通常ビデオ(Side-by-Side等)の場合: 映像の縦（高さ）を 720p=720px, 1080p=1080px, 2160p=2160px に一致させる
                let h: CGFloat
                switch exportResolution {
                case "720p": h = 720
                case "2160p": h = 2160
                case "custom":
                    let maxDim = CGFloat(customExportVideoLongSide)
                    let baseRatio = CGFloat(settings.baseAspectRatio(for: settings.displayMode))
                    h = (baseRatio >= 1.0) ? round(maxDim / baseRatio) : maxDim
                default: h = 1080
                }
                
                let baseRatio = currentAspectRatio ?? (16.0 / 9.0)
                let ratio: CGFloat = exportRGBDVideo ? (baseRatio * 2.0) : baseRatio
                width = round(h * ratio)
                height = h
                print("[Swift] 通常/RGBDビデオ書き出し解像度決定 (縦 \(h)px, 比率 \(ratio)) -> \(width)x\(height)")
            }
            
            // Ensure dimensions are even (required by AVAssetWriter)
            let finalWidth = CGFloat(Int(width + 1) / 2 * 2)
            let finalHeight = CGFloat(Int(height + 1) / 2 * 2)
            let size = CGSize(width: finalWidth, height: finalHeight)
            
            // totalSequenceDuration は既に isLoopSequence と exportRepeats を反映した総再生時間を返す
            let totalDuration = totalSequenceDuration
            
            isExportingVideo = true
            isShowingVideoExportSheet = true
            
            videoExporter.startExport(to: url, size: size, fps: exportFPS, duration: totalDuration, isSpatial: exportSpatialVideo, fov: settings.fov) { outputURL in
                isExportingVideo = false
                isShowingVideoExportSheet = false
                // Trigger one last signal to JS to resume autonomous rendering
                exportFrameSignal += 1
            }
            
            // Trigger first frame of export
            exportProgress = 0.0
            exportFrameSignal += 1
            print("[Swift] 🎬 startVideoExport: Triggered first frame (exportFrameSignal=\(exportFrameSignal))")
        }
    }

    fileprivate func startSelectedVideoExport() {
        guard !selectedBookmarkIds.isEmpty else { return }
        
        isIndividualExportMode = true
        
        var presetNameForFile = "selected"
        if selectedBookmarkIds.count > 1 {
            // Multiple selection: Force bookmark interpolation mode
            exportPreset = "bookmark"
            presetNameForFile = "seq"
        } else if let primaryId = selectedBookmarkId, let bookmark = bookmarks.first(where: { $0.id == primaryId }) {
            // Single selection: Use bookmark's own preset
            exportPreset = bookmark.videoPreset
            presetNameForFile = bookmark.videoPreset
        }
        
        exportPrepareSignal += 1
        
        let savePanel = NSSavePanel()
        if exportSpatialVideo {
            savePanel.allowedContentTypes = [.quickTimeMovie]
        } else {
            savePanel.allowedContentTypes = [.mpeg4Movie]
        }
        
        let baseName = settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? outputPLYURL?.deletingPathExtension().lastPathComponent ?? "selected"
        let suffix: String
        if exportSpatialVideo {
            suffix = "_spatial"
        } else if exportDepthVideo {
            suffix = "_depth"
        } else if exportRGBDVideo {
            suffix = "_rgbd"
        } else {
            let baseSuffix: String
            switch settings.stereoMode {
            case 0: baseSuffix = settings.isHalfSBS ? "_hsbs" : "_sbs"
            case 1: baseSuffix = "_lrrl"
            case 2: baseSuffix = "_ana_dubois"
            case 3: baseSuffix = "_ana_color"
            case 4: baseSuffix = "_ana_gray"
            case 5: baseSuffix = "_intl"
            default: baseSuffix = "_2d"
            }
            suffix = baseSuffix + (settings.isSwapped ? "_x" : "")
        }
        let ext = exportSpatialVideo ? ".mov" : ".mp4"
        savePanel.nameFieldStringValue = baseName + suffix + "_\(presetNameForFile)" + ext
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            let height: CGFloat
            switch exportResolution {
            case "720p": height = 720
            case "2160p": height = 2160
            case "custom":
                let maxDim = CGFloat(customExportVideoLongSide)
                let baseRatio = CGFloat(settings.baseAspectRatio(for: settings.displayMode))
                height = (baseRatio >= 1.0) ? round(maxDim / baseRatio) : maxDim
            default: height = 1080
            }
            
            let baseRatio = exportSpatialVideo ? CGFloat(settings.baseAspectRatio(for: settings.displayMode)) : (currentAspectRatio ?? (16.0 / 9.0))
            let ratio: CGFloat = exportRGBDVideo ? (baseRatio * 2.0) : baseRatio
            let width = height * ratio
            
            // Ensure dimensions are even (required by AVAssetWriter)
            let finalWidth = CGFloat(Int(width + 1) / 2 * 2)
            let finalHeight = CGFloat(Int(height + 1) / 2 * 2)
            let size = CGSize(width: finalWidth, height: finalHeight)
            
            isExportingVideo = true
            isShowingVideoExportSheet = true
            
            let totalDuration = totalSequenceDuration
            
            videoExporter.startExport(to: url, size: size, fps: exportFPS, duration: totalDuration, isSpatial: exportSpatialVideo, fov: settings.fov) { outputURL in
                isExportingVideo = false
                isShowingVideoExportSheet = false
                // Trigger one last signal to JS to resume autonomous rendering
                exportFrameSignal += 1
            }
            
            // Trigger first frame of export
            exportProgress = 0.0
            exportFrameSignal += 1
            print("[Swift] 🎬 startSelectedVideoExport: Triggered first frame (exportFrameSignal=\(exportFrameSignal))")
        }
    }
    
    private func selectFile(mode: FileSelectMode = .all) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        
        switch mode {
        case .model:
            panel.message = String(localized: "dialog_open_panorama_message", defaultValue: "編集するパノラマ画像（JPG, PNG, HEIC）を選択してください")
            panel.prompt = String(localized: "dialog_open_button", defaultValue: "開く")
            panel.allowedContentTypes = [.image, .jpeg, .png, .heic, UTType(filenameExtension: "jpg") ?? .image, .ply, .splat, .spz, .ksplat]
        case .project:
            panel.message = String(localized: "dialog_open_project_message", defaultValue: "開くプロジェクトファイルを選択してください")
            panel.allowedContentTypes = [.json, UTType(filenameExtension: "pstereo") ?? .json, UTType(filenameExtension: "dstereo") ?? .json]
        case .all:
            panel.allowedContentTypes = [.image, .jpeg, .png, .heic, UTType(filenameExtension: "jpg") ?? .image, .ply, .splat, .spz, .ksplat, .json, UTType(filenameExtension: "pstereo") ?? .json, UTType(filenameExtension: "dstereo") ?? .json]
        }
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                processDroppedURL(url, shouldReset: true)
            }
        }
    }
    
    fileprivate func handleUnsavedChanges(before action: PendingProjectAction) {
        if settings.isDirty && settings.isModelLoaded {
            pendingAction = action
            isShowingUnsavedChangesAlert = true
        } else {
            pendingAction = action
            executePendingAction()
        }
    }
    
    fileprivate func executePendingAction() {
        guard let action = pendingAction else { return }
        switch action {
        case .new:
            newProject()
        case .load(let url):
            processDroppedURL(url, shouldReset: true)
        case .selectModel:
            selectFile(mode: .model)
        case .selectProject:
            selectFile(mode: .project)
        case .quit:
            NSApplication.shared.terminate(nil)
        }
        pendingAction = nil
    }
    
    private func relinkPLY() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.message = String(localized: "dialog_relink_panorama_message", defaultValue: "見つからないパノラマ画像ファイルを選択してください")
        panel.prompt = String(localized: "dialog_relink_button", defaultValue: "再リンク")
        panel.allowedContentTypes = [.image, .jpeg, .png, .heic, UTType(filenameExtension: "jpg") ?? .image, .ply, .splat, .spz, .ksplat]
        
        if panel.runModal() == .OK, let url = panel.url {
            processDroppedURL(url, shouldReset: false)
            settings.isDirty = true
        }
    }
    
    fileprivate func resetProjectAndSettingsToDefaults(unloadModel: Bool) {
        // Undo履歴を完全にクリアして古いプロジェクトの操作が誤爆するのを防ぐ
        undoManager?.removeAllActions()
        
        // 1. マウス操作・カメラ視点・モデル変位のリセット
        cameraX = 0.0
        cameraY = 0.0
        cameraZ = 0.0
        cameraTheta = 180.0
        cameraPhi = 90.0
        exportSwingPivot = 0.0
        
        settings.modelOffset = 0.0
        settings.modelOffsetX = 0.0
        settings.modelOffsetY = 0.0
        settings.modelScale = 1.0
        
        // 2. サイドバー表示設定 (Display)
        settings.stereoMode = 4
        settings.displayMode = 7 // 7: 元画像比率 (aspect_original)
        settings.aspectFillMode = 1 // 1: フィル / Fill / 切り抜き
        settings.customAspectWidth = 16.0
        settings.customAspectHeight = 9.0
        settings.depthVisualizationMode = 0
        settings.isShowingTimeline = true
        settings.isShowingInspector = true
        settings.depth = 20.0
        settings.focus = 0.0 // DepthMakerMac互換: フォーカス面 0.0 (最前面接地)
        settings.isCinemaRigMode = false
        settings.rigInteraxial = 64.0
        settings.rigConvergenceDistance = 2.0
        settings.rigFocalLength = 35.0
        settings.stereoPopOutRatio = 0.0
        settings.stereoSafetyLimitEnabled = false
        settings.dfwMode = 0 // 0: オフ
        settings.dfwAmount = 0.03
        settings.fov = 35.0
        settings.roll = 0.0
        settings.isSwapped = false
        settings.isHalfSBS = false
        settings.stereoBorderSize = 5.0
        settings.stereoBorderColor = "#000000FF"
        settings.bgMode = 0
        settings.backgroundColor = "#000000FF"
        settings.backgroundColorBottom = "#333333FF"
        
        // デプス・トーンカーブ ＆ 輪郭保護設定 (Depth & LDI Edge Guard)
        // ※ AI深度モデルエンジン (depthModelEngine) および パレット幅 (useLargeTextMode) は継承して保持
        settings.depthGamma = 1.0
        settings.depthContrast = 0.0
        settings.depthScale = 1.0
        settings.invertDepth = false
        settings.enableEdgeProtection = false
        settings.edgeProtectionMode = 1
        settings.enableAILDIInpainting = false
        settings.edgeSoftness = 0.35
        
        // 3. サイドバーライティング・画像調整設定 (Lighting & Adjustments)
        settings.lightingEnabled = false
        settings.lightAzimuth = 45.0
        settings.lightElevation = 50.0
        settings.lightIntensity = 2.10
        settings.ambientIntensity = 2.20
        settings.shadowContrast = 2.0
        settings.restoreBlackPointEnabled = false
        settings.restoreBlackPoint = 0.0
        settings.brightness = 0.0
        settings.contrast = 0.0
        
        // 4. 周辺拡張 (Outpainting) 設定
        settings.outpaintMode = 0
        settings.outpaintDirection = 0
        settings.outpaintAspectTarget = 0
        settings.outpaintMargin = 0.15
        settings.outpaintCustomWidth = 16.0
        settings.outpaintCustomHeight = 9.0
        settings.outpaintColorizeMonochrome = true
        
        // 5. キーフレーム・ブックマーク状態
        bookmarks = []
        selectedBookmarkId = nil
        selectedBookmarkIds = []
        updatingBookmarkId = nil
        draggedBookmark = nil
        editingBookmarkId = nil
        previewPreselectedBookmarkId = nil
        previewPreselectedBookmarkIds = []
        jumpToBookmark = nil
        lastJumpedBookmarkId = nil
        flashBookmarkId = nil
        
        isSmoothTransition = true
        isPlayContinuously = true
        isLoopSequence = true
        playbackSpeed = 1.0
        
        // 6. モーション・書き出し設定 (Motion & Export)
        exportPreset = "swing"
        exportOrbitAngle = 15.0
        exportOrbitDirection = 1.0
        exportMoveAmount = 1.5
        exportMoveAxis = "horizontal"
        exportRepeats = 1
        exportUseShake = false
        exportShakeSpeed = 5
        exportShakeAmount = 0.30
        
        exportFPS = 30
        exportResolution = "720p"
        customExportVideoLongSide = 1920
        exportDuration = 5.0
        useFrameDrop = false
        exportFrameDrop = 6
        exportSpatialVideo = false
        exportSpatialPhoto = false
        exportPortraitPhoto = false
        exportRGBDPhoto = false
        exportDepthPhoto = false
        imageExportResolution = "2160p"
        customExportImageLongSide = 3840
        
        // 7. パレットUIのアコーディオン開閉状態リセット
        isViewerControlsExpanded = true
        isKeyframeSettingsExpanded = true
        isKeyframeMotionExpanded = true
        isExportSettingsExpanded = true
        isCinemaRigExpanded = false
        
        // 7. 再生・自動保存・Undoフラグ
        hasAutoCapturedInitial = false
        isWaitingForInitialCapture = false
        autoSaveEnabled = false
        wasActuallyInteracted = false
        initialSliderValues = [:]
        
        if isPreviewing {
            previewTimer?.invalidate()
            previewTimer = nil
            isPreviewing = false
        }
        
        // 8. モデルのアンロード処理 (新規プロジェクト時)
        if unloadModel {
            resetViewer()
            settings.isModelLoaded = false
            settings.currentProjectPath = nil
            missingPLYPath = nil
        }
        
        DispatchQueue.main.async {
            self.settings.isDirty = false
            self.undoManager?.removeAllActions()
            self.settings.updateUndoRedoState(from: self.undoManager)
        }
    }
    
    private func newProject() {
        undoManager?.removeAllActions()
        settings.updateUndoRedoState(from: undoManager)
        resetProjectAndSettingsToDefaults(unloadModel: true)
    }
    
    fileprivate func saveProject() {
        if let url = settings.currentProjectURL {
            saveProjectData(to: url)
        } else {
            saveProjectAs()
        }
    }
    
    fileprivate func saveProjectAs() {
        guard let outputPLYURL = outputPLYURL else { return }
        
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [UTType(exportedAs: "com.okano.panorstereo.project"), UTType(exportedAs: "com.okano.depthstereo.project")].compactMap { $0 }
        let baseName = settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? outputPLYURL.deletingPathExtension().lastPathComponent
        savePanel.nameFieldStringValue = baseName + ".pstereo"
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            saveProjectData(to: url)
        }
    }
    
    fileprivate func saveProjectCopy() {
        guard let outputPLYURL = outputPLYURL else { return }
        
        let savePanel = NSSavePanel()
        savePanel.allowedContentTypes = [UTType(exportedAs: "com.okano.panorstereo.project"), UTType(exportedAs: "com.okano.depthstereo.project")].compactMap { $0 }
        let baseName = (settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? outputPLYURL.deletingPathExtension().lastPathComponent) + "_copy"
        savePanel.nameFieldStringValue = baseName + ".pstereo"
        
        if savePanel.runModal() == .OK, let url = savePanel.url {
            saveProjectData(to: url, updateCurrentPath: false)
        }
    }
    
    fileprivate func revertToSaved() {
        if let url = settings.currentProjectURL {
            loadProject(url: url)
        }
    }
    
    private func saveProjectData(to url: URL, updateCurrentPath: Bool = true) {
        guard let outputPLYURL = outputPLYURL else { return }
        
        let projectSettings = ProjectSettings(
            stereoMode: settings.stereoMode,
            focus: settings.focus,
            depth: settings.depth,
            roll: settings.roll,
            bgMode: settings.bgMode,
            backgroundColor: settings.backgroundColor,
            backgroundColorBottom: settings.backgroundColorBottom,
            displayMode: settings.displayMode,
            aspectFillMode: settings.aspectFillMode,
            stereoBorderSize: settings.stereoBorderSize,
            stereoBorderColor: settings.stereoBorderColor,
            stereoSafetyLimitEnabled: settings.stereoSafetyLimitEnabled,
            dfwMode: settings.dfwMode,
            dfwAmount: settings.dfwAmount,
            stereoPopOutRatio: settings.stereoPopOutRatio,
            isCinemaRigMode: settings.isCinemaRigMode,
            rigInteraxial: settings.rigInteraxial,
            rigConvergenceDistance: settings.rigConvergenceDistance,
            rigFocalLength: settings.rigFocalLength,
            fov: settings.fov,
            isSwapped: settings.isSwapped,
            modelOffset: settings.modelOffset,
            modelOffsetX: settings.modelOffsetX,
            modelOffsetY: settings.modelOffsetY,
            modelScale: settings.modelScale,
            lightingEnabled: settings.lightingEnabled,
            lightAzimuth: settings.lightAzimuth,
            lightElevation: settings.lightElevation,
            lightIntensity: settings.lightIntensity,
            depthGamma: settings.depthGamma,
            depthContrast: settings.depthContrast,
            depthScale: settings.depthScale,
            invertDepth: settings.invertDepth,
            enableEdgeProtection: settings.enableEdgeProtection,
            edgeProtectionMode: settings.edgeProtectionMode,
            enableAILDIInpainting: settings.enableAILDIInpainting,
            edgeSoftness: settings.edgeSoftness,
            panoramaDistance: settings.panoramaDistance,
            panoramaViewMode: settings.panoramaViewMode,
            panoramaProjection: settings.panoramaProjection
        )
        
        let depthPayload = DepthAnythingRunner.shared.projectDepthPayload(for: outputPLYURL)

        let data = ProjectData(
            plyPath: outputPLYURL.path,
            bookmarks: bookmarks,
            settings: projectSettings,
            exportPreset: exportPreset,
            exportDuration: exportDuration,
            exportRepeats: exportRepeats,
            isSmoothTransition: isSmoothTransition,
            isPlayContinuously: isPlayContinuously,
            isLoopSequence: isLoopSequence,
            exportFrameDrop: exportFrameDrop,
            useFrameDrop: useFrameDrop,
            depthMapData: depthPayload?.pngData,
            depthSourceType: depthPayload?.sourceType
        )
        
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let jsonData = try encoder.encode(data)
            try jsonData.write(to: url)
            
            if updateCurrentPath {
                settings.currentProjectPath = url.path
                settings.isDirty = false
            }
        } catch {
            errorMessage = "Failed to save project: \(error.localizedDescription)"
        }
    }
    
    private func loadProject(url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let project = try decoder.decode(ProjectData.self, from: data)
            
            stopPreview(resetProgress: true)
            resetViewer()
            undoManager?.removeAllActions()
            missingPLYPath = nil
            settings.isModelFileMissing = false
            
            // Restore settings (Single Source of Truth)
            project.settings.applyToAppSettings(settings)
            
            exportPreset = project.exportPreset
            exportDuration = project.exportDuration
            exportRepeats = project.exportRepeats
            isSmoothTransition = project.isSmoothTransition
            isPlayContinuously = project.isPlayContinuously
            isLoopSequence = project.isLoopSequence
            exportFrameDrop = project.exportFrameDrop
            useFrameDrop = project.useFrameDrop
            
            // Restore bookmarks & apply first keyframe state immediately
            bookmarks = project.bookmarks
            if let first = project.bookmarks.first {
                selectedBookmarkId = first.id
                selectedBookmarkIds = [first.id]
                applyBookmarkToState(first, updateExportPreset: false)
                self.selectBookmark(first, forceSingle: true)
            } else {
                selectedBookmarkId = nil
                selectedBookmarkIds = []
                exportSwingPivot = 0.0
            }
            
            // Restore PLY if path is valid
            if let path = project.plyPath {
                let plyURL = URL(fileURLWithPath: path)
                let filename = plyURL.lastPathComponent
                if let savedDepthData = project.depthMapData {
                    DepthAnythingRunner.shared.prepareRestoredProjectDepth(
                        pngData: savedDepthData,
                        sourceTypeRaw: project.depthSourceType,
                        imageFileName: filename
                    )
                } else {
                    DepthAnythingRunner.shared.clearRestoredProjectDepth()
                }

                if FileManager.default.fileExists(atPath: plyURL.path) {
                    processDroppedURL(plyURL, shouldReset: false)
                } else {
                    // プロジェクトファイルと同じディレクトリに同じ名前のファイルがあるか確認
                    let alternatePLYURL = url.deletingLastPathComponent().appendingPathComponent(filename)
                    if FileManager.default.fileExists(atPath: alternatePLYURL.path) {
                        processDroppedURL(alternatePLYURL, shouldReset: false)
                    } else {
                        missingPLYPath = path
                        settings.isModelFileMissing = true
                    }
                }
            }
            
            // Ensure model loaded state is true after restoration
            settings.isModelLoaded = true
            settings.currentProjectPath = url.path
            DispatchQueue.main.async {
                self.settings.isDirty = false
                self.undoManager?.removeAllActions()
                self.settings.updateUndoRedoState(from: self.undoManager)
            }
            hasAutoCapturedInitial = false
            autoSaveEnabled = false
        } catch {
            print("[Swift] ERROR: Failed to load project at \(url.path): \(error)")
            errorMessage = "Failed to load project: \(error.localizedDescription)"
        }
    }
    
    fileprivate func processDroppedURL(_ url: URL, shouldReset: Bool = true) {
        let ext = url.pathExtension.lowercased()
        let is3DGS = ["ply", "splat", "spz", "ksplat"].contains(ext)
        let isImage = ["png", "jpg", "jpeg", "heic", "heif", "tif", "tiff", "webp", "bmp"].contains(ext)
        let isProject = ext == "pstereo" || ext == "dstereo" || ext == "json"
        
        DispatchQueue.main.async {
            if isProject {
                self.loadProject(url: url)
            } else if is3DGS || isImage {
                // DepthStereo: 2D画像または3DGSファイルをダイレクトにMetal立体視ビューアーへ読み込む
                if shouldReset {
                    DepthAnythingRunner.shared.clearRestoredProjectDepth()
                }
                self.undoManager?.removeAllActions()
                self.settings.updateUndoRedoState(from: self.undoManager)
                self.settings.isModelLoading = true
                self.outputPLYURL = url
                self.missingPLYPath = nil
                self.settings.isModelFileMissing = false
                self.isShowingPLYPreview = true
                self.settings.isModelLoaded = true
                if shouldReset {
                    self.resetProjectAndSettingsToDefaults(unloadModel: false)
                }
                if isImage && shouldReset {
                    self.matchDisplayAspectToImage(url: url)
                }
                self.undoManager?.removeAllActions()
                self.settings.updateUndoRedoState(from: self.undoManager)
                // 新しいシーンを表示する際、設定に応じてAIモデルを確実に解放
                self.runner.releaseModelsIfConfigured()
            }
        }
    }

    /// 読み込んだ2D画像の縦横比（EXIF Orientation反映後）に合わせてビューアーのアスペクト比設定を自動フィットさせる
    private func matchDisplayAspectToImage(url: URL) {
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any],
              let rawW = props[kCGImagePropertyPixelWidth] as? Int,
              let rawH = props[kCGImagePropertyPixelHeight] as? Int,
              rawW > 0, rawH > 0 else {
            return
        }
        let orientation = (props[kCGImagePropertyOrientation] as? Int) ?? 1
        let isTransposed = (5...8).contains(orientation)
        let w = Double(isTransposed ? rawH : rawW)
        let h = Double(isTransposed ? rawW : rawH)
        let aspect = w / h

        // 元画像の解像度を保持
        settings.originalImageWidth = w
        settings.originalImageHeight = h
        settings.customAspectWidth = w
        settings.customAspectHeight = h

        let isPanorama = (aspect >= 1.7 && aspect <= 2.3)
        if isPanorama {
            // Gururin 方式: 360° Equirectangular パノラマ画像を検出
            // 1. ビューアー表示を画面全体フィットに切り替え（球体内側からの見回し）
            settings.displayMode = 0
            // 2. 全天球パノラマモードを自動有効化
            settings.panoramaViewMode = 1
            settings.panoramaFov = 75.0
            settings.fov = 75.0
            settings.panoramaDistance = 0.0
            settings.panoramaProjection = 0
            // 3. 360° パノラマ専用深度モデル (DAP) を自動最優先選択
            settings.depthModelEngine = DepthAnythingRunner.DepthEngine.dapPanorama.rawValue
            // 4. デフォルト動画プリセットをパノラマ360°水平回転に設定 (Gururin互換)
            exportPreset = "pano_orbit_h"
        } else {
            // 通常 2D 画像: 元画像比率
            settings.displayMode = 7
            settings.panoramaViewMode = 0
            if settings.depthModelEngine == DepthAnythingRunner.DepthEngine.dapPanorama.rawValue {
                settings.depthModelEngine = DepthAnythingRunner.DepthEngine.depthPro.rawValue
            }
        }
    }
    
}


// MARK: - Camera Guide Grid
struct CameraGuideGrid: View {
    var body: some View {
        GeometryReader { geo in
            Path { path in
                let columns = 12
                let rows = 12
                
                // Vertical lines
                for i in 1..<columns {
                    let x = geo.size.width * CGFloat(i) / CGFloat(columns)
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: geo.size.height))
                }
                
                // Horizontal lines
                for i in 1..<rows {
                    let y = geo.size.height * CGFloat(i) / CGFloat(rows)
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
            }
            .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
        }
        .allowsHitTesting(false)
    }
}

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    @ViewBuilder
    func applySheetModifiers(parent: ContentView) -> some View {
        self
            .background(
                Color.clear
                    .frame(width: 0, height: 0)
                    .sheet(isPresented: parent.$isShowingVideoExportSheet) {
                        VideoExportSheet(
                            exporter: parent.videoExporter,
                            exportFrameSignal: parent.$exportFrameSignal,
                            exportProgress: parent.$exportProgress,
                            exportPreset: parent.$exportPreset
                        )
                    }
            )
            .background(
                Color.clear
                    .frame(width: 0, height: 0)
                    .sheet(isPresented: parent.$isShowingUpdateSheet) {
                        UpdateNotificationSheet()
                    }
            )
    }
    
    @ViewBuilder
    func applyNotificationModifiers(parent: ContentView) -> some View {
        self

            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveImage"))) { _ in parent.saveImageSignal += 1 }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveDepthMap"))) { _ in parent.exportDepthMap(asRGBD: false) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveRGBDImage"))) { _ in parent.exportDepthMap(asRGBD: true) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveViewpointDepth"))) { _ in parent.saveViewpointDepth(asRGBD: false) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("SaveViewpointRGBD"))) { _ in parent.saveViewpointDepth(asRGBD: true) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerExport"))) { _ in parent.startVideoExport() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerExportSelected"))) { _ in parent.startSelectedVideoExport() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ResetRoll"))) { _ in parent.settings.roll = 0 }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerZoomIn"))) { _ in
                let currentMag = 50.0 / max(0.1, parent.settings.fov)
                let newMag = min(10.0, currentMag * 1.1)
                parent.settings.fov = 50.0 / max(0.1, newMag)
                parent.syncSelectedKeyframeFromGlobalSettings()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerZoomOut"))) { _ in
                let currentMag = 50.0 / max(0.1, parent.settings.fov)
                let newMag = max(0.8, currentMag / 1.1)
                parent.settings.fov = 50.0 / max(0.1, newMag)
                parent.syncSelectedKeyframeFromGlobalSettings()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ToggleFullScreen"))) { _ in
                parent.toggleFullScreen()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSWindow.didEnterFullScreenNotification)) { _ in
                // システム側で全画面になったことを検知して UI を同期
                withAnimation(.easeInOut(duration: 0.3)) {
                    parent.wasInspectorShowingBeforeFullScreen = parent.settings.isShowingInspector
                    parent.isFullScreenPreview = true
                    parent.settings.isShowingInspector = false
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSWindow.didExitFullScreenNotification)) { _ in
                // 全画面が解除されたことを検知して UI を復元
                withAnimation(.easeInOut(duration: 0.3)) {
                    parent.isFullScreenPreview = false
                    parent.settings.isShowingInspector = parent.wasInspectorShowingBeforeFullScreen
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerPreview"))) { _ in parent.togglePreview() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerPreviewSelected"))) { _ in
                parent.previewSelectedKeyframe()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerStopPreview"))) { _ in parent.stopPreview() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateAll"))) { _ in parent.expandAllSections() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("CollapseAll"))) { _ in parent.collapseAllSections() }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateViewer"))) { _ in parent.navigateToTab(0) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateKeyframe"))) { _ in parent.navigateToTab(1) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateVideo"))) { _ in parent.navigateToTab(2) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("NavigateImage"))) { _ in parent.navigateToTab(3) }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("AddKeyframe"))) { _ in
                if parent.isShowingPLYPreview {
                    parent.exportPrepareSignal += 1
                    parent.captureBookmarkSignal += 1
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerUpdateKeyframe"))) { _ in
                if parent.isShowingPLYPreview, let selectedId = parent.selectedBookmarkId {
                    parent.updatingBookmarkId = selectedId
                    parent.exportPrepareSignal += 1
                    parent.captureBookmarkSignal += 1
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerDuplicateKeyframe"))) { _ in
                if let selectedId = parent.selectedBookmarkId {
                    parent.duplicateBookmark(id: selectedId)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerPrevKeyframe"))) { _ in
                parent.selectPreviousBookmark()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerNextKeyframe"))) { _ in
                parent.selectNextBookmark()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerIncreaseDuration"))) { _ in
                if let selectedId = parent.selectedBookmarkId,
                   let idx = parent.bookmarks.firstIndex(where: { $0.id == selectedId }) {
                    let snapshot = parent.bookmarks
                    let oldDuration = parent.bookmarks[idx].duration
                    let newDuration = min(oldDuration + 0.5, 10.0)
                    if oldDuration != newDuration {
                        parent.bookmarks[idx].duration = newDuration
                        if parent.editingBookmarkId?.id == selectedId {
                            parent.tempDuration = newDuration
                            parent.tempDurationString = String(format: "%.1f", newDuration)
                        }
                        parent.undoManager?.registerUndo(withTarget: parent.undoManager!) { _ in
                            NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerDecreaseDuration"))) { _ in
                if let selectedId = parent.selectedBookmarkId,
                   let idx = parent.bookmarks.firstIndex(where: { $0.id == selectedId }) {
                    let snapshot = parent.bookmarks
                    let oldDuration = parent.bookmarks[idx].duration
                    let newDuration = max(oldDuration - 0.5, 0.1)
                    if oldDuration != newDuration {
                        parent.bookmarks[idx].duration = newDuration
                        if parent.editingBookmarkId?.id == selectedId {
                            parent.tempDuration = newDuration
                            parent.tempDurationString = String(format: "%.1f", newDuration)
                        }
                        parent.undoManager?.registerUndo(withTarget: parent.undoManager!) { _ in
                            NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerIncreaseWait"))) { _ in
                if let selectedId = parent.selectedBookmarkId,
                   let idx = parent.bookmarks.firstIndex(where: { $0.id == selectedId }) {
                    let snapshot = parent.bookmarks
                    let oldWait = parent.bookmarks[idx].waitTime
                    let newWait = min(oldWait + 0.5, 10.0)
                    if oldWait != newWait {
                        parent.bookmarks[idx].waitTime = newWait
                        if parent.editingBookmarkId?.id == selectedId {
                            parent.tempWaitTime = newWait
                            parent.tempWaitTimeString = String(format: "%.1f", newWait)
                        }
                        parent.undoManager?.registerUndo(withTarget: parent.undoManager!) { _ in
                            NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerDecreaseWait"))) { _ in
                if let selectedId = parent.selectedBookmarkId,
                   let idx = parent.bookmarks.firstIndex(where: { $0.id == selectedId }) {
                    let snapshot = parent.bookmarks
                    let oldWait = parent.bookmarks[idx].waitTime
                    let newWait = max(oldWait - 0.5, 0.0)
                    if oldWait != newWait {
                        parent.bookmarks[idx].waitTime = newWait
                        if parent.editingBookmarkId?.id == selectedId {
                            parent.tempWaitTime = newWait
                            parent.tempWaitTimeString = String(format: "%.1f", newWait)
                        }
                        parent.undoManager?.registerUndo(withTarget: parent.undoManager!) { _ in
                            NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerCopyTiming"))) { _ in
                if let selectedId = parent.selectedBookmarkId,
                   let bookmark = parent.bookmarks.first(where: { $0.id == selectedId }) {
                    parent.copiedBookmarkTiming = (duration: bookmark.duration, waitTime: bookmark.waitTime)
                    parent.triggerKeyframeFlash(id: selectedId)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerPasteTiming"))) { _ in
                guard let timing = parent.copiedBookmarkTiming else { return }
                let targetIds = parent.selectedBookmarkIds.isEmpty ? 
                    (parent.selectedBookmarkId != nil ? [parent.selectedBookmarkId!] : []) : 
                    Array(parent.selectedBookmarkIds)
                
                guard !targetIds.isEmpty else { return }
                
                let snapshot = parent.bookmarks
                var newBookmarks = parent.bookmarks
                var changed = false
                
                for id in targetIds {
                    if let idx = newBookmarks.firstIndex(where: { $0.id == id }) {
                        if newBookmarks[idx].duration != timing.duration || newBookmarks[idx].waitTime != timing.waitTime {
                            newBookmarks[idx].duration = timing.duration
                            newBookmarks[idx].waitTime = timing.waitTime
                            changed = true
                            
                            if parent.editingBookmarkId?.id == id {
                                parent.tempDuration = timing.duration
                                parent.tempDurationString = String(format: "%.1f", timing.duration)
                                parent.tempWaitTime = timing.waitTime
                                parent.tempWaitTimeString = String(format: "%.1f", timing.waitTime)
                            }
                        }
                    }
                }
                
                if changed {
                    parent.bookmarks = newBookmarks
                    parent.undoManager?.registerUndo(withTarget: parent.undoManager!) { _ in
                        NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                    }
                    
                    for id in targetIds {
                        parent.triggerKeyframeFlash(id: id)
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerQuitCheck"))) { _ in
                parent.handleUnsavedChanges(before: .quit)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("ReleaseAIModelsRequested"))) { _ in
                parent.runner.releaseAllModels()
            }
            .onAppear {
                if !parent.hasInitializedOnLaunch {
                    parent.hasInitializedOnLaunch = true
                    if !parent.settings.isModelLoaded && parent.outputPLYURL == nil {
                        parent.resetProjectAndSettingsToDefaults(unloadModel: true)
                    }
                }
                if parent.updateManager.updateAvailable {
                    parent.isShowingUpdateSheet = true
                }
                parent.updateManager.checkForUpdates()
            }
            .onChange(of: parent.updateManager.updateAvailable) { _, newValue in
                if newValue {
                    parent.isShowingUpdateSheet = true
                }
            }
            .alert(String(localized: "update_check_error_title", defaultValue: "アップデート確認エラー"), isPresented: Binding(
                get: { parent.updateManager.errorMessage != nil },
                set: { if !$0 { parent.updateManager.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                if let error = parent.updateManager.errorMessage {
                    Text(error)
                }
            }
            .alert(String(localized: "update_already_latest", defaultValue: "お使いの DepthStereo は最新です"), isPresented: Binding(
                get: { parent.updateManager.isUpToDateAlert },
                set: { parent.updateManager.isUpToDateAlert = $0 }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Version \(parent.updateManager.currentVersion)")
            }
    }
    
    @ViewBuilder
    func applyProjectChangeModifiers(parent: ContentView) -> some View {
        self
            .onOpenURL { url in
                parent.handleUnsavedChanges(before: .load(url))
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerLoadProject"))) { _ in
                parent.handleUnsavedChanges(before: .selectProject)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerOpen"))) { _ in
                parent.handleUnsavedChanges(before: .selectModel)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerNewProject"))) { _ in
                parent.handleUnsavedChanges(before: .new)
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerSaveProject"))) { _ in
                parent.saveProject()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerSaveProjectAs"))) { _ in
                parent.saveProjectAs()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerSaveProjectCopy"))) { _ in
                parent.saveProjectCopy()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("TriggerRevertProject"))) { _ in
                parent.revertToSaved()
            }
            .confirmationDialog(
                String(localized: "unsaved_changes_title"),
                isPresented: parent.$isShowingUnsavedChangesAlert,
                titleVisibility: .visible
            ) {
                Button("save_button") {
                    parent.saveProject()
                    parent.executePendingAction()
                }
                Button("discard_button", role: .destructive) {
                    parent.settings.isDirty = false
                    parent.executePendingAction()
                }
                Button("cancel_button", role: .cancel) {
                    parent.pendingAction = nil
                }
            } message: {
                Text("unsaved_changes_message")
            }
    }
    
    @ViewBuilder
    func applyDirtyCheckModifiers(parent: ContentView) -> some View {
        self
            .applyCameraDirtyCheck(parent: parent)
            .applyVisualDirtyCheck(parent: parent)
            .applySequenceDirtyCheck(parent: parent)
    }
    
    @ViewBuilder
    private func applyCameraDirtyCheck(parent: ContentView) -> some View {
        self
            .onChange(of: parent.settings.stereoPopOutRatio) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.focus) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.depth) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.roll) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.displayMode) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.aspectFillMode) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.stereoMode) { _, _ in parent.settings.isDirty = true }
    }
    
    @ViewBuilder
    private func applyVisualDirtyCheck(parent: ContentView) -> some View {
        self
            .onChange(of: parent.settings.lightingEnabled) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.lightAzimuth) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.lightElevation) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.lightIntensity) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.ambientIntensity) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.shadowContrast) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.brightness) { _, _ in parent.settings.isDirty = true }
            .onChange(of: parent.settings.contrast) { _, _ in parent.settings.isDirty = true }
    }
    
    @ViewBuilder
    private func applySequenceDirtyCheck(parent: ContentView) -> some View {
        self
            .onChange(of: parent.outputPLYURL) { _, _ in
                parent.settings.isModelLoaded = parent.outputPLYURL != nil
            }
    }
}

extension ContentView {
    /// キーフレームの全表示パラメータ（ViewParams）・モーション設定・ジャンプ信号を単一経路で状態へ同期する（Single Source of Truth）
    fileprivate func applyBookmarkToState(_ bookmark: Bookmark, updateExportPreset: Bool = true) {
        settings.viewParams = bookmark.viewParams
        
        if updateExportPreset && !isPreviewing && !isExportingVideo {
            exportPreset = bookmark.videoPreset
        }
        exportOrbitAngle = bookmark.orbitAngle
        exportOrbitDirection = Double(bookmark.orbitDirection)
        exportMoveAmount = bookmark.moveAmount
        exportMoveAxis = bookmark.moveAxis
        exportSwingPivot = bookmark.swingPivot
        exportShakeSpeed = bookmark.shakeSpeed
        exportUseShake = bookmark.useCameraShake
        exportShakeAmount = bookmark.shakeAmount
        
        jumpToBookmark = bookmark
        lastJumpedBookmarkId = bookmark.id
        
        #if DEBUG
        assert(settings.viewParams == bookmark.viewParams, "[KeyframeSync] ViewParams mismatch after applyBookmarkToState")
        #endif
    }

    private func applyBookmarkChange(_ newBookmarks: [Bookmark], registerUndo: Bool = true) {
        if registerUndo && !bookmarks.isEmpty {
            let oldBookmarks = bookmarks
            undoManager?.registerUndo(withTarget: undoManager!) { _ in
                NotificationCenter.default.post(name: .undoApplyBookmarks, object: oldBookmarks)
            }
        }
        
        // Mark as dirty directly instead of using onChange to avoid recursion
        settings.isDirty = true
        
        DispatchQueue.main.async {
            withAnimation {
                self.bookmarks = newBookmarks
            }
            
            // Safety check: Ensure something is selected if bookmarks exist
            if !newBookmarks.isEmpty {
                if self.selectedBookmarkId == nil || !newBookmarks.contains(where: { $0.id == self.selectedBookmarkId }) {
                    let fallback = newBookmarks.last!
                    self.selectedBookmarkId = fallback.id
                    self.selectedBookmarkIds = [fallback.id]
                }
            } else {
                self.selectedBookmarkId = nil
                self.selectedBookmarkIds = []
            }
            
            if let id = self.selectedBookmarkId, let bookmark = newBookmarks.first(where: { $0.id == id }) {
                self.applyBookmarkToState(bookmark, updateExportPreset: true)
            }
        }
    }

    private func handleBookmarkDragChanged(value: DragGesture.Value, bookmark: Bookmark, index: Int) {
        if draggedBookmark == nil {
            draggedBookmark = bookmark
            initialDraggingIndex = index
            hoverIndex = index
            bookmarksSnapshotBeforeDrag = bookmarks
            print("[Drag] Started dragging bookmark \(bookmark.id) at index \(index)")
        }
        
        guard let draggingIndex = initialDraggingIndex else { return }
        
        // Directly update the offset to follow the cursor
        dragOffset = value.translation
        
        let itemWidth: CGFloat = 80 + 12
        let translationX = value.translation.width
        
        // Determine target hover index based on horizontal translation
        let offsetIndices = Int(round(translationX / itemWidth))
        let targetIndex = max(0, min(bookmarks.count - 1, draggingIndex + offsetIndices))
        
        if hoverIndex != targetIndex {
            withAnimation(.snappy(duration: 0.2)) {
                hoverIndex = targetIndex
            }
            print("[Drag] Hover index updated to \(targetIndex)")
        }
    }

    private func handleBookmarkDragEnded() {
        print("[Drag] Ended")
        
        if draggedBookmark != nil,
           let draggingIndex = initialDraggingIndex,
           let targetIndex = hoverIndex,
           draggingIndex != targetIndex {
            
            var newBookmarks = bookmarks
            newBookmarks.move(fromOffsets: IndexSet(integer: draggingIndex), toOffset: targetIndex > draggingIndex ? targetIndex + 1 : targetIndex)
            
            // Apply the changes (this handles undo registration as well)
            applyBookmarkChange(newBookmarks)
            print("[Drag] Applied reordering from \(draggingIndex) to \(targetIndex)")
        }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            dragOffset = .zero
            draggedBookmark = nil
            initialDraggingIndex = nil
            hoverIndex = nil
            bookmarksSnapshotBeforeDrag = nil
        }
    }

    private func addBookmark(_ bookmark: Bookmark, after index: Int? = nil, registerUndo: Bool = true) {
        var newBookmarks = bookmarks
        if let idx = index {
            newBookmarks.insert(bookmark, at: idx + 1)
        } else {
            newBookmarks.append(bookmark)
        }
        let canRegisterUndo = registerUndo && !bookmarks.isEmpty
        applyBookmarkChange(newBookmarks, registerUndo: canRegisterUndo)
    }

    fileprivate func duplicateBookmark(id: UUID) {
        if let idx = bookmarks.firstIndex(where: { $0.id == id }) {
            let newBookmark = bookmarks[idx].duplicated()
            addBookmark(newBookmark, after: idx)
            
            // Select the newly created bookmark
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.selectBookmark(newBookmark)
            }
        }
    }

    fileprivate func selectPreviousBookmark() {
        guard !bookmarks.isEmpty else { return }
        if let currentId = selectedBookmarkId,
           let currentIdx = bookmarks.firstIndex(where: { $0.id == currentId }) {
            let prevIdx = currentIdx - 1
            if prevIdx >= 0 {
                selectBookmark(bookmarks[prevIdx], forceSingle: true)
            }
        } else {
            selectBookmark(bookmarks[0], forceSingle: true)
        }
    }

    fileprivate func selectNextBookmark() {
        guard !bookmarks.isEmpty else { return }
        if let currentId = selectedBookmarkId,
           let currentIdx = bookmarks.firstIndex(where: { $0.id == currentId }) {
            let nextIdx = currentIdx + 1
            if nextIdx < bookmarks.count {
                selectBookmark(bookmarks[nextIdx], forceSingle: true)
            }
        } else {
            selectBookmark(bookmarks[0], forceSingle: true)
        }
    }

    private func selectBookmark(_ bookmark: Bookmark, forceSingle: Bool = false) {
        // 1. まず「同期的（即時）」にフォーカスを解除する
        // これにより、キーフレーム切り替え（値の同期）の「前」に入力中の値が安全に確定・適用されます
        NSApp.keyWindow?.makeFirstResponder(nil)

        // 2. フォーカス解除に伴う状態の適用（apply等）が完了した「後」で、非同期にキーフレームを切り替える
        DispatchQueue.main.async {
            let modifiers = forceSingle ? [] : NSEvent.modifierFlags
            let isShift = modifiers.contains(.shift)
            let isCmd = modifiers.contains(.command)

            if isShift, let primaryId = self.selectedBookmarkId, let startIdx = self.bookmarks.firstIndex(where: { $0.id == primaryId }), let endIdx = self.bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                // Range selection
                let range = startIdx < endIdx ? startIdx...endIdx : endIdx...startIdx
                let ids = self.bookmarks[range].map { $0.id }
                self.selectedBookmarkIds = Set(ids)
                self.selectedBookmarkId = bookmark.id
            } else if isCmd {
                // Toggle selection
                if self.selectedBookmarkIds.contains(bookmark.id) {
                    // Only allow removal if there are other bookmarks selected
                    if self.selectedBookmarkIds.count > 1 {
                        self.selectedBookmarkIds.remove(bookmark.id)
                        if self.selectedBookmarkId == bookmark.id {
                            self.selectedBookmarkId = self.selectedBookmarkIds.first
                        }
                    }
                } else {
                    self.selectedBookmarkIds.insert(bookmark.id)
                    self.selectedBookmarkId = bookmark.id
                }
            } else {
                // Single selection
                self.selectedBookmarkId = bookmark.id
                self.selectedBookmarkIds = [bookmark.id]
            }
            
            // Sync Inspector Settings & Renderer Jump (from the primary selected bookmark)
            guard let primary = self.bookmarks.first(where: { $0.id == self.selectedBookmarkId }) else { return }
            self.applyBookmarkToState(primary, updateExportPreset: true)
        }
    }

    private func updateBookmark(id: UUID, with content: Bookmark) {
        if let idx = bookmarks.firstIndex(where: { $0.id == id }) {
            var updated = bookmarks[idx]
            updated.applyVisualContent(from: content)
            
            var newBookmarks = bookmarks
            newBookmarks[idx] = updated
            applyBookmarkChange(newBookmarks)
        }
    }
    
    fileprivate func triggerKeyframeFlash(id: UUID) {
        withAnimation(.easeOut(duration: 0.1)) {
            flashBookmarkId = id
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation {
                if flashBookmarkId == id {
                    flashBookmarkId = nil
                }
            }
        }
    }
    
    fileprivate func syncSelectedKeyframeFromGlobalSettings() {
        guard let id = selectedBookmarkId, let idx = bookmarks.firstIndex(where: { $0.id == id }) else { return }
        bookmarks[idx].viewParams = settings.viewParams
        bookmarks[idx].swingPivot = exportSwingPivot
        
        #if DEBUG
        assert(bookmarks[idx].viewParams == settings.viewParams, "[KeyframeSync] ViewParams mismatch after syncSelectedKeyframeFromGlobalSettings")
        #endif
        
        triggerKeyframeFlash(id: id)
        settings.isDirty = true
    }

    /// 「20:80 黄金比」インテリジェント・オートデプスバジェット（Focus と Depth の同時最適化）
    fileprivate func applyGoldenRatioAutoBudget() {
        startSliderUndo(for: "focus", value: settings.focus)
        startSliderUndo(for: "depth", value: settings.depth)
        isAutoDepthBudgetActive = true
        autoDepthBudgetSignal += 1
        
        let currentSignal = autoDepthBudgetSignal
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if isAutoDepthBudgetActive && autoDepthBudgetSignal == currentSignal {
                isAutoDepthBudgetActive = false
            }
        }
    }

    /// 「自動ステレオウィンドウ調整」実行
    fileprivate func applyCenterAutoFocus() {
        startSliderUndo(for: "focus", value: settings.focus)
        
        isAutofocusActive = true
        autofocusSignal += 1
        
        let currentSignal = autofocusSignal
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            if isAutofocusActive && autofocusSignal == currentSignal {
                isAutofocusActive = false
            }
        }
        
        syncSelectedKeyframeFromGlobalSettings()
    }

    /// 案件4: Bercovitz（ベルコヴィッツ）方程式に基づく最適基線長・収束距離の自動算出
    fileprivate func applyBercovitzAutoRig() {
        startSliderUndo(for: "rigInteraxial", value: settings.rigInteraxial)
        startSliderUndo(for: "depth", value: settings.depth)
        settings.isCinemaRigMode = true
        autoBercovitzSignal += 1
        syncSelectedKeyframeFromGlobalSettings()
    }

    /// 案件4: ゼロ視差面（Convergence）を中央被写体の実深度に合致
    fileprivate func matchRigConvergenceToSubject() {
        startSliderUndo(for: "rigConvergenceDistance", value: settings.rigConvergenceDistance)
        matchSubjectSignal += 1
        syncSelectedKeyframeFromGlobalSettings()
    }

    private var bookmarkTimelineView: some View {
        HStack(spacing: 0) {
            // Total Duration Badge
            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: "%.1f", totalSequenceDuration) + "s")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .foregroundColor(.blue)
                Text("video_total_length")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)
            .padding(.trailing, 12)

            // Add Bookmark Button
            Button(action: { exportPrepareSignal += 1; captureBookmarkSignal += 1 }) {
                VStack(spacing: 4) {
                    Image(systemName: "plus.app.fill")
                        .font(.system(size: 22))
                    Text("video_bookmark_add")
                        .font(.system(size: 9, weight: .bold))
                }
                .foregroundStyle(Color.brightPurple)
                .frame(width: 80, height: 60)
                .background(Color.brightPurple.opacity(0.15))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.brightPurple.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .help(String(localized: "video_bookmark_add") + " (⌘K)")
            .padding(.trailing, 12)
            
            // Subtle Divider
            Rectangle()
                .fill(Color.white.opacity(0.15))
                .frame(width: 1, height: 40)
                .padding(.trailing, 12)
            
            ScrollViewReader { proxy in
                HStack(spacing: 8) {
                    // Left Scroll Button
                    if !bookmarks.isEmpty {
                        Button(action: {
                            if let firstId = bookmarks.first?.id {
                                withAnimation(.spring()) {
                                    proxy.scrollTo(firstId, anchor: .leading)
                                }
                            }
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 24, height: 60)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .foregroundColor(.white.opacity(0.5))
                        .help("Scroll to start")
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(Array(bookmarks.enumerated()), id: \.element.id) { index, bookmark in
                                let isDragging = draggedBookmark?.id == bookmark.id
                                
                                // Calculate displacement for non-dragged items to make space
                                let xOffset: CGFloat = {
                                    guard draggedBookmark != nil,
                                          let draggingIndex = initialDraggingIndex,
                                          let hover = hoverIndex else {
                                        return 0
                                    }
                                    
                                    if isDragging {
                                        return 0
                                    }
                                    
                                    let itemWidth: CGFloat = 80 + 12
                                    if draggingIndex < hover {
                                        if index > draggingIndex && index <= hover {
                                            return -itemWidth
                                        }
                                    } else if draggingIndex > hover {
                                        if index >= hover && index < draggingIndex {
                                            return itemWidth
                                        }
                                    }
                                    return 0
                                }()
                                
                                BookmarkCell(
                                    bookmark: bookmark,
                                    bookmarks: $bookmarks,
                                    editingBookmarkId: $editingBookmarkId,
                                    tempDuration: $tempDuration,
                                    tempDurationString: $tempDurationString,
                                    tempWaitTime: $tempWaitTime,
                                    tempWaitTimeString: $tempWaitTimeString,
                                    onSelect: { b in
                                        selectBookmark(b)
                                    },
                                    isSelected: selectedBookmarkIds.contains(bookmark.id),
                                    flashBookmarkId: flashBookmarkId,
                                    onApplyChange: { applyBookmarkChange($0) }
                                )
                                .id(bookmark.id)
                                .scaleEffect(isDragging ? 1.08 : 1.0)
                                .shadow(color: isDragging ? .black.opacity(0.35) : .clear, radius: isDragging ? 8 : 0, x: 0, y: isDragging ? 6 : 0)
                                .opacity(isDragging ? 0.85 : 1.0)
                                .offset(
                                    x: isDragging ? dragOffset.width : xOffset,
                                    y: isDragging ? dragOffset.height : 0
                                )
                                .zIndex(isDragging ? 100 : 0)
                                .simultaneousGesture(
                                    DragGesture(minimumDistance: 5)
                                        .onChanged { value in
                                            handleBookmarkDragChanged(value: value, bookmark: bookmark, index: index)
                                        }
                                        .onEnded { _ in
                                            handleBookmarkDragEnded()
                                        }
                                )
                                .contentShape(Rectangle())
                            }
                            
                            if !bookmarks.isEmpty {
                                Button(action: { 
                                    applyBookmarkChange([])
                                    selectedBookmarkId = nil
                                }) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "trash.fill")
                                            .font(.system(size: 14))
                                        Text("Clear")
                                            .font(.system(size: 8, weight: .bold))
                                    }
                                }
                                .frame(width: 50, height: 60)
                                .foregroundColor(.red.opacity(0.8))
                                .background(Color.red.opacity(0.05))
                                .cornerRadius(8)
                                .buttonStyle(.plain)
                                .padding(.leading, 8)
                                .id("clear_btn")
                            }
                        }
                        .padding(.trailing, 100) // Extra space at end
                        .fixedSize(horizontal: true, vertical: false) // CRITICAL: Prevent compression
                    }
                    .scrollClipDisabled(true) // Allow dragged cell to render outside ScrollView bounds
                .onChange(of: bookmarks.count) { oldCount, newCount in
                    if newCount > oldCount {
                        withAnimation(.spring()) {
                            proxy.scrollTo("clear_btn", anchor: .trailing)
                        }
                    }
                }
                
                // Right Scroll Button
                if !bookmarks.isEmpty {
                    Button(action: {
                        withAnimation(.spring()) {
                            proxy.scrollTo("clear_btn", anchor: .trailing)
                        }
                    }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .bold))
                            .frame(width: 24, height: 60)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.white.opacity(0.5))
                    .help("Scroll to end")
                }
            }
        }
    }
        .padding(12)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(0.4)) // Professional translucent black
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
                RoundedRectangle(cornerRadius: 20)
                    .stroke(LinearGradient(colors: [.white.opacity(0.2), .clear], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            }
        }

        .padding(.horizontal)
        .padding(.bottom, 24) // Restored normal padding
        .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 10)
        .frame(minWidth: settings.useLargeTextMode ? 330 : 310)
    }
    
    // MARK: - Branding Header
    private var sidebarBranding: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 48, height: 48)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.35), radius: 8)
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(settings.currentProjectURL?.deletingPathExtension().lastPathComponent ?? (outputPLYURL != nil ? String(localized: "untitled_project") : String(localized: "toolbar_new_project")))
                        .appSystemFont(size: outputPLYURL == nil ? 24 : 18, weight: .black, design: .rounded)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    
                    if settings.isDirty {
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 8, height: 8)
                            .shadow(color: .orange.opacity(0.5), radius: 3)
                            .help("未保存の変更があります")
                    }
                }
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, Color(red: 0.4, green: 0.7, blue: 1.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                
                if let plyURL = outputPLYURL {
                    Text(plyURL.lastPathComponent)
                        .appSystemFont(size: 13, design: .monospaced)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                } else if let missingPath = missingPLYPath {
                    Button(action: relinkPLY) {
                        HStack(spacing: 4) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                                .appSystemFont(size: 12)
                            
                            Text(URL(fileURLWithPath: missingPath).lastPathComponent)
                                .appSystemFont(size: 13, design: .monospaced)
                                .foregroundColor(.orange)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            
                            Text("relink_button")
                                .appSystemFont(size: 12, weight: .bold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(4)
                                .foregroundColor(.orange)
                        }
                    }
                    .buttonStyle(.plain)
                    .help("file_missing")
                }
            }
        }
        .padding(.bottom, 0) // Reduced from 4
    }

    private var totalSequenceDuration: Double {
        let targetBookmarks: [Bookmark]
        if isIndividualExportMode {
            let selectedItems = bookmarks.filter { selectedBookmarkIds.contains($0.id) }
            targetBookmarks = selectedItems.isEmpty ? bookmarks : selectedItems
        } else {
            targetBookmarks = bookmarks
        }

        guard !targetBookmarks.isEmpty else {
            return 5.0
        }

        let oneCycle: Double
        if targetBookmarks.count == 1 {
            oneCycle = targetBookmarks[0].duration + targetBookmarks[0].waitTime
        } else {
            let activeSegments = isLoopSequence ? targetBookmarks.count : max(0, targetBookmarks.count - 1)
            oneCycle = targetBookmarks.prefix(activeSegments).reduce(0.0) { $0 + $1.duration + $1.waitTime }
        }

        let multiplier = isLoopSequence ? Double(exportRepeats) : 1.0
        return max(0.1, oneCycle * multiplier)
    }

    private var playbackStartOffset: Double {
        // When in individual/selected mode, we always start from the beginning of the transmitted subset
        if isIndividualExportMode { return 0.0 }
        
        guard exportPreset == "bookmark", let selectedId = selectedBookmarkId else { return 0 }
        var offset = 0.0
        for b in bookmarks {
            if b.id == selectedId { break }
            offset += b.duration + b.waitTime
        }
        return offset
    }

    private func updateVideoPreset(to newValue: String, for selectedId: UUID) {
        guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
        var newBookmarks = bookmarks
        newBookmarks[currentIdx].videoPreset = newValue
        self.exportPreset = newValue
        
        // Initialize default values only when manually selecting from menu
        if newValue == "swing" || newValue == "pan" || newValue == "pulse" || newValue == "infinity" || newValue == "dolly_swing" || newValue == "floating" || newValue == "breathing" {
            newBookmarks[currentIdx].moveAmount = 1.5
            self.exportMoveAmount = 1.5
        } else if newValue == "circular_swing" {
            newBookmarks[currentIdx].moveAmount = 0.5
            self.exportMoveAmount = 0.5
        } else if newValue == "orbit" {
            newBookmarks[currentIdx].orbitAngle = 15.0
            self.exportOrbitAngle = 15.0
        }
        
        applyBookmarkChange(newBookmarks)
        triggerKeyframeFlash(id: selectedId)
    }

    private func updateInterpolation(to newValue: String, for selectedId: UUID) {
        guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
        var newBookmarks = bookmarks
        newBookmarks[currentIdx].interpolation = newValue
        applyBookmarkChange(newBookmarks)
        triggerKeyframeFlash(id: selectedId)
    }



    private var bookmarkMotionInspectorView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let selectedId = selectedBookmarkId, 
               let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                let isLocked = bookmarks[idx].isLocked
                let isSingleKeyframe = bookmarks.count == 1
                
                VStack(alignment: .leading, spacing: 12) {
                    if isSingleKeyframe {
                        HStack(spacing: 6) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.system(size: 11, weight: .bold))
                            Text("single_frame_motion_hint")
                                .font(.system(size: 11))
                                .lineLimit(2)
                        }
                        .foregroundColor(.motionPink)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.motionPink.opacity(0.12))
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("video_preset")
                            .appSemanticFont(.headline, weight: .bold)
                            .foregroundColor(.primary)
                        
                        let currentPreset = bookmarks[idx].videoPreset
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                            InspectorGridButton(titleKey: "video_preset_bookmark", iconName: "video.fill", ratio: nil, isSelected: currentPreset == "bookmark", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "bookmark", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_pano_h", iconName: "arrow.clockwise", ratio: nil, isSelected: currentPreset == "pano_orbit_h", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "pano_orbit_h", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_pano_v", iconName: "arrow.up.and.down", ratio: nil, isSelected: currentPreset == "pano_orbit_v", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "pano_orbit_v", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_pano_roll", iconName: "arrow.triangle.2.circlepath.circle", ratio: nil, isSelected: currentPreset == "pano_roll", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "pano_roll", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_swing", iconName: "arrow.left.and.right", ratio: nil, isSelected: currentPreset == "swing", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "swing", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_circular_swing", iconName: "arrow.triangle.2.circlepath", ratio: nil, isSelected: currentPreset == "circular_swing", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "circular_swing", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_infinity", iconName: "infinity", ratio: nil, isSelected: currentPreset == "infinity", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "infinity", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_dolly_swing", iconName: "video.badge.waveform", ratio: nil, isSelected: currentPreset == "dolly_swing", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "dolly_swing", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_floating", iconName: "water.waves", ratio: nil, isSelected: currentPreset == "floating", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "floating", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_pulse", iconName: "waveform.path.ecg", ratio: nil, isSelected: currentPreset == "pulse", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "pulse", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_breathing", iconName: "sparkles", ratio: nil, isSelected: currentPreset == "breathing", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "breathing", for: selectedId)
                            }
                            InspectorGridButton(titleKey: "video_preset_pan", iconName: "arrow.left.arrow.right", ratio: nil, isSelected: currentPreset == "pan", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                updateVideoPreset(to: "pan", for: selectedId)
                            }
                        }
                    }
                    
                    if let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }),
                       (bookmarks[currentIdx].videoPreset == "swing" || bookmarks[currentIdx].videoPreset == "pan") {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("video_move_axis")
                                    .appSemanticFont(.headline, weight: .bold)
                                    .foregroundColor(.primary)
                                Picker("video_move_axis", selection: Binding(
                                    get: {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return "horizontal" }
                                        return bookmarks[cIdx].moveAxis
                                    },
                                    set: { newValue in
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        var nb = bookmarks
                                        nb[cIdx].moveAxis = newValue
                                        self.exportMoveAxis = newValue
                                        applyBookmarkChange(nb)
                                        triggerKeyframeFlash(id: selectedId)

                                    }
                                )) {
                                    Text("video_axis_horizontal").tag("horizontal")
                                    Text("video_axis_vertical").tag("vertical")
                                }
                                .pickerStyle(.segmented)
                                .tint(.brightPink)
                            }
                        }
                        
                        // circular_swing および パノラマ回転専用コントロール
                        if let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }),
                           (bookmarks[currentIdx].videoPreset == "circular_swing" || bookmarks[currentIdx].videoPreset.hasPrefix("pano_")) {
                            let preset = bookmarks[currentIdx].videoPreset
                            VStack(alignment: .leading, spacing: 8) {
                                // 回転方向 (orbitDirection 流用)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("circular_swing_direction")
                                        .appSemanticFont(.headline, weight: .bold)
                                        .foregroundColor(.primary)
                                    Picker("circular_swing_direction", selection: Binding(
                                        get: {
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 1 }
                                            return bookmarks[cIdx].orbitDirection
                                        },
                                        set: { newValue in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[cIdx].orbitDirection = newValue
                                            applyBookmarkChange(nb)
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                    )) {
                                        if preset == "pano_orbit_v" {
                                            Text("上回転").tag(1)
                                            Text("下回転").tag(-1)
                                        } else {
                                            Text("circular_swing_clockwise").tag(1)
                                            Text("circular_swing_counterclockwise").tag(-1)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                }
                            }
                        }

                        // pulse 専用コントロール (拍動スタイル: 1拍 / 2拍 / 3拍)
                        if let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }),
                           bookmarks[currentIdx].videoPreset == "pulse" {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("video_pulse_beats")
                                    .appSemanticFont(.headline, weight: .bold)
                                    .foregroundColor(.primary)
                                Picker("", selection: Binding(
                                    get: {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 2 }
                                        return bookmarks[cIdx].pulseBeats
                                    },
                                    set: { newValue in
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        var nb = bookmarks
                                        nb[cIdx].pulseBeats = newValue
                                        applyBookmarkChange(nb)
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                )) {
                                    Text("video_pulse_beat_single").tag(1)
                                    Text("video_pulse_beat_double").tag(2)
                                    Text("video_pulse_beat_triple").tag(3)
                                }
                                .pickerStyle(.segmented)
                                .labelsHidden()
                                .tint(.brightPink)
                            }
                        }


                        
                        if let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }),
                           bookmarks[currentIdx].videoPreset == "orbit" {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("video_orbit_angle")
                                        .appSemanticFont(.headline, weight: .bold)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    ResetButton(isModified: {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                        return bookmarks[cIdx].orbitAngle != 15.0
                                    }()) {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        var nb = bookmarks
                                        nb[cIdx].orbitAngle = 15.0
                                        applyBookmarkChange(nb)
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                    NumericInput(value: Binding(
                                        get: {
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 15.0 }
                                            return min(45.0, max(5.0, bookmarks[cIdx].orbitAngle))
                                        },
                                        set: { newValue in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[cIdx].orbitAngle = min(45.0, max(5.0, newValue))
                                            applyBookmarkChange(nb)
                                        }
                                    ), range: 5...45, format: "%.0f") {
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                }
                                Slider(value: Binding(
                                    get: {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 15.0 }
                                        return min(45.0, max(5.0, bookmarks[cIdx].orbitAngle))
                                    },
                                    set: { newValue in
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        var nb = bookmarks
                                        nb[cIdx].orbitAngle = min(45.0, max(5.0, newValue))
                                        applyBookmarkChange(nb)
                                    }
                                ), in: 5...45, step: 1, onEditingChanged: { editing in
                                    guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                    if editing { startSliderUndo(for: "orbitAngle", value: bookmarks[cIdx].orbitAngle) }
                                    else {
                                        if let old = initialSliderValues["orbitAngle"], old != bookmarks[cIdx].orbitAngle {
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                        initialSliderValues.removeValue(forKey: "orbitAngle")
                                    }
                                })
                                .tint(.brightPink)
                                .scaleEffect(0.9)
                            }
                        }
                        
                        if let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }),
                           bookmarks[currentIdx].videoPreset != "bookmark" {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("video_intensity")
                                        .appSemanticFont(.headline, weight: .bold)
                                        .foregroundColor(.primary)
                                    Spacer()
                                     ResetButton(isModified: {
                                         guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                         let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                         let defAmt = isCircular ? 0.5 : 1.5
                                         return abs(bookmarks[cIdx].moveAmount - defAmt) > 0.005
                                     }()) {
                                         guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                         let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                         let defAmt = isCircular ? 0.5 : 1.5
                                         var nb = bookmarks
                                         nb[cIdx].moveAmount = defAmt
                                         self.exportMoveAmount = defAmt
                                         applyBookmarkChange(nb)
                                         triggerKeyframeFlash(id: selectedId)
                                     }
                                     NumericInput(value: Binding(
                                         get: {
                                             guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 50.0 }
                                             let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                             let minAmt = 0.01
                                             let maxAmt = isCircular ? 1.0 : 3.0
                                             let clampedAmt = min(maxAmt, max(minAmt, bookmarks[cIdx].moveAmount))
                                             let fraction = (clampedAmt - minAmt) / (maxAmt - minAmt)
                                             return (1.0 + 99.0 * fraction).rounded()
                                         },
                                         set: { newValue in
                                             guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                             let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                             let minAmt = 0.01
                                             let maxAmt = isCircular ? 1.0 : 3.0
                                             let clampedDisplay = max(1.0, min(100.0, newValue))
                                             let frac = (clampedDisplay - 1.0) / 99.0
                                             let targetAmount = minAmt + frac * (maxAmt - minAmt)
                                             
                                             var nb = bookmarks
                                             nb[cIdx].moveAmount = targetAmount
                                             self.exportMoveAmount = targetAmount
                                             applyBookmarkChange(nb)
                                         }
                                     ), range: 1.0...100.0, format: "%.0f") {
                                         triggerKeyframeFlash(id: selectedId)
                                     }
                                 }
                                 Slider(value: Binding(
                                     get: {
                                         guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 50.0 }
                                         let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                         let minAmt = 0.01
                                         let maxAmt = isCircular ? 1.0 : 3.0
                                         let clampedAmt = min(maxAmt, max(minAmt, bookmarks[cIdx].moveAmount))
                                         let fraction = (clampedAmt - minAmt) / (maxAmt - minAmt)
                                         return (1.0 + 99.0 * fraction).rounded()
                                     },
                                     set: { newValue in
                                         guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                         let isCircular = bookmarks[cIdx].videoPreset == "circular_swing"
                                         let minAmt = 0.01
                                         let maxAmt = isCircular ? 1.0 : 3.0
                                         let clampedDisplay = max(1.0, min(100.0, newValue))
                                         let frac = (clampedDisplay - 1.0) / 99.0
                                         let targetAmount = minAmt + frac * (maxAmt - minAmt)
                                         
                                         var nb = bookmarks
                                         nb[cIdx].moveAmount = targetAmount
                                         self.exportMoveAmount = targetAmount
                                         applyBookmarkChange(nb)
                                     }
                                 ), in: 1.0...100.0, step: 1.0, onEditingChanged: { editing in
                                     guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                     if editing { startSliderUndo(for: "moveAmount", value: bookmarks[cIdx].moveAmount) }
                                     else {
                                         if let old = initialSliderValues["moveAmount"], old != bookmarks[cIdx].moveAmount {
                                             triggerKeyframeFlash(id: selectedId)
                                         }
                                         initialSliderValues.removeValue(forKey: "moveAmount")
                                     }
                                 })
                                .tint(.brightPink)
                                .scaleEffect(0.9)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                let isPulse = bookmarks.first(where: { $0.id == selectedId })?.videoPreset == "pulse"
                                HStack {
                                    Text(isPulse ? "video_heartbeat_repeats" : "video_repeats")
                                        .appSemanticFont(.headline, weight: .bold)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    ResetButton(isModified: {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                        return bookmarks[cIdx].repeats != 1.0
                                    }()) {
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        var nb = bookmarks
                                        nb[cIdx].repeats = 1.0
                                        applyBookmarkChange(nb)
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                    if isPulse {
                                        NumericInput(value: Binding(
                                            get: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 1.0 }
                                                return round(bookmarks[cIdx].repeats)
                                            },
                                            set: { newValue in
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].repeats = round(newValue)
                                                applyBookmarkChange(nb)
                                            }
                                        ), range: 1.0...10.0, format: "%.0f") {
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                    } else {
                                        NumericInput(value: Binding(
                                            get: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 1.0 }
                                                return bookmarks[cIdx].repeats
                                            },
                                            set: { newValue in
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].repeats = newValue
                                                applyBookmarkChange(nb)
                                            }
                                        ), range: 0.5...10.0, format: "%.1f") {
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                    }
                                }
                                if isPulse {
                                    Slider(value: Binding(
                                        get: {
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 1.0 }
                                            return round(bookmarks[cIdx].repeats)
                                        },
                                        set: { newValue in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[cIdx].repeats = round(newValue)
                                            applyBookmarkChange(nb)
                                        }
                                    ), in: 1.0...10.0, step: 1.0, onEditingChanged: { editing in
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        if editing { startSliderUndo(for: "repeats", value: bookmarks[cIdx].repeats) }
                                        else {
                                            if let old = initialSliderValues["repeats"], old != bookmarks[cIdx].repeats {
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                            initialSliderValues.removeValue(forKey: "repeats")
                                        }
                                    })
                                    .tint(.brightPink)
                                    .scaleEffect(0.9)
                                } else {
                                    Slider(value: Binding(
                                        get: {
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 1.0 }
                                            return bookmarks[cIdx].repeats
                                        },
                                        set: { newValue in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[cIdx].repeats = newValue
                                            applyBookmarkChange(nb)
                                        }
                                    ), in: 0.5...10.0, step: 0.5, onEditingChanged: { editing in
                                        guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        if editing { startSliderUndo(for: "repeats", value: bookmarks[cIdx].repeats) }
                                        else {
                                            if let old = initialSliderValues["repeats"], old != bookmarks[cIdx].repeats {
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                            initialSliderValues.removeValue(forKey: "repeats")
                                        }
                                    })
                                    .tint(.brightPink)
                                    .scaleEffect(0.9)
                                }
                            }
                        }


                    

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(isSingleKeyframe ? "single_frame_duration" : "bookmark_duration")
                                .appSemanticFont(.headline, weight: .bold)
                            Spacer()
                            ResetButton(isModified: {
                                if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                    return bookmarks[idx].duration != 5.0
                                }
                                return false
                            }()) {
                                if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                    var nb = bookmarks
                                    nb[idx].duration = 5.0
                                    applyBookmarkChange(nb)
                                    triggerKeyframeFlash(id: selectedId)
                                }
                            }
                            NumericInput(value: Binding(
                                get: { 
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        return bookmarks[idx].duration
                                    }
                                    return 5.0
                                },
                                set: { newValue in
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        var nb = bookmarks
                                        nb[idx].duration = newValue
                                        applyBookmarkChange(nb)
                                    }
                                }
                            ), range: 0.1...10.0, format: "%.1f") {
                                triggerKeyframeFlash(id: selectedId)
                            }
                            Text("s")
                                .appSemanticFont(.headline, weight: .bold)
                                .foregroundColor(.brightPink)
                        }
                    
                        Slider(value: Binding(
                            get: { 
                                if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                    return bookmarks[idx].duration
                                }
                                return 5.0
                            },
                            set: { newValue in
                                if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                    var nb = bookmarks
                                    nb[idx].duration = newValue
                                    applyBookmarkChange(nb)
                                }
                            }
                        ), in: 0.1...10.0, step: 0.1, onEditingChanged: { isEditing in
                            if isEditing {
                                bookmarksSnapshotBeforeDrag = bookmarks
                            } else {
                                if let snapshot = bookmarksSnapshotBeforeDrag, snapshot.map({$0.duration}) != bookmarks.map({$0.duration}) {
                                    undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                        NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                    }
                                    triggerKeyframeFlash(id: selectedId)
                                }
                                bookmarksSnapshotBeforeDrag = nil
                            }
                        })
                        .tint(.brightPink)
                    }
                    
                    if !isSingleKeyframe {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("bookmark_wait_time")
                                    .appSemanticFont(.headline, weight: .bold)
                                Spacer()
                                ResetButton(isModified: {
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        return bookmarks[idx].waitTime != 0.0
                                    }
                                    return false
                                }()) {
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        var nb = bookmarks
                                        nb[idx].waitTime = 0.0
                                        applyBookmarkChange(nb)
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                }
                                NumericInput(value: Binding(
                                    get: { 
                                        if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                            return bookmarks[idx].waitTime
                                        }
                                        return 0.0
                                    },
                                    set: { newValue in
                                        if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                            var nb = bookmarks
                                            nb[idx].waitTime = newValue
                                            applyBookmarkChange(nb)
                                        }
                                    }
                                ), range: 0.0...10.0, format: "%.1f") {
                                    triggerKeyframeFlash(id: selectedId)
                                }
                                Text("s")
                                    .appSemanticFont(.headline, weight: .bold)
                                    .foregroundColor(.brightPink)
                            }
                            
                            Slider(value: Binding(
                                get: { 
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        return bookmarks[idx].waitTime
                                    }
                                    return 0.0
                                },
                                set: { newValue in
                                    if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                                        var nb = bookmarks
                                        nb[idx].waitTime = newValue
                                        applyBookmarkChange(nb)
                                    }
                                }
                            ), in: 0.0...10.0, step: 0.1, onEditingChanged: { isEditing in
                                if isEditing {
                                    bookmarksSnapshotBeforeDrag = bookmarks
                                } else {
                                    if let snapshot = bookmarksSnapshotBeforeDrag, snapshot.map({$0.waitTime}) != bookmarks.map({$0.waitTime}) {
                                        undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                            NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                        }
                                        triggerKeyframeFlash(id: selectedId)
                                    }
                                    bookmarksSnapshotBeforeDrag = nil
                                }
                            })
                            .tint(.brightPink)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                            Toggle("video_frame_drop_enable", isOn: Binding(
                                get: {
                                    guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                    return bookmarks[currentIdx].useFrameDrop
                                },
                                set: { newValue in
                                    guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                    var nb = bookmarks
                                    nb[currentIdx].useFrameDrop = newValue
                                    applyBookmarkChange(nb)
                                    settings.isDirty = true
                                    triggerKeyframeFlash(id: selectedId)
                                }
                            ))
                            .toggleStyle(.switch)
                            .appSemanticFont(.subheadline)
                            .tint(.brightPink)
                            
                            if bookmarks[idx].useFrameDrop {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("bookmark_frame_drop")
                                            .appSemanticFont(.headline, weight: .bold)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        ResetButton(isModified: {
                                            guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                            return bookmarks[currentIdx].fps != 10
                                        }()) {
                                            guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[currentIdx].fps = 10
                                            applyBookmarkChange(nb)
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                        NumericInput(value: Binding(
                                            get: {
                                                guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 10.0 }
                                                return Double(min(24, max(1, bookmarks[currentIdx].fps)))
                                            },
                                            set: { newValue in
                                                guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[currentIdx].fps = Int(newValue)
                                                applyBookmarkChange(nb)
                                            }
                                        ), range: 1...24, format: "%.0f") {
                                            triggerKeyframeFlash(id: selectedId)
                                        }
                                        Text("fps")
                                            .appSemanticFont(.headline, weight: .bold)
                                            .foregroundColor(.brightPink)
                                    }
                                    
                                    Slider(value: Binding(
                                        get: {
                                            guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 10.0 }
                                            return Double(min(24, max(1, bookmarks[currentIdx].fps)))
                                        },
                                        set: { newValue in
                                            guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            var nb = bookmarks
                                            nb[currentIdx].fps = Int(newValue)
                                            applyBookmarkChange(nb)
                                        }
                                    ), in: 1...24, step: 1, onEditingChanged: { editing in
                                        guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                        if editing { startSliderUndo(for: "bookmarkFPS", value: Double(bookmarks[currentIdx].fps)) }
                                        else {
                                            if let old = initialSliderValues["bookmarkFPS"], old != Double(bookmarks[currentIdx].fps) {
                                                let targetId = bookmarks[currentIdx].id
                                                let bookmarksAtStart = bookmarks.map { b in b.id == targetId ? { var nb = b; nb.fps = Int(old); return nb }() : b }
                                                undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                                     NotificationCenter.default.post(name: .undoApplyBookmarks, object: bookmarksAtStart)
                                                 }
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                            initialSliderValues.removeValue(forKey: "bookmarkFPS")
                                            settings.isDirty = true
                                        }
                                    })
                                    .tint(.brightPink)
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                    .padding(.top, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                            Toggle("hand_shake_enable", isOn: Binding(
                                get: {
                                    guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                    return bookmarks[currentIdx].useCameraShake
                                },
                                set: { newValue in
                                    guard let currentIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                    var nb = bookmarks
                                    nb[currentIdx].useCameraShake = newValue
                                    applyBookmarkChange(nb)
                                    settings.isDirty = true
                                    triggerKeyframeFlash(id: selectedId)
                                }
                            ))
                            .toggleStyle(.switch)
                            .appSemanticFont(.subheadline)
                            .tint(.brightPink)
                            
                            if bookmarks[idx].useCameraShake {
                                VStack(alignment: .leading, spacing: 8) {
                                    // Shake Speed
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text("hand_shake_speed")
                                                .appSemanticFont(.headline, weight: .bold)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            ResetButton(isModified: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                                return bookmarks[cIdx].shakeSpeed != 5
                                            }()) {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].shakeSpeed = 5
                                                applyBookmarkChange(nb)
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                            NumericInput(value: Binding(
                                                get: {
                                                    guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 5.0 }
                                                    return Double(min(25, max(1, bookmarks[cIdx].shakeSpeed)))
                                                },
                                                set: { newValue in
                                                    guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                    var nb = bookmarks
                                                    nb[cIdx].shakeSpeed = min(25, max(1, Int(newValue)))
                                                    applyBookmarkChange(nb)
                                                }
                                            ), range: 1...25, format: "%.0f") {
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                        }
                                        
                                        Slider(value: Binding(
                                            get: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 5.0 }
                                                return Double(min(25, max(1, bookmarks[cIdx].shakeSpeed)))
                                            },
                                            set: { newValue in
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].shakeSpeed = min(25, max(1, Int(newValue)))
                                                applyBookmarkChange(nb)
                                            }
                                        ), in: 1...25, step: 1, onEditingChanged: { editing in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            if editing { startSliderUndo(for: "shakeSpeed", value: Double(bookmarks[cIdx].shakeSpeed)) }
                                            else {
                                                if let old = initialSliderValues["shakeSpeed"], old != Double(bookmarks[cIdx].shakeSpeed) {
                                                    let targetId = bookmarks[cIdx].id
                                                    let snapshot = bookmarks.map { b in b.id == targetId ? { var nb = b; nb.shakeSpeed = Int(old); return nb }() : b }
                                                    undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                                         NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                                     }
                                                    triggerKeyframeFlash(id: selectedId)
                                                }
                                                initialSliderValues.removeValue(forKey: "shakeSpeed")
                                                settings.isDirty = true
                                            }
                                        })
                                        .tint(.brightPink)
                                    }
                                    
                                    // Shake Amount
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text("hand_shake_amount")
                                                .appSemanticFont(.headline, weight: .bold)
                                                .foregroundColor(.primary)
                                            Spacer()
                                            ResetButton(isModified: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return false }
                                                return abs(bookmarks[cIdx].shakeAmount - 0.30) > 0.005
                                            }()) {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].shakeAmount = 0.30
                                                applyBookmarkChange(nb)
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                            NumericInput(value: Binding(
                                                get: {
                                                    guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 0.30 }
                                                    return min(0.80, max(0.05, bookmarks[cIdx].shakeAmount))
                                                },
                                                set: { newValue in
                                                    guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                    var nb = bookmarks
                                                    nb[cIdx].shakeAmount = min(0.80, max(0.05, newValue))
                                                    applyBookmarkChange(nb)
                                                }
                                            ), range: 0.05...0.80, format: "%.2f") {
                                                triggerKeyframeFlash(id: selectedId)
                                            }
                                        }
                                        
                                        Slider(value: Binding(
                                            get: {
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return 0.30 }
                                                return min(0.80, max(0.05, bookmarks[cIdx].shakeAmount))
                                            },
                                            set: { newValue in
                                                guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                                var nb = bookmarks
                                                nb[cIdx].shakeAmount = min(0.80, max(0.05, newValue))
                                                applyBookmarkChange(nb)
                                            }
                                        ), in: 0.05...0.80, step: 0.01, onEditingChanged: { editing in
                                            guard let cIdx = bookmarks.firstIndex(where: { $0.id == selectedId }) else { return }
                                            if editing { startSliderUndo(for: "shakeAmount_h", value: bookmarks[cIdx].shakeAmount) }
                                            else {
                                                if let old = initialSliderValues["shakeAmount_h"], old != bookmarks[cIdx].shakeAmount {
                                                    let targetId = bookmarks[cIdx].id
                                                    let snapshot = bookmarks.map { b in b.id == targetId ? { var nb = b; nb.shakeAmount = old; return nb }() : b }
                                                    undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                                         NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                                     }
                                                    triggerKeyframeFlash(id: selectedId)
                                                }
                                                initialSliderValues.removeValue(forKey: "shakeAmount_h")
                                                settings.isDirty = true
                                            }
                                        })
                                        .tint(.brightPink)
                                    }
                                }
                                .padding(.top, 4)
                            }
                        }
                    }
                    .padding(.top, 4)
                    
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text("interpolation_title")
                                .appSemanticFont(.headline, weight: .bold)
                                .foregroundColor(.primary)
                            if isSingleKeyframe {
                                Text("interpolation_multi_keyframe_only")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let idx = bookmarks.firstIndex(where: { $0.id == selectedId }) {
                            let currentInterp = bookmarks[idx].interpolation == "default" ? "smooth" : bookmarks[idx].interpolation
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                                InspectorGridButton(titleKey: "interpolation_smooth", iconName: "waveform.path", ratio: nil, isSelected: currentInterp == "smooth", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "smooth", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_linear", iconName: "line.diagonal", ratio: nil, isSelected: currentInterp == "linear", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "linear", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_ease_in", iconName: "arrow.up.right", ratio: nil, isSelected: currentInterp == "easeIn", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "easeIn", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_ease_out", iconName: "arrow.down.right", ratio: nil, isSelected: currentInterp == "easeOut", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "easeOut", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_elastic", iconName: "alternatingcurrent", ratio: nil, isSelected: currentInterp == "elastic", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "elastic", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_bounce", iconName: "basketball.fill", ratio: nil, isSelected: currentInterp == "bounce", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "bounce", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_step", iconName: "stairs", ratio: nil, isSelected: currentInterp == "step", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "step", for: selectedId)
                                }
                                InspectorGridButton(titleKey: "interpolation_bullet_time", iconName: "tortoise", ratio: nil, isSelected: currentInterp == "bulletTime", colorTheme: LinearGradient(colors: [Color.motionPink, Color.brightPink], startPoint: .topLeading, endPoint: .bottomTrailing), shadowColor: Color.brightPink, strokeColor: Color.brightPink) {
                                    updateInterpolation(to: "bulletTime", for: selectedId)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .disabled(isSingleKeyframe)
                    .opacity(isSingleKeyframe ? 0.35 : 1.0)
                }
                .disabled(isLocked)
                .opacity(isLocked ? 0.6 : 1.0)
                .transition(.opacity)
            } else {
                Text("bookmark_not_selected")
                    .appSemanticFont(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
    }
}

// MARK: - Subviews
struct BookmarkCell: View {
    let bookmark: Bookmark
    @Binding var bookmarks: [Bookmark]
    @Binding var editingBookmarkId: IdentifiableUUID?
    @Binding var tempDuration: Double
    @Binding var tempDurationString: String
    @Binding var tempWaitTime: Double
    @Binding var tempWaitTimeString: String
    @ObservedObject var settings = AppSettings.shared
    @Environment(\.undoManager) var undoManager
    @State private var bookmarksSnapshotBeforeDrag: [Bookmark]?
    var onSelect: (Bookmark) -> Void
    var isSelected: Bool = false
    var flashBookmarkId: UUID? = nil // Added for visual feedback
    var onApplyChange: ([Bookmark]) -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                ZStack(alignment: .bottom) {
                    Group {
                        if let data = bookmark.thumbnail, let nsImage = NSImage(data: data) {
                            ZStack(alignment: .topLeading) {
                                Image(nsImage: nsImage)
                                    .resizable()
                                    .id(bookmark.thumbnail) 
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 80, height: 60)
                                    .overlay(
                                        Rectangle()
                                            .fill(Color.white)
                                            .opacity(flashBookmarkId == bookmark.id ? 0.8 : 0)
                                    )
                            }
                            .frame(width: 80, height: 60)
                            .clipped()
                        } else {
                            RoundedRectangle(cornerRadius: 0)
                                .fill(Color.secondary.opacity(0.2))
                                .frame(width: 80, height: 60)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onSelect(bookmark)
                    }
                    
                    // Duration Label (Clickable)
                    Text(bookmark.waitTime > 0 ? String(format: "%.1fs +⏸%.1f", bookmark.duration, bookmark.waitTime) : String(format: "%.1f", bookmark.duration) + "s")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            tempDuration = bookmark.duration
                            tempDurationString = String(format: "%.1f", bookmark.duration)
                            tempWaitTime = bookmark.waitTime
                            tempWaitTimeString = String(format: "%.1f", bookmark.waitTime)
                            editingBookmarkId = IdentifiableUUID(id: bookmark.id)
                        }
                    .popover(item: Binding<IdentifiableUUID?>(
                        get: { editingBookmarkId?.id == bookmark.id ? editingBookmarkId : nil },
                        set: { editingBookmarkId = $0 }
                    ), arrowEdge: .top) { _ in
                        durationPopoverContent()
                    }
                }
                .frame(width: 80, height: 60)
            }
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.brightPurple : Color.white.opacity(0.2), lineWidth: isSelected ? 3.5 : 1)
            )
            .shadow(color: isSelected ? .brightPurple.opacity(0.8) : .clear, radius: isSelected ? 10 : 0)
            
            // Individual Delete Button (Red X)
            Button(action: { 
                var newBookmarks = bookmarks
                newBookmarks.removeAll { $0.id == bookmark.id }
                onApplyChange(newBookmarks)
            }) {
                ZStack {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 16, height: 16)
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .offset(x: -2, y: 2)
            
            // Lock Button (Key Icon)
            Button(action: {
                if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                    var newBookmarks = bookmarks
                    newBookmarks[idx].isLocked.toggle()
                    onApplyChange(newBookmarks)
                }
            }) {
                ZStack {
                    Circle()
                        .fill(bookmark.isLocked ? Color.orange : Color.gray.opacity(0.8))
                        .frame(width: 16, height: 16)
                    Image(systemName: bookmark.isLocked ? "lock.fill" : "lock.open.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)
            .frame(width: 80, height: 60, alignment: .topLeading)
            .offset(x: 2, y: 2)
        }
    }

    private func durationPopoverContent() -> some View {
        VStack(spacing: 16) {
            HStack(alignment: .top, spacing: 20) {
                // Duration Column
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: "timer")
                            .foregroundColor(.blue)
                        Text("bookmark_duration")
                            .font(.headline)
                    }
                    
                    HStack(alignment: .lastTextBaseline) {
                        Text(String(format: "%.1f", tempDuration))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                        Text("s")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    
                    Slider(value: $tempDuration, in: 0.1...10.0, step: 0.1, onEditingChanged: { isEditing in
                        if isEditing {
                            bookmarksSnapshotBeforeDrag = bookmarks
                        } else {
                            if let snapshot = bookmarksSnapshotBeforeDrag, snapshot.map({$0.duration}) != bookmarks.map({$0.duration}) {
                                undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                    NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                }
                            }
                            bookmarksSnapshotBeforeDrag = nil
                        }
                    })
                    .controlSize(.small)
                    .tint(.darkBlue)
                    .onChange(of: tempDuration) { _, newValue in
                        if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                            bookmarks[idx].duration = newValue
                            tempDurationString = String(format: "%.1f", newValue)
                        }
                    }
                    
                    HStack(spacing: 4) {
                        TextField("", text: $tempDurationString)
                            .textFieldStyle(.plain)
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 45)
                            .multilineTextAlignment(.trailing)
                            .padding(4)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                            .onSubmit {
                                commitDurationChange()
                            }
                        
                        Text("sec")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 120)
                
                // Wait Time Column
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 4) {
                        Image(systemName: "pause.circle")
                            .foregroundColor(.purple)
                        Text("bookmark_wait_time")
                            .font(.headline)
                    }
                    
                    HStack(alignment: .lastTextBaseline) {
                        Text(String(format: "%.1f", tempWaitTime))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.purple)
                        Text("s")
                            .font(.headline)
                            .foregroundColor(.purple)
                    }
                    
                    Slider(value: $tempWaitTime, in: 0.0...10.0, step: 0.1, onEditingChanged: { isEditing in
                        if isEditing {
                            bookmarksSnapshotBeforeDrag = bookmarks
                        } else {
                            if let snapshot = bookmarksSnapshotBeforeDrag, snapshot.map({$0.waitTime}) != bookmarks.map({$0.waitTime}) {
                                undoManager?.registerUndo(withTarget: undoManager!) { _ in
                                    NotificationCenter.default.post(name: .undoApplyBookmarks, object: snapshot)
                                }
                            }
                            bookmarksSnapshotBeforeDrag = nil
                        }
                    })
                    .controlSize(.small)
                    .tint(.purple)
                    .onChange(of: tempWaitTime) { _, newValue in
                        if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                            bookmarks[idx].waitTime = newValue
                            tempWaitTimeString = String(format: "%.1f", newValue)
                        }
                    }
                    
                    HStack(spacing: 4) {
                        TextField("", text: $tempWaitTimeString)
                            .textFieldStyle(.plain)
                            .font(.system(.body, design: .monospaced))
                            .frame(width: 45)
                            .multilineTextAlignment(.trailing)
                            .padding(4)
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(4)
                            .onSubmit {
                                commitWaitTimeChange()
                            }
                        
                        Text("sec")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            
            Button("Done") {
                commitDurationChange()
                commitWaitTimeChange()
                editingBookmarkId = nil
            }
            .buttonStyle(.borderedProminent)
            .tint(.darkBlue)
            .controlSize(.small)
        }
        .padding(20)
        .frame(width: 320)
        .onChange(of: tempDurationString) { _, newValue in
            if let d = Double(newValue) {
                let clamped = min(max(d, 0.1), 10.0)
                if tempDuration != clamped {
                    tempDuration = clamped
                    if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                        bookmarks[idx].duration = clamped
                    }
                }
            }
        }
        .onChange(of: tempWaitTimeString) { _, newValue in
            if let w = Double(newValue) {
                let clamped = min(max(w, 0.0), 10.0)
                if tempWaitTime != clamped {
                    tempWaitTime = clamped
                    if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                        bookmarks[idx].waitTime = clamped
                    }
                }
            }
        }
        .onDisappear {
            commitDurationChange()
            commitWaitTimeChange()
        }
    }
    
    private func commitDurationChange() {
        if let d = Double(tempDurationString) {
            let clamped = min(max(d, 0.1), 10.0)
            tempDuration = clamped
            tempDurationString = String(format: "%.1f", clamped)
            if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                bookmarks[idx].duration = clamped
            }
        } else {
            tempDurationString = String(format: "%.1f", tempDuration)
        }
    }
    
    private func commitWaitTimeChange() {
        if let w = Double(tempWaitTimeString) {
            let clamped = min(max(w, 0.0), 10.0)
            tempWaitTime = clamped
            tempWaitTimeString = String(format: "%.1f", clamped)
            if let idx = bookmarks.firstIndex(where: { $0.id == bookmark.id }) {
                bookmarks[idx].waitTime = clamped
            }
        } else {
            tempWaitTimeString = String(format: "%.1f", tempWaitTime)
        }
    }
}

// MARK: - Color Hex Helpers
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        if hexSanitized.count == 8 {
            let r = Double((rgb & 0xFF000000) >> 24) / 255.0
            let g = Double((rgb & 0x00FF0000) >> 16) / 255.0
            let b = Double((rgb & 0x0000FF00) >> 8) / 255.0
            let a = Double(rgb & 0x000000FF) / 255.0
            self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
        } else {
            let r = Double((rgb & 0xFF0000) >> 16) / 255.0
            let g = Double((rgb & 0x00FF00) >> 8) / 255.0
            let b = Double(rgb & 0x0000FF) / 255.0
            self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
        }
    }

    func toHex() -> String? {
        let components = NSColor(self).cgColor.components
        guard let components = components, components.count >= 3 else { return nil }

        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        let a = Float(components.count > 3 ? components[3] : 1.0)

        return String(format: "#%02lX%02lX%02lX%02lX", 
                      lroundf(r * 255), 
                      lroundf(g * 255), 
                      lroundf(b * 255), 
                      lroundf(a * 255))
    }
}

// MARK: - Numeric Input Helper
struct NumericInput: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    var format: String = "%.2f"
    var onCommit: () -> Void = {}
    
    @State private var textValue: String = ""
    @FocusState private var isFocused: Bool
    
    @Environment(\.undoManager) private var undoManager
    @State private var initialValue: Double? = nil
    @State private var isCommittingOnSubmit = false
    
    var body: some View {
        ZStack {
            TextField("", text: $textValue)
                .textFieldStyle(.plain)
                .font(Font.appSemantic(.headline).monospacedDigit())
                .foregroundColor(.primary)
                .multilineTextAlignment(.trailing)
                .frame(width: 60)
                .padding(.horizontal, 4)
                .background(Color.primary.opacity(0.08))
                .cornerRadius(4)
                .focused($isFocused)
                .onSubmit {
                    isCommittingOnSubmit = true
                    apply()
                    onCommit()
                    dismissFocus()
                    DispatchQueue.main.async {
                        isCommittingOnSubmit = false
                    }
                }
                .onExitCommand {
                    cancel()
                }
                .onChange(of: isFocused) { _, focused in
                    if focused {
                        initialValue = value
                    } else {
                        if !isCommittingOnSubmit {
                            apply()
                            onCommit()
                        }
                    }
                }
                .onAppear {
                    textValue = String(format: format, value)
                }
                .onChange(of: value) { _, newValue in
                    if !isFocused {
                        textValue = String(format: format, newValue)
                    }
                }
            
            if isFocused {
                Button("") {
                    cancel()
                }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
                
                Button("") {
                    isFocused = false
                    DispatchQueue.main.async {
                        undoManager?.undo()
                    }
                }
                .keyboardShortcut("z", modifiers: .command)
                .opacity(0)
                .frame(width: 0, height: 0)
                
                Button("") {
                    isFocused = false
                    DispatchQueue.main.async {
                        undoManager?.redo()
                    }
                }
                .keyboardShortcut("z", modifiers: [.command, .shift])
                .opacity(0)
                .frame(width: 0, height: 0)
            }
        }
    }
    
    private func dismissFocus() {
        isFocused = false
        DispatchQueue.main.async {
            NSApp.keyWindow?.makeFirstResponder(nil)
        }
    }
    
    private func cancel() {
        if let initVal = initialValue {
            textValue = String(format: format, initVal)
        } else {
            textValue = String(format: format, value)
        }
        initialValue = nil
        dismissFocus()
    }
    
    private func apply() {
        let cleanText = textValue.replacingOccurrences(of: "%", with: "").trimmingCharacters(in: .whitespaces)
        if let val = Double(cleanText) {
            let clamped = max(range.lowerBound, min(range.upperBound, val))
            let oldValue = value
            if abs(oldValue - clamped) > 0.0001 {
                let undoFromValue = initialValue ?? oldValue
                if abs(undoFromValue - clamped) > 0.0001 {
                    registerUndo(from: undoFromValue, to: clamped)
                }
                value = clamped
                AppSettings.shared.isDirty = true
            }
            textValue = String(format: format, clamped)
        } else {
            textValue = String(format: format, value)
        }
        initialValue = nil
    }
    
    private func registerUndo(from oldValue: Double, to newValue: Double) {
        guard let um = undoManager else { return }
        
        um.registerUndo(withTarget: um) { [weak um] target in
            value = oldValue
            AppSettings.shared.isDirty = true
            onCommit()
            
            if let target = um {
                registerRedo(on: target, from: oldValue, to: newValue)
            }
        }
    }
    
    private func registerRedo(on um: UndoManager, from oldValue: Double, to newValue: Double) {
        um.registerUndo(withTarget: um) { [weak um] target in
            value = newValue
            AppSettings.shared.isDirty = true
            onCommit()
            
            if um != nil {
                registerUndo(from: oldValue, to: newValue)
            }
        }
    }
}

// MARK: - ScrollView Anti-Jitter Configurator (Complete Gutter & Jitter Elimination)
struct ScrollViewAntiJitterConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> ConfiguratorView {
        return ConfiguratorView()
    }
    
    func updateNSView(_ nsView: ConfiguratorView, context: Context) {
        nsView.applyConfiguration()
    }
    
    class ConfiguratorView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            DispatchQueue.main.async { [weak self] in
                self?.applyConfiguration()
            }
        }
        
        override func viewDidMoveToSuperview() {
            super.viewDidMoveToSuperview()
            DispatchQueue.main.async { [weak self] in
                self?.applyConfiguration()
            }
        }
        
        func applyConfiguration() {
            guard let sv = findParentScrollView() else { return }
            // スクロールバーによるコンテンツ圧迫ガターとジッターを物理的に完全根絶
            sv.scrollerStyle = .overlay
            sv.autohidesScrollers = true
            sv.hasVerticalScroller = false
            sv.hasHorizontalScroller = false
            sv.verticalScroller?.isHidden = true
            sv.horizontalScroller?.isHidden = true
            sv.verticalScroller?.scrollerStyle = .overlay
            sv.horizontalScroller?.scrollerStyle = .overlay
            sv.automaticallyAdjustsContentInsets = false
            sv.contentInsets = NSEdgeInsetsZero
            sv.scrollerInsets = NSEdgeInsetsZero
        }
        
        private func findParentScrollView() -> NSScrollView? {
            if let sv = self.enclosingScrollView {
                return sv
            }
            var curr: NSView? = self.superview
            while let c = curr {
                if let sv = c as? NSScrollView {
                    return sv
                }
                if let sv = c.enclosingScrollView {
                    return sv
                }
                for sub in c.subviews {
                    if let sv = sub as? NSScrollView {
                        return sv
                    }
                }
                curr = c.superview
            }
            return nil
        }
    }
}

// MARK: - UUID Helper for Popover
struct IdentifiableUUID: Identifiable {
    let id: UUID
}

// MARK: - Sidebar UI Helper
struct SidebarZone<Content: View>: View {
    let titleKey: String
    let icon: String
    let tintColor: Color
    @Binding var isExpanded: Bool
    @ViewBuilder var content: Content
    
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content
                .padding(.horizontal, 10)
                .padding(.bottom, 12)
                .padding(.top, 8)
        } label: {
            Label(LocalizedStringKey(titleKey), systemImage: icon)
                .font(.title3.bold())
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(tintColor)
                .cornerRadius(10)
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation {
                        isExpanded.toggle()
                    }
                }
        }
        .accentColor(.white)
    }
}

// MARK: - WebView Layer
extension ContentView {
    private func handleCapturedBookmark(_ bookmark: Bookmark) {
        if let updateId = updatingBookmarkId {
            updateBookmark(id: updateId, with: bookmark)
            selectedBookmarkId = updateId
            lastJumpedBookmarkId = updateId
            updatingBookmarkId = nil
            withAnimation(.easeOut(duration: 0.1)) {
                flashBookmarkId = updateId
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation {
                    if flashBookmarkId == updateId {
                        flashBookmarkId = nil
                    }
                }
            }
        } else {
            let idx = selectedBookmarkId.flatMap { sid in bookmarks.firstIndex(where: { $0.id == sid }) }
            let isInitial = isAutoCapturingInitialKeyframe || bookmarks.isEmpty
            // セーフガード: 初期キーフレーム自動キャプチャ中、または現在のbookmarksが空（＝最初のキーフレーム）の場合はUndo登録しない
            let shouldRegister = !isInitial
            var bm = bookmark
            if isInitial {
                let imgW = settings.originalImageWidth
                let imgH = max(1.0, settings.originalImageHeight)
                let isPano = settings.panoramaViewMode == 1 || (imgW / imgH >= 1.7 && imgW / imgH <= 2.3)
                if isPano {
                    bm.videoPreset = "pano_orbit_h"
                    exportPreset = "pano_orbit_h"
                } else {
                    bm.videoPreset = "swing"
                    bm.moveAmount = 1.5
                    exportPreset = "swing"
                    exportMoveAmount = 1.5
                }
            }
            addBookmark(bm, after: idx, registerUndo: shouldRegister)
            if isAutoCapturingInitialKeyframe {
                isAutoCapturingInitialKeyframe = false
            }
            selectBookmark(bm)
        }
    }
}

// MARK: - Metal Preview Export Configuration
struct PreviewExportConfig {
    var exportPreset: String
    var orbitAngle: Double = 0.0
    var orbitDirection: Int = 0
    var moveAmount: Double = 0.0
    var repeats: Double = 1.0
    var moveAxis: String = "X"
    var swingPivot: Double = 0.0
    var isSmoothTransition: Bool = true
    var isPlayContinuously: Bool = true
    var isLoopSequence: Bool = true
    var exportFrameDrop: Int = 60
    var useFrameDrop: Bool = false
    var exportShakeAmount: Double = 0.5
    var playbackSpeed: Double = 1.0
    var totalSequenceDuration: Double = 5.0
    var playbackStartOffset: Double = 0.0
    var shakeSpeed: Double = 5.0
    var useShake: Bool = false
    var exportWidth: Double = 1920
    var exportHeight: Double = 1080
    var exportFrameSignal: Int = 0
    var exportProgress: Double = 0.0
    var isSpatialVideo: Bool = false
}

// MARK: - Metal Scene Layer
extension ContentView {
    private func metalSceneLayer(config: PreviewExportConfig) -> some View {
        let isAnySheetPresented = isShowingVideoExportSheet
        
        let bookmarksForMetal: [Bookmark] = {
            if isIndividualExportMode {
                let selected = bookmarks.filter { selectedBookmarkIds.contains($0.id) }
                if !selected.isEmpty {
                    return selected
                }
            }
            return bookmarks
        }()

        return MetalSceneContainerView(
            modelURL: outputPLYURL,
            stereoMode: settings.stereoMode,
            focus: $settings.focus,
            fov: $settings.fov,
            depth: $settings.depth,
            isSwapped: settings.isSwapped,
            roll: settings.roll,
            cameraX: $cameraX,
            cameraY: $cameraY,
            cameraZ: $cameraZ,
            cameraTheta: $cameraTheta,
            cameraPhi: $cameraPhi,
            zoomSensitivity: settings.zoomSensitivity,
            modelOffsetX: $settings.modelOffsetX,
            modelOffsetY: $settings.modelOffsetY,
            modelOffsetZ: $settings.modelOffset,
            modelScale: $settings.modelScale,
            swingPivot: exportSwingPivot,
            isTimelineVisible: !bookmarks.isEmpty && !isPreviewing && settings.isShowingTimeline && !isFullScreenPreview,
            stereoBorderSize: settings.stereoBorderSize,
            stereoBorderColor: settings.stereoBorderColor,
            dfwMode: 0,
            dfwAmount: settings.dfwAmount,
            aspectFillMode: settings.aspectFillMode,
            displayMode: settings.displayMode,
            depthGamma: settings.depthGamma,
            depthContrast: settings.depthContrast,
            depthScale: settings.depthScale,
            invertDepth: settings.invertDepth,
            enableEdgeProtection: settings.enableEdgeProtection,
            edgeProtectionMode: settings.edgeProtectionMode,
            depthVisualizationMode: settings.depthVisualizationMode,
            edgeSoftness: settings.edgeSoftness,
            popOutRatio: $settings.stereoPopOutRatio,
            isCinemaRigMode: settings.isCinemaRigMode,
            rigInteraxial: $settings.rigInteraxial,
            rigConvergenceDistance: $settings.rigConvergenceDistance,
            backgroundColor: "#000000FF",
            backgroundColorBottom: "#000000FF",
            bgMode: 0,
            brightness: settings.brightness,
            contrast: settings.contrast,
            restoreBlackPoint: settings.restoreBlackPoint,
            lightingEnabled: settings.lightingEnabled,
            lightAzimuth: settings.lightAzimuth,
            lightElevation: settings.lightElevation,
            lightIntensity: settings.lightIntensity,
            ambientIntensity: settings.ambientIntensity,
            shadowContrast: settings.shadowContrast,
            autoSaveEnabled: $autoSaveEnabled,
            bookmarks: bookmarksForMetal,
            jumpToBookmark: $jumpToBookmark,
            isPlaying: isPreviewing,
            playbackSpeed: playbackSpeed,
            selectedBookmarkId: selectedBookmarkId,
            captureBookmarkSignal: captureBookmarkSignal,
            autofocusSignal: autofocusSignal,
            autoDepthBudgetSignal: autoDepthBudgetSignal,
            autoViewMatchSignal: autoViewMatchSignal,
            autoBercovitzSignal: autoBercovitzSignal,
            matchSubjectSignal: matchSubjectSignal,
            saveImageSignal: saveImageSignal,
            exportSpatialPhoto: exportSpatialPhoto,
            exportPortraitPhoto: exportPortraitPhoto,
            exportRGBDPhoto: exportRGBDPhoto,
            exportDepthPhoto: exportDepthPhoto,
            imageExportResolution: imageExportResolution,
            customExportImageLongSide: customExportImageLongSide,
            isExportingVideo: isExportingVideo,
            exportFrameSignal: $exportFrameSignal,
            exportProgress: $exportProgress,
            exportPreset: config.exportPreset,
            exportFPS: exportFPS,
            exportWidth: config.exportWidth,
            exportHeight: config.exportHeight,
            isSpatialVideo: config.isSpatialVideo,
            exportDepthVideo: exportDepthVideo,
            exportRGBDVideo: exportRGBDVideo,
            isLoopSequence: config.isLoopSequence,
            totalSequenceDuration: config.totalSequenceDuration,
            exportRepeats: Int(config.repeats),
            isPivotEyedropperActive: $isPivotEyedropperActive,
            isAutoCapturingInitialKeyframe: $isAutoCapturingInitialKeyframe,
            isInteracting: $isInteractingWithPreview,
            onBookmarkCaptured: { bookmark in
                handleCapturedBookmark(bookmark)
            },
            onURLDropped: { url in
                guard !self.settings.isModelLoaded else { return }
                processDroppedURL(url, shouldReset: true)
            },
            onAutoSaveTriggered: {
                guard self.settings.isModelLoaded else { return }
                guard !isPreviewing && !isExportingVideo else { return }
                guard autoSaveEnabled else { return }
                
                if let id = selectedBookmarkId {
                    updatingBookmarkId = id
                    lastJumpedBookmarkId = id
                    captureBookmarkSignal += 1
                }
            },
            onPlaybackFinished: {
                isPreviewing = false
                isIndividualExportMode = false
            },
            onPivotSampled: { newPivot, _ in
                let oldVal = exportSwingPivot
                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                    exportSwingPivot = newPivot
                }
                if oldVal != newPivot {
                    registerExportSwingPivotUndo(from: oldVal, to: newPivot)
                }
                syncSelectedKeyframeFromGlobalSettings()
                isPivotEyedropperActive = false
            }
        )
        .allowsHitTesting(!isAnySheetPresented)
    }
}

// MARK: - Waiting Overlay Helper
extension ContentView {
    private var autoCaptureWaitingOverlay: some View {
        Group {
            if isWaitingForInitialCapture {
                VStack {
                    Spacer()
                    VStack(spacing: 16) {
                        ProgressView()
                            .controlSize(.regular)
                        Text("初期表示のキーフレームを自動生成しています...")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 24)
                    .background(VisualEffectView(material: .hudWindow, blendingMode: .withinWindow).cornerRadius(24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.15), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.3), radius: 15, x: 0, y: 8)
                    Spacer()
                }
                .transition(.scale(scale: 0.95).combined(with: .opacity))
                .zIndex(100)
            }
        }
    }
}

// MARK: - Guide Item Button Component
struct GuideItemButton: View {
    let icon: String
    let title: String
    let desc: String
    let color: Color
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(isHovered ? 0.20 : 0.12))
                        .frame(width: 52, height: 52)
                        .scaleEffect(isHovered ? 1.08 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHovered)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(color)
                        .shadow(color: color.opacity(isHovered ? 0.5 : 0.3), radius: isHovered ? 12 : 8, x: 0, y: isHovered ? 6 : 4)
                        .scaleEffect(isHovered ? 1.08 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHovered)
                }
                
                VStack(spacing: 6) {
                    Text(NSLocalizedString(title, comment: ""))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(NSLocalizedString(desc, comment: ""))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(isHovered ? .primary : .secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(height: 32)
                        .animation(.easeInOut(duration: 0.2), value: isHovered)
                }
            }
            .frame(width: 140)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Visual Effect View Wrapper
struct VisualEffectView: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Custom Tooltip
struct CustomTooltipModifier: ViewModifier {
    let text: String
    let delay: Double
    var offsetY: CGFloat = 48
    @State private var isHovering = false
    @State private var showTooltip = false
    @State private var timer: Timer?

    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                isHovering = hovering
                if hovering {
                    timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { _ in
                        if isHovering {
                            withAnimation(.easeOut(duration: 0.15)) {
                                showTooltip = true
                            }
                        }
                    }
                } else {
                    timer?.invalidate()
                    timer = nil
                    withAnimation(.easeIn(duration: 0.1)) {
                        showTooltip = false
                    }
                }
            }
            .overlay(
                Group {
                    if showTooltip {
                        TooltipView(text: text)
                            .offset(y: offsetY) // Position adjusted to avoid mouse cursor overlap
                    }
                }
                , alignment: .top
            )
            .zIndex(showTooltip ? 100 : 0)
    }
}

struct TooltipView: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                VisualEffectView(material: .hudWindow, blendingMode: .withinWindow)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
            .foregroundColor(.white)
            .fixedSize()
    }
}

extension View {
    func customTooltip(_ text: String, delay: Double = 0.2, offsetY: CGFloat = 48) -> some View {
        self.modifier(CustomTooltipModifier(text: text, delay: delay, offsetY: offsetY))
    }
}

struct ResetButton: View {
    let isModified: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(isModified ? .blue : .secondary.opacity(0.3))
                .frame(width: 14, height: 14)
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(isModified ? Color.blue.opacity(0.1) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .frame(width: 24, height: 24)
        .disabled(!isModified)
        .help("デフォルト値にリセット")
    }
}


// MARK: - Swing Pivot Depth Gauge HUD View

struct SwingPivotDepthGaugeView: View {
    @Binding var value: Double // -1.0 ... 1.0
    var onEditingChanged: ((Bool) -> Void)? = nil
    var onCommit: (() -> Void)? = nil
    var onSelectPreset: ((Double) -> Void)? = nil
    
    @State private var isDragging: Bool = false
    @State private var isHovering: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // 1. ガイドヘッダー（手前・被写体・奥）: 白文字＆大きめフォント
            HStack {
                // 左: 手前 (カメラ側)
                HStack(spacing: 4) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 10))
                    Text("video_swing_pivot_front")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundColor(.primary)
                
                Spacer()
                
                // 中央: 被写体
                HStack(spacing: 3) {
                    Image(systemName: "cube.transparent")
                        .font(.system(size: 10))
                    Text("video_swing_pivot_subject")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.brightPurple)
                
                Spacer()
                
                // 右: 奥 (背景側)
                HStack(spacing: 4) {
                    Text("video_swing_pivot_back")
                        .font(.system(size: 11, weight: .semibold))
                    Image(systemName: "mountain.2.fill")
                        .font(.system(size: 10))
                }
                .foregroundColor(.primary)
            }
            .padding(.horizontal, 4)
            
            // 2. 深度断面トラック (HUD Gauge)
            GeometryReader { geometry in
                let width = max(10, geometry.size.width)
                let height: CGFloat = 22
                let clampedVal = min(1.0, max(-1.0, value))
                let normalizedX = CGFloat((clampedVal + 1.0) / 2.0)
                let markerX = max(6, min(width - 6, normalizedX * width))
                
                ZStack(alignment: .leading) {
                    // 背景トラック
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(NSColor.controlBackgroundColor))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(isHovering || isDragging ? Color.brightPurple.opacity(0.4) : Color.primary.opacity(0.18), lineWidth: 1)
                        )
                    
                    // 被写体領域（モデル領域: -0.6 〜 +0.35 相当のゾーン）
                    let modelStartX = width * CGFloat((-0.6 + 1.0) / 2.0)
                    let modelEndX = width * CGFloat((0.35 + 1.0) / 2.0)
                    let modelWidth = max(0, modelEndX - modelStartX)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color.brightPurple.opacity(0.18), Color.brightPurple.opacity(0.30), Color.brightPurple.opacity(0.18)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .strokeBorder(Color.brightPurple.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [4, 2]))
                        )
                        .frame(width: modelWidth, height: height - 4)
                        .offset(x: modelStartX)
                    
                    // 中央・注視点ガイドライン (0.0: Center)
                    let centerX = width * 0.5
                    Path { path in
                        path.move(to: CGPoint(x: centerX, y: 2))
                        path.addLine(to: CGPoint(x: centerX, y: height - 2))
                    }
                    .stroke(Color.white.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [2, 2]))
                    
                    // 現在のピボット位置マーカー (発光ピン & 縦ライン)
                    Path { path in
                        path.move(to: CGPoint(x: markerX, y: 0))
                        path.addLine(to: CGPoint(x: markerX, y: height))
                    }
                    .stroke(Color.brightPurple, lineWidth: 2)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: isDragging || isHovering ? 14 : 12, height: isDragging || isHovering ? 14 : 12)
                        .overlay(
                            Circle()
                                .stroke(Color.brightPurple, lineWidth: 2.5)
                        )
                        .shadow(color: Color.brightPurple.opacity(isDragging || isHovering ? 0.9 : 0.8), radius: isDragging || isHovering ? 6 : 4, x: 0, y: 0)
                        .position(x: markerX, y: height / 2)
                }
                .contentShape(Rectangle())
                .onHover { hovering in
                    isHovering = hovering
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            if !isDragging {
                                isDragging = true
                                onEditingChanged?(true)
                            }
                            let norm = max(0, min(1, gesture.location.x / width))
                            let newVal = Double(norm * 2.0 - 1.0)
                            value = (newVal * 100).rounded() / 100
                        }
                        .onEnded { _ in
                            isDragging = false
                            onEditingChanged?(false)
                            onCommit?()
                        }
                )
            }
            .frame(height: 22)
            .help("video_swing_pivot_track_help")
            
            // 3. クイックプリセットボタン (手前・中央・奥) - 白文字＆大きめフォント
            HStack(spacing: 6) {
                presetButton(
                    title: "video_swing_pivot_front_preset",
                    icon: "arrow.left.to.line",
                    targetValue: -0.5,
                    isActive: abs(value - (-0.5)) < 0.05
                )
                
                presetButton(
                    title: "video_swing_pivot_center_preset",
                    icon: "scope",
                    targetValue: 0.0,
                    isActive: abs(value) < 0.05
                )
                
                presetButton(
                    title: "video_swing_pivot_back_preset",
                    icon: "arrow.right.to.line",
                    targetValue: 0.4,
                    isActive: abs(value - 0.4) < 0.05
                )
            }
        }
    }
    
    @ViewBuilder
    private func presetButton(title: LocalizedStringKey, icon: String, targetValue: Double, isActive: Bool) -> some View {
        Button(action: {
            onSelectPreset?(targetValue)
        }) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(isActive ? Color.brightPurple.opacity(0.25) : Color(NSColor.controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(isActive ? Color.brightPurple : Color.primary.opacity(0.18), lineWidth: 1)
            )
            .foregroundColor(isActive ? Color.brightPurple : .primary)
        }
        .buttonStyle(.plain)
    }
}


// MARK: - Premium UI Custom Selectors

struct AnaglyphGlassesView: View {
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // 左ヒンジ
            RoundedRectangle(cornerRadius: 1)
                .fill(isSelected ? Color.white : Color.primary)
                .frame(width: 2, height: 6)
            
            Spacer().frame(width: 1)
            
            // 左レンズ (シアン/青)
            ZStack {
                Circle()
                    .fill(Color(red: 0.0, green: 0.7, blue: 0.95).opacity(0.85))
                    .frame(width: 11, height: 11)
                Circle()
                    .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
                    .frame(width: 14, height: 14)
            }
            
            // ブリッジ (鼻あて)
            Path { path in
                path.move(to: CGPoint(x: 0, y: 3))
                path.addQuadCurve(to: CGPoint(x: 4, y: 3), control: CGPoint(x: 2, y: 0))
            }
            .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
            .frame(width: 4, height: 4)
            
            // 右レンズ (赤)
            ZStack {
                Circle()
                    .fill(Color(red: 0.9, green: 0.1, blue: 0.15).opacity(0.85))
                    .frame(width: 11, height: 11)
                Circle()
                    .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
                    .frame(width: 14, height: 14)
            }
            
            Spacer().frame(width: 1)
            
            // 右ヒンジ
            RoundedRectangle(cornerRadius: 1)
                .fill(isSelected ? Color.white : Color.primary)
                .frame(width: 2, height: 6)
        }
        .frame(width: 38, height: 18)
    }
}

struct PolarizedGlassesView: View {
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // 左ヒンジ
            RoundedRectangle(cornerRadius: 1)
                .fill(isSelected ? Color.white : Color.primary)
                .frame(width: 2, height: 6)
            
            Spacer().frame(width: 1)
            
            // 左レンズ (偏光: 斜め45度スリット「／」)
            ZStack {
                // レンズベース (偏光フィルターのダークグレー半透明)
                Circle()
                    .fill(Color.primary.opacity(isSelected ? 0.3 : 0.15))
                    .frame(width: 11, height: 11)
                
                // 偏光スリット線「／」
                GeometryReader { geo in
                    Path { path in
                        for i in stride(from: -5, through: 15, by: 3) {
                            path.move(to: CGPoint(x: CGFloat(i), y: geo.size.height))
                            path.addLine(to: CGPoint(x: CGFloat(i + 10), y: 0))
                        }
                    }
                    .stroke(isSelected ? Color.white.opacity(0.8) : Color.primary.opacity(0.6), lineWidth: 0.8)
                }
                .frame(width: 11, height: 11)
                .clipShape(Circle())
                
                // フレーム枠
                Circle()
                    .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
                    .frame(width: 14, height: 14)
            }
            
            // ブリッジ (鼻あて)
            Path { path in
                path.move(to: CGPoint(x: 0, y: 3))
                path.addQuadCurve(to: CGPoint(x: 4, y: 3), control: CGPoint(x: 2, y: 0))
            }
            .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
            .frame(width: 4, height: 4)
            
            // 右レンズ (偏光: 斜め-45度スリット「＼」)
            ZStack {
                // レンズベース (偏光フィルターのダークグレー半透明)
                Circle()
                    .fill(Color.primary.opacity(isSelected ? 0.3 : 0.15))
                    .frame(width: 11, height: 11)
                
                // 偏光スリット線「＼」
                GeometryReader { geo in
                    Path { path in
                        for i in stride(from: -5, through: 15, by: 3) {
                            path.move(to: CGPoint(x: CGFloat(i), y: 0))
                            path.addLine(to: CGPoint(x: CGFloat(i + 10), y: geo.size.height))
                        }
                    }
                    .stroke(isSelected ? Color.white.opacity(0.8) : Color.primary.opacity(0.6), lineWidth: 0.8)
                }
                .frame(width: 11, height: 11)
                .clipShape(Circle())
                
                // フレーム枠
                Circle()
                    .stroke(isSelected ? Color.white : Color.primary, lineWidth: 1.8)
                    .frame(width: 14, height: 14)
            }
            
            Spacer().frame(width: 1)
            
            // 右ヒンジ
            RoundedRectangle(cornerRadius: 1)
                .fill(isSelected ? Color.white : Color.primary)
                .frame(width: 2, height: 6)
        }
        .frame(width: 38, height: 18)
    }
}

struct DirectionButton: View {
    let titleKey: String
    let isSelected: Bool
    let action: () -> Void
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            Text(LocalizedStringKey(titleKey))
                .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                .foregroundColor(isSelected ? .white : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity)
                .frame(height: 25)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(colors: [Color.darkBlue, Color.brightBlue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .shadow(color: Color.brightBlue.opacity(0.3), radius: 2, x: 0, y: 1)
                    } else {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.primary.opacity(isHovered ? 0.08 : 0.04))
                    }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isSelected ? Color.brightBlue : Color.clear, lineWidth: 1.0)
                }
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

/// インスペクター上部のセグメントタブボタン（縦積みアイコン＋発光グラデーション型）
struct InspectorTabButton: View {
    let titleKey: String
    let icon: String
    let darkColor: Color
    let brightColor: Color
    let shortcut: String
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .appSystemFont(size: 16, weight: .bold)
                    .foregroundColor(isSelected ? .white : brightColor.opacity(0.9))
                    .frame(height: 18)
                
                Text(LocalizedStringKey(titleKey))
                    .appSystemFont(size: 11.5, weight: .bold)
                    .foregroundColor(isSelected ? .white : .primary.opacity(0.88))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.vertical, 4)
            .padding(.horizontal, 4)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [darkColor, brightColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: brightColor.opacity(0.45), radius: 5, x: 0, y: 2)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(isHovered ? 0.11 : 0.05))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isSelected ? brightColor : Color.white.opacity(isHovered ? 0.25 : 0.12),
                        lineWidth: isSelected ? 1.5 : 1.0
                    )
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: isHovered)
        .animation(.spring(response: 0.25, dampingFraction: 0.75), value: isSelected)
        .onHover { hovering in
            isHovered = hovering
        }
        .customTooltip(String(localized: String.LocalizationValue(titleKey)) + " (\(shortcut))")
    }
}

struct InspectorGridButton: View {
    let titleKey: String
    let iconName: String?
    let ratio: CGFloat? // アスペクト比判定用 (0 = 画面サイズ, -1 = 数値入力, -2 = 元画像比率, nil = 通常システムアイコン)
    let isSelected: Bool
    let colorTheme: LinearGradient // 選択時のグラデーション (青＝グローバル、紫＝キーフレーム)
    let shadowColor: Color // 選択時の影の色
    let strokeColor: Color // 選択時の枠線の色
    let action: () -> Void
    
    @State private var isHovered = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if let ratio = ratio {
                        if ratio == 0 {
                            Image(systemName: "macbook.and.ipad")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(isSelected ? .white : .secondary)
                        } else if ratio == -1 {
                            Image(systemName: "pencil.and.ruler")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(isSelected ? .white : .secondary)
                        } else if ratio == -2 {
                            Image(systemName: "photo")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(isSelected ? .white : .secondary)
                        } else {
                            RoundedRectangle(cornerRadius: 2)
                                .stroke(isSelected ? Color.white : Color.primary.opacity(0.6), lineWidth: 1.2)
                                .background(RoundedRectangle(cornerRadius: 2).fill(isSelected ? Color.white.opacity(0.2) : Color.clear))
                                .frame(width: ratio >= 1.0 ? 16 : 16 * ratio, height: ratio >= 1.0 ? 16 / ratio : 16)
                        }
                    } else if let iconName = iconName {
                        if iconName == "eyeglasses" {
                            AnaglyphGlassesView(isSelected: isSelected)
                                .scaleEffect(0.8)
                                .frame(height: 14)
                        } else if iconName == "polarized.glasses" {
                            PolarizedGlassesView(isSelected: isSelected)
                                .scaleEffect(0.8)
                                .frame(height: 14)
                        } else {
                            Image(systemName: iconName)
                                .font(.system(size: 13, weight: .bold))
                        }
                    }
                }
                .frame(width: 20, height: 18)
                
                Text(LocalizedStringKey(titleKey))
                    .font(.system(size: 11, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.vertical, 6)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(colorTheme)
                        .shadow(color: shadowColor.opacity(0.35), radius: 3, x: 0, y: 1.5)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.primary.opacity(isHovered ? 0.08 : 0.04))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? strokeColor : Color.clear, lineWidth: 1.2)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isHovered ? 1.03 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isHovered)
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isSelected)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

extension Notification.Name {
    static let undoApplyBookmarks = Notification.Name("undoApplyBookmarks")
    static let undoApplyCameraTheta = Notification.Name("undoApplyCameraTheta")
    static let undoApplyCameraPhi = Notification.Name("undoApplyCameraPhi")
    static let undoApplyExportSwingPivot = Notification.Name("undoApplyExportSwingPivot")
}

