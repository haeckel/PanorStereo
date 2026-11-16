import Foundation
import Metal
import SwiftUI
import simd

public struct MetalViewportDescriptor {
    public var viewport: MTLViewport
    public var projectionMatrix: simd_float4x4
    public var viewMatrix: simd_float4x4
    public var screenSize: SIMD2<Int>

    public init(viewport: MTLViewport, projectionMatrix: simd_float4x4, viewMatrix: simd_float4x4, screenSize: SIMD2<Int>) {
        self.viewport = viewport
        self.projectionMatrix = projectionMatrix
        self.viewMatrix = viewMatrix
        self.screenSize = screenSize
    }
}

public struct MetalLightingParameters {
    public var enabled: Bool
    public var lightDirection: SIMD3<Float>
    public var lightIntensity: Float
    public var ambientIntensity: Float
    public var shadowContrast: Float

    public init(enabled: Bool = false,
                lightDirection: SIMD3<Float> = SIMD3<Float>(0, 1, 0),
                lightIntensity: Float = 2.10,
                ambientIntensity: Float = 2.20,
                shadowContrast: Float = 2.0) {
        self.enabled = enabled
        self.lightDirection = lightDirection
        self.lightIntensity = lightIntensity
        self.ambientIntensity = ambientIntensity
        self.shadowContrast = shadowContrast
    }
}

public struct MetalDepthModeParameters {
    public var near: Float
    public var far: Float

    public init(near: Float, far: Float) {
        self.near = near
        self.far = far
    }
}

enum MetalSceneConstants {
    static let maxSimultaneousRenders = 3
    static let rotationPerSecond = Angle(degrees: 7)
    static let rotationAxis = SIMD3<Float>(0, 1, 0)
    static let fovy = Angle(degrees: 35)
    static let modelCenterZ: Float = -3.0
    static let farZ: Float = 1000.0

    // Orbit controls
    static let minOrbitDistance: Float = 0.5
    static let maxOrbitDistance: Float = 40.0
    static let orbitPitchLimit = Angle(degrees: 89)
    static let orbitPanSensitivity: Float = 0.01

    static let orbitScrollZoomSensitivity: Float = 0.99
    static let panArrowKeyStep: Float = 30.0

    // Stereo rendering
    static let defaultEyeSeparation: Float = 0.065
    static let defaultFocusDistance: Float = 3.0
}
