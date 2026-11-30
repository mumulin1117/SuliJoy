import UIKit
import simd

nonisolated struct SuliJoyLoadingPose {
    static let releaseTime = 1.53
    static let duration = 1.89
    static let width: Float = 390
    static let circle = Float.pi * 2

    var x: Float
    var yaw: Float
    var lean: Float
    var lift: Float
    var step: Float
    var stride: Float = 0
    var walkLift: Float = 0
    var grip: Float = 0
    var pull: Float = 0
    var free: Float = 0
    var rope: Float = 1
    var gather: Float
    var adjust: Float
    var exchange: Float
    var coil: Float
    var tension: Float
    var pageX: Float = width

    static func smooth(_ value: Float) -> Float {
        let clamped = min(1, max(0, value))
        return clamped * clamped * (3 - 2 * clamped)
    }

    static func mix(_ start: Float, _ end: Float, _ progress: Float) -> Float {
        start + (end - start) * progress
    }

    static func waiting(at time: TimeInterval) -> Self {
        let breath = Float(time / 3.25) * circle
        let beat = Float(time / 0.94) * circle
        let gather = smooth(Float(time / 0.54))
        let adjust = sin(beat) * (0.36 + 0.64 * gather)
        let exchange = cos(beat - 0.55) * (0.30 + 0.70 * gather)
        return Self(
            x: 210 + 2 * sin(breath - 0.32), yaw: 0.25 + 0.094 * sin(breath + 0.55),
            lean: -0.012 + 0.03 * sin(breath), lift: 1.6 + 0.78 * sin(breath) + 0.75 * exchange,
            step: Float(time / 3.25), gather: gather, adjust: adjust, exchange: exchange,
            coil: 0.96 + 0.068 * exchange, tension: 0.062 + 0.026 * exchange
        )
    }

    func pulling(at time: TimeInterval) -> Self {
        let turn = Self.smooth(Float(time / 0.34))
        let take = Self.smooth(Float(time / 0.27))
        let progress = min(1, max(0, Float((time - 0.21) / (Self.releaseTime - 0.21))))
        let travel = 0.43 * Self.smooth(progress / 0.57) + 0.57 * Self.smooth((progress - 0.43) / 0.57)
        let tug = sin(.pi * progress) * (0.37 + 0.63 * pow(sin(Self.circle * progress - 0.48), 2))
        let release = Self.smooth(Float((time - Self.releaseTime) / (Self.duration - Self.releaseTime)))
        let poseStep = step + progress * 2.8 + Float(max(0, time - Self.releaseTime) * 2.8)
        return Self(
            x: Self.mix(Self.mix(x, 215, turn) - 174 * travel, -48, release),
            yaw: Self.mix(yaw, -2.46, turn) - 0.10 * tug + 0.32 * release,
            lean: Self.mix(lean, 0.13, turn) + 0.145 * tug - 0.18 * release,
            lift: Self.mix(lift, 0.8, turn) - 2.7 * tug + (2 * tug + 2.2 * release) * sin(poseStep * Self.circle * 2),
            step: poseStep, stride: 13 * travel + 12 * tug + 9 * release,
            walkLift: 2 * travel + 8 * tug + 8 * release, grip: turn * (1 - release),
            pull: tug, free: release, rope: 1 - Self.smooth(Float((time - Self.releaseTime) / 0.24)),
            gather: Self.mix(gather, 1, take), adjust: adjust * (1 - turn), exchange: exchange * (1 - turn),
            coil: coil * (1 - take), tension: Self.mix(Self.mix(tension, 1, take), 0.14, release),
            pageX: Self.width * (1 - travel)
        )
    }

    struct Arm {
        let side: Float
        let elbow: SIMD3<Float>
        let hand: SIMD3<Float>
    }

    var arms: [Arm] {
        [-Float(1), 1].map { side in
            let swing = sin(step * Self.circle + (side > 0 ? .pi : 0))
            let elbowReady: SIMD3<Float>
            let handReady: SIMD3<Float>
            if side > 0 {
                elbowReady = [22 + 1.4 * exchange, 67 + 6 * gather + 2 * adjust, 12]
                handReady = [20 + 4.1 * adjust, 57 + 21 * gather + 4.4 * exchange, 25 + 2 * gather + 2.2 * adjust]
            } else {
                elbowReady = [-5 + 2 * gather, 65 + 4 * gather - 1.7 * adjust, 13]
                handReady = [8 - 3.65 * adjust, 60 + 14 * gather - 3.8 * exchange, 26 - 2.85 * adjust]
            }
            let elbowPull = SIMD3<Float>(side * 15.6 + 3, 78 + 1.6 * pull, -15)
            let handPull = SIMD3<Float>(side * 7.4 + 4, 80 + 3.2 * pull, -28 + 3 * pull)
            let elbowRest = SIMD3<Float>(side * 20, 70, swing * 8)
            let handRest = SIMD3<Float>(side * 18, 58 + 4 * abs(swing), swing * 14)
            let elbow = simd_mix(simd_mix(elbowReady, elbowPull, SIMD3(repeating: grip)), elbowRest, SIMD3(repeating: free))
            let hand = simd_mix(simd_mix(handReady, handPull, SIMD3(repeating: grip)), handRest, SIMD3(repeating: free))
            return Arm(side: side, elbow: elbow, hand: hand)
        }
    }
}

struct SuliJoyLoadingStage {
    let width: Float
    let height: Float
    let unit: Float
    let ground: Float
    let origin: SIMD3<Float>
    let rotation: simd_float3x3

    init(size: CGSize, safeBottom: CGFloat, pose: SuliJoyLoadingPose) {
        width = Float(size.width)
        height = Float(size.height)
        // 短屏优先保留 Logo 下方空间，横屏保持人物比例。
        unit = min(width / SuliJoyLoadingPose.width, height / 844)
        let footInset = max(Float(safeBottom) + 24 * unit, 113 * unit)
        ground = height - footInset
        origin = [width * pose.x / SuliJoyLoadingPose.width, footInset + pose.lift * unit, 0]
        rotation = Self.rotateY(pose.yaw) * Self.rotateZ(pose.lean)
    }

    var scale: Float { 1.13 * unit }
    var camera: SIMD4<Float> { [width, height, height - ground + 41 * unit, 1100 * unit] }

    func world(_ point: SIMD3<Float>) -> SIMD3<Float> { origin + rotation * point * scale }

    func project(_ point: SIMD3<Float>) -> CGPoint {
        let factor = camera.w / (camera.w - point.z)
        let x = width / 2 + (point.x - width / 2) * factor
        let y = height - (camera.z + (point.y - camera.z) * factor)
        return CGPoint(x: CGFloat(x), y: CGFloat(y))
    }

    static func rotateX(_ angle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([1, 0, 0], [0, cos(angle), sin(angle)], [0, -sin(angle), cos(angle)]))
    }

    static func rotateY(_ angle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([cos(angle), 0, -sin(angle)], [0, 1, 0], [sin(angle), 0, cos(angle)]))
    }

    static func rotateZ(_ angle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([cos(angle), sin(angle), 0], [-sin(angle), cos(angle), 0], [0, 0, 1]))
    }
}
