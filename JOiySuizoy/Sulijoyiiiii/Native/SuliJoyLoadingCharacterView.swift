import Metal
import QuartzCore
import UIKit
import simd

final class SuliJoyLoadingCharacterView: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }

    nonisolated private struct Mesh {
        let vertices: MTLBuffer
        let indices: MTLBuffer
        let count: Int

        init?(device: MTLDevice, columns: Int, rows: Int, sample: (Float, Float) -> (SIMD3<Float>, SIMD3<Float>)) {
            var vertices: [Float] = []
            var indices: [UInt16] = []
            for row in 0...rows {
                for column in 0...columns {
                    let u = Float(column) / Float(columns)
                    let v = Float(row) / Float(rows)
                    let (point, normal) = sample(u, v)
                    vertices.append(contentsOf: [point.x, point.y, point.z, normal.x, normal.y, normal.z, u, v])
                    if row < rows, column < columns {
                        let first = UInt16(row * (columns + 1) + column)
                        let next = first + UInt16(columns + 1)
                        indices.append(contentsOf: [first, next, first + 1, first + 1, next, next + 1])
                    }
                }
            }
            guard let vertexBuffer = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<Float>.stride),
                  let indexBuffer = device.makeBuffer(bytes: indices, length: indices.count * MemoryLayout<UInt16>.stride)
            else { return nil }
            self.vertices = vertexBuffer
            self.indices = indexBuffer
            count = indices.count
        }
    }

    nonisolated private enum Shape: CaseIterable { case round, cloth, box, ring, piping, band, smile, teeth }

    private enum Material: CaseIterable {
        case skin, blush, shorts, hem, shirt, placket, lining, sole, sandal, straw, weave
        case bronze, hatBand, hair, curl, glasses, rim, pearl, petal, petalDark, lip, teeth

        var parameters: (UInt32, Float, Float) {
            switch self {
            case .skin: (0xd59469, 0.13, 0)
            case .blush: (0xdd8c64, 0.02, 0)
            case .shorts: (0x87ad88, 0, 0)
            case .hem: (0xb5c994, 0, 0)
            case .shirt: (0xe96c4e, 0.03, 2)
            case .placket: (0xd55e47, 0, 0)
            case .lining: (0xf9e0a7, 0, 0)
            case .sole: (0x845040, 0, 0)
            case .sandal: (0xe4b678, 0.16, 0)
            case .straw: (0xe8b35f, 0.08, 1)
            case .weave: (0xd29c58, 0.04, 1)
            case .bronze: (0x9e603c, 0.14, 0)
            case .hatBand: (0xab583a, 0, 0)
            case .hair: (0x382826, 0.22, 3)
            case .curl: (0x4b332d, 0.21, 3)
            case .glasses: (0x332e26, 0.74, 0)
            case .rim: (0xcc8d43, 0.5, 0)
            case .pearl: (0xffdca0, 0.61, 0)
            case .petal: (0xf97b61, 0.09, 0)
            case .petalDark: (0xcc5e4c, 0.07, 0)
            case .lip: (0x773630, 0.09, 0)
            case .teeth: (0xfff0d5, 0.14, 0)
            }
        }
    }

    // 各字段固定为 16 字节，与 Metal 的 SuliJoyPart 布局一致。
    private struct Part {
        let axisX, axisY, axisZ: SIMD4<Float>
        let normalX, normalY, normalZ: SIMD4<Float>
        let origin, camera, paintColor, surface: SIMD4<Float>
    }

    private struct Renderer: @unchecked Sendable {
        let device: MTLDevice
        let queue: MTLCommandQueue
        let pipeline: MTLRenderPipelineState
        let depth: MTLDepthStencilState
        let meshes: [Shape: Mesh]
    }

    private static let preparation = Task.detached(priority: .userInitiated) { prepareRenderer() }
    private var renderer: Renderer?
    private let still = UIImageView(frame: .zero)
    private var depthTexture: MTLTexture?
    private var metalLayer: CAMetalLayer { layer as! CAMetalLayer }
    private let materials = Dictionary(uniqueKeysWithValues: Material.allCases.map { material in
        let (hex, finish, motif) = material.parameters
        let color = SIMD4<Float>(Float(hex >> 16), Float((hex >> 8) & 255), Float(hex & 255), 255) / 255
        return (material, (color, SIMD4(finish, motif, 0, 0)))
    })

    var isPrepared: Bool { renderer != nil && depthTexture != nil }
    private(set) var isUnavailable = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        metalLayer.isOpaque = false
        metalLayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        still.image = UIImage(named: "SuliJoyLoadingStill")
        still.isUserInteractionEnabled = false
        addSubview(still)
        // 启动画面立即显示定稿首帧，Metal 准备完成后从同一姿势接续。
        Task { [weak self] in
            let prepared = await Self.preparation.value
            guard let self else { return }
            guard let renderer = prepared else {
                self.isUnavailable = true
                return
            }
            self.renderer = renderer
            self.metalLayer.device = renderer.device
            self.metalLayer.pixelFormat = .bgra8Unorm
            self.setNeedsLayout()
        }
    }

    nonisolated private static func prepareRenderer() -> Renderer? {
        guard let device = MTLCreateSystemDefaultDevice(),
              let library = try? device.makeLibrary(source: SuliJoyLoadingCharacterShader.source, options: nil),
              let vertex = library.makeFunction(name: "sulijoyLoadingVertex"),
              let fragment = library.makeFunction(name: "sulijoyLoadingFragment"),
              let queue = device.makeCommandQueue() else { return nil }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertex
        descriptor.fragmentFunction = fragment
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        descriptor.depthAttachmentPixelFormat = .depth32Float
        let depthDescriptor = MTLDepthStencilDescriptor()
        depthDescriptor.depthCompareFunction = .less
        depthDescriptor.isDepthWriteEnabled = true
        guard let pipeline = try? device.makeRenderPipelineState(descriptor: descriptor),
              let depth = device.makeDepthStencilState(descriptor: depthDescriptor) else { return nil }
        var meshes: [Shape: Mesh] = [:]
        for shape in Shape.allCases {
            guard let mesh = build(shape, device: device) else { return nil }
            meshes[shape] = mesh
        }
        return Renderer(device: device, queue: queue, pipeline: pipeline, depth: depth, meshes: meshes)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        if !still.isHidden, bounds.width > 0, bounds.height > 0 {
            // 在首次布局定位首帧，避免首个动画回调前按原图尺寸显示在左上角。
            let stage = SuliJoyLoadingStage(size: bounds.size, safeBottom: safeAreaInsets.bottom, pose: .waiting(at: 0))
            positionStill(on: stage)
        }
        guard let renderer else { return }
        let scale = min(window?.screen.scale ?? contentScaleFactor, 2)
        let size = CGSize(width: (bounds.width * scale).rounded(.up), height: (bounds.height * scale).rounded(.up))
        guard size.width > 0, size.height > 0, metalLayer.drawableSize != size || depthTexture == nil else { return }
        metalLayer.drawableSize = size
        let target = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float, width: Int(size.width), height: Int(size.height), mipmapped: false
        )
        target.storageMode = .private
        target.usage = .renderTarget
        depthTexture = renderer.device.makeTexture(descriptor: target)
    }

    func render(_ pose: SuliJoyLoadingPose, stage: SuliJoyLoadingStage, arms: [SuliJoyLoadingPose.Arm]) {
        if !still.isHidden { positionStill(on: stage) }
        guard window != nil, let renderer, let depthTexture,
              let drawable = metalLayer.nextDrawable(), let commands = renderer.queue.makeCommandBuffer() else { return }
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = drawable.texture
        pass.colorAttachments[0].loadAction = .clear
        pass.colorAttachments[0].storeAction = .store
        pass.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0)
        pass.depthAttachment.texture = depthTexture
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.storeAction = .dontCare
        pass.depthAttachment.clearDepth = 1
        guard let encoder = commands.makeRenderCommandEncoder(descriptor: pass) else { return }
        encoder.setRenderPipelineState(renderer.pipeline)
        encoder.setDepthStencilState(renderer.depth)
        drawCharacter(pose, stage: stage, arms: arms, meshes: renderer.meshes, encoder: encoder)
        encoder.endEncoding()
        // 首帧提交给 Core Animation 时一起移开静态姿势。
        if !still.isHidden {
            commands.addCompletedHandler { [weak self] command in
                guard command.status == .completed else { return }
                Task { @MainActor [weak self] in self?.still.isHidden = true }
            }
        }
        commands.present(drawable)
        commands.commit()
    }

    private func positionStill(on stage: SuliJoyLoadingStage) {
        let unit = CGFloat(stage.unit)
        still.frame = CGRect(
            x: CGFloat(stage.origin.x) - 46.37 * unit,
            y: CGFloat(stage.ground) - 186 * unit, width: 95 * unit, height: 191 * unit
        )
    }

    nonisolated private static func build(_ shape: Shape, device: MTLDevice) -> Mesh? {
        switch shape {
        case .smile, .teeth:
            return Mesh(device: device, columns: 28, rows: 6) { u, v in
                let teeth = shape == .teeth
                let x = (u - 0.5) * (teeth ? 10.6 : 14.5)
                let arch = pow(x / 7.25, 2)
                let taper = pow(max(0, sin(.pi * u)), 0.86)
                let y = 0.65 + 2.9 * arch - (teeth ? 0.37 + 1.75 * v * taper : 5 * v * taper)
                let z = 1.86 - 0.89 * arch + (teeth ? 0.27 : 0.13 * sin(.pi * v))
                return ([x, y, z], [x * 0.04, 0.045, 1])
            }
        case .ring, .piping, .band:
            let tube: Float = shape == .ring ? 0.108 : shape == .piping ? 0.035 : 0.073
            return Mesh(device: device, columns: 42, rows: 9) { u, v in
                let angle = u * SuliJoyLoadingPose.circle
                let cross = v * SuliJoyLoadingPose.circle
                let radius = 1 + tube * cos(cross)
                return (
                    [radius * cos(angle), tube * sin(cross), radius * sin(angle)],
                    [cos(angle) * cos(cross), sin(cross), sin(angle) * cos(cross)]
                )
            }
        case .round, .cloth, .box:
            let exponent: Float = shape == .round ? 1 : shape == .cloth ? 0.67 : 0.51
            return Mesh(device: device, columns: 28, rows: 20) { u, v in
                let theta = u * SuliJoyLoadingPose.circle
                let latitude = (v - 0.5) * Float.pi
                func signedPower(_ amount: Float, _ power: Float) -> Float {
                    copysign(pow(abs(amount), power), amount)
                }
                let x = signedPower(cos(latitude) * sin(theta), exponent)
                let y = signedPower(sin(latitude), exponent)
                let z = signedPower(cos(latitude) * cos(theta), exponent)
                let normalPower = 2 / exponent - 1
                return ([x, y, z], [signedPower(x, normalPower), signedPower(y, normalPower), signedPower(z, normalPower)])
            }
        }
    }

    private func drawCharacter(
        _ pose: SuliJoyLoadingPose, stage: SuliJoyLoadingStage, arms: [SuliJoyLoadingPose.Arm],
        meshes: [Shape: Mesh], encoder: MTLRenderCommandEncoder
    ) {
        typealias Rotation = SuliJoyLoadingStage
        typealias Vector = SIMD3<Float>
        func part(_ geometry: Shape, _ center: Vector, _ size: Vector, _ material: Material, _ turn: simd_float3x3 = matrix_identity_float3x3) {
            guard let mesh = meshes[geometry], let (color, surface) = materials[material] else { return }
            let rotation = stage.rotation * turn
            let size = size * stage.scale
            let (x, y, z) = rotation.columns
            var data = Part(
                axisX: SIMD4(x * size.x, 0), axisY: SIMD4(y * size.y, 0), axisZ: SIMD4(z * size.z, 0),
                normalX: SIMD4(x / size.x, 0), normalY: SIMD4(y / size.y, 0), normalZ: SIMD4(z / size.z, 0),
                origin: SIMD4(stage.world(center), 0), camera: stage.camera, paintColor: color, surface: surface
            )
            encoder.setVertexBuffer(mesh.vertices, offset: 0, index: 0)
            encoder.setVertexBytes(&data, length: MemoryLayout<Part>.stride, index: 1)
            encoder.setFragmentBytes(&data, length: MemoryLayout<Part>.stride, index: 1)
            encoder.drawIndexedPrimitives(type: .triangle, indexCount: mesh.count, indexType: .uint16, indexBuffer: mesh.indices, indexBufferOffset: 0)
        }

        func link(_ from: Vector, _ to: Vector, _ width: Float, _ depth: Float, _ material: Material, _ geometry: Shape = .round) {
            let delta = to - from
            let length = simd_length(delta)
            guard length > 0.001 else { return }
            let y = delta / length
            let reference: Vector = abs(y.z) < 0.92 ? [0, 0, 1] : [1, 0, 0]
            let x = simd_normalize(simd_cross(y, reference))
            let basis = simd_float3x3(columns: (x, y, simd_cross(x, y)))
            part(geometry, (from + to) * 0.5, [width, length * 0.5 + width * 0.58, depth], material, basis)
        }

        for side: Float in [-1, 1] {
            let phase = (pose.step + (side > 0 ? 0.5 : 0)) * SuliJoyLoadingPose.circle
            let raised = max(0, sin(phase)) * pose.walkLift
            let z = SuliJoyLoadingPose.mix(cos(phase) * pose.stride, side * 5, pose.grip * 0.25)
            let hip: Vector = [side * 9, 52, 1]
            let knee: Vector = [side * 8, 33 + raised * 0.43, z * 0.48 + 7]
            let ankle: Vector = [side * 9, 9 + raised, z]
            link(hip, knee, 6.1, 6.2, .skin, .cloth)
            link(knee, ankle, 4.95, 5.6, .skin, .cloth)
            part(.cloth, [side * 9, 5 + raised, z + 4], [6.4, 3.3, 10.1], .sole)
            part(.cloth, [side * 9, 7 + raised, z + 4], [6.05, 3.25, 9.1], .sandal)
            link([side * 9 - 4, 9 + raised, z + 2], [side * 9 + 4, 9 + raised, z + 6], 1.23, 1.6, .lining)
            part(.cloth, [side * 8.4, 50, z * 0.18], [10, 11.6, 12], .shorts, Rotation.rotateX(z * 0.013))
            part(.cloth, [side * 8.6, 43.4, z * 0.23], [9.3, 2.25, 10.2], .hem, Rotation.rotateX(z * 0.014))
        }

        part(.cloth, [0, 57, 0], [16.8, 10.8, 12.7], .shorts)
        part(.cloth, [0, 78, 0], [17.8, 19.6, 12.6], .shirt)
        part(.round, [0, 91, 1], [17.4, 9.7, 11.8], .shirt)
        part(.cloth, [0, 78, 11.7], [6.5, 15.1, 2.9], .lining)
        link([-5.4, 91, 13.1], [-7.1, 70, 13.1], 1.55, 1.15, .placket)
        link([5.5, 93, 13.3], [6.6, 69, 13.6], 1.42, 1.1, .placket)
        for side: Float in [-1, 1] {
            link([side * 12, 95, 8], [side * 4, 89, 14.6], 2.4, 1.5, .shirt, .cloth)
        }
        part(.round, [0, 99, 0.8], [6.9, 7.3, 6.6], .skin)

        for arm in arms {
            let shoulder: Vector = [arm.side * 16.1, 88.4, 0]
            let seam = shoulder + (arm.elbow - shoulder) * 0.42
            link(shoulder, seam, 6.75, 6.42, .shirt, .cloth)
            link(seam, arm.elbow, 4, 4.2, .skin, .cloth)
            link(arm.elbow, arm.hand, 3.6, 3.9, .skin, .cloth)
            part(.round, arm.hand, [4.45, 4.3, 3.9], .skin)
            part(.round, arm.hand + [1.9, 1.4, 1.7], [1.9, 2.35, 2.2], .blush)
        }

        let sway = 0.13 * sin(pose.step * SuliJoyLoadingPose.circle - 0.4) * (1 - pose.grip)
        let bagTurn = Rotation.rotateZ(-0.16 + sway) * Rotation.rotateX(0.1)
        let bag: Vector = [18.6, 53, -9.8]
        let strap: [[Vector]] = [
            [[-12, 94, 8], [-8, 88, 13], [1, 77, 15], [11, 66, 12], [19, 55, 2], bag],
            [[-12, 94, 8], [-13.5, 91, -5], [-7, 83, -12], [3, 72, -14], [12, 60, -13], bag]
        ]
        for side in strap {
            for (start, end) in zip(side, side.dropFirst()) { link(start, end, 1.3, 1.35, .bronze) }
        }
        part(.box, bag, [10, 9.7, 6.15], .weave, bagTurn)
        part(.cloth, bag + [0, 7.5, 0], [10.6, 1.45, 6.3], .bronze, bagTurn)
        for z: Float in [-5.3, 5.3] {
            part(.ring, bag + [0, 11, z], [5.1, 4.1, 0.88], .bronze, bagTurn * Rotation.rotateX(.pi / 2))
        }

        let nod = (0.062 * sin(pose.step * SuliJoyLoadingPose.circle + 0.35) + 0.034 * pose.exchange) * (1 - pose.grip)
        let headTurn = Rotation.rotateY(0.095 * (1 - pose.grip)) * Rotation.rotateZ(nod + 0.072 * pose.grip)
        let neck: Vector = [0, 114, 1.8]
        func head(_ geometry: Shape, _ center: Vector, _ size: Vector, _ material: Material, _ turn: simd_float3x3 = matrix_identity_float3x3) {
            part(geometry, neck + headTurn * center, size, material, headTurn * turn)
        }
        part(.round, neck + headTurn * [0, 0, -4], [21.9, 22.1, 16.4], .hair, headTurn)
        head(.round, [0, -2.8, 4.4], [18.8, 17.8, 15.5], .skin)
        head(.round, [0, -11.2, 9], [12.3, 8.6, 10.5], .skin)
        for side: Float in [-1, 1] {
            head(.round, [side * 18.2, -5.6, 4.5], [3.8, 5.6, 3.5], .blush)
            head(.ring, [side * 19.4, -10.2, 5.7], [2.67, 2.66, 2.67], .pearl, Rotation.rotateX(.pi / 2))
            for index in 0..<3 {
                let strand = Float(index)
                let origin: Vector = [side * (7.4 + 4.1 * strand), -6.8 + 1.2 * sin(strand), -13 + 1.7 * strand]
                head(.round, origin, [4.8, 13.3 - strand * 0.52, 5.25], index == 1 ? .curl : .hair,
                     Rotation.rotateZ(side * (0.17 + strand * 0.064)))
            }
            head(.round, [side * 18.1, -4.6, -4.7], [5.2, 12.8, 7.6], .hair, Rotation.rotateZ(side * 0.25))
            head(.round, [side * 17, -13.5, -6.2], [6.05, 6.5, 7.7], .curl, Rotation.rotateZ(side * 0.25))
            head(.round, [side * 10.8, -6.6, 16.9], [3.45, 2.45, 1.52], .blush)
            head(.round, [side * 9.9, 5.6, 16.55], [3.65, 0.85, 1], .curl, Rotation.rotateZ(-side * 0.19))
            let lens = Rotation.rotateY(side * 0.18) * Rotation.rotateZ(-side * 0.08)
            head(.box, [side * 8.1, -0.1, 17.3], [7, 4.9, 1.52], .rim, lens)
            head(.box, [side * 8.1, -0.05, 18.05], [6.48, 4.37, 1.38], .glasses, lens)
            head(.round, [side * 4.2, 1.8, 19], [1.27, 0.49, 0.4], .pearl, Rotation.rotateZ(-0.42))
        }
        head(.cloth, [0, 0.8, 17.95], [2.35, 0.75, 0.95], .rim)
        head(.round, [0, -5.9, 18.25], [2.8, 2.15, 2.4], .skin)
        head(.smile, [0.15, -9.9, 18.1], [1, 1, 1], .lip)
        head(.teeth, [0.15, -9.9, 18.1], [1, 1, 1], .teeth)
        head(.round, [-7, 12.1, 8.4], [12, 4.4, 10.3], .hair, Rotation.rotateZ(0.36))
        head(.round, [9, 10.8, 7.9], [10.2, 4.4, 10.1], .curl, Rotation.rotateZ(-0.43))

        let hat = Rotation.rotateX(0.115) * Rotation.rotateZ(-0.106 + 0.026 * pose.adjust * (1 - pose.grip))
        let brim: Vector = [0, 16.8, -1.1]
        head(.round, brim, [29.7, 2.45, 25.3], .straw, hat)
        head(.piping, brim, [28.7, 2.7, 24.35], .bronze, hat)
        head(.round, [0.25, 21.1, -1.6], [18.15, 9.6, 16.7], .straw, hat)
        head(.band, [0, 18.7, -1.45], [17.25, 9, 15.5], .hatBand, hat)
        head(.piping, [0, 19.7, -1.45], [17.1, 5, 15.4], .pearl, hat)
        let flower: Vector = [-13.8, 20.6, 12.5]
        for index in 0..<5 {
            let angle = Float(index) * SuliJoyLoadingPose.circle / 5
            let petal: Vector = [cos(angle) * 2.2, sin(angle) * 2.25, 0.9]
            head(.round, flower + petal, [2.5, 2.4, 1.25], index.isMultiple(of: 2) ? .petal : .petalDark, Rotation.rotateZ(angle))
        }
        head(.round, flower + [0, 0, 2], [1.4, 1.4, 0.95], .pearl)
    }
}
