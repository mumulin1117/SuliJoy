import Metal
import QuartzCore
import UIKit
import simd

final class ReefMotionScene: UIView {
    override class var layerClass: AnyClass { CAMetalLayer.self }

    nonisolated private struct ReefTabChromeMeasure {
        let removalTap: MTLBuffer
        let shellCargo: MTLBuffer
        let suggestionCount: Int

        init?(reefHeight: MTLDevice, reefSymbol: Int, growShellCoveRows: Int, shoreState: (Float, Float) -> (SIMD3<Float>, SIMD3<Float>)) {
            var removalTap: [Float] = []
            var shellCargo: [UInt16] = []
            for tideActionRow in 0...growShellCoveRows {
                for fieldColumn in 0...reefSymbol {
                    let shoreReply = Float(fieldColumn) / Float(reefSymbol)
                    let shoreEntry = Float(tideActionRow) / Float(growShellCoveRows)
                    let (shoreAnchor, tideClock) = shoreState(shoreReply, shoreEntry)
                    removalTap.append(contentsOf: [shoreAnchor.x, shoreAnchor.y, shoreAnchor.z, tideClock.x, tideClock.y, tideClock.z, shoreReply, shoreEntry])
                    if tideActionRow < growShellCoveRows, fieldColumn < reefSymbol {
                        let reefTallies = UInt16(tideActionRow * (reefSymbol + 1) + fieldColumn)
                        let shorelineNextControl = reefTallies + UInt16(reefSymbol + 1)
                        shellCargo.append(contentsOf: [reefTallies, shorelineNextControl, reefTallies + 1, reefTallies + 1, shorelineNextControl, shorelineNextControl + 1])
                    }
                }
            }
            guard let shortageVeil = reefHeight.makeBuffer(bytes: removalTap, length: removalTap.count * MemoryLayout<Float>.stride),
                  let reefIndex = reefHeight.makeBuffer(bytes: shellCargo, length: shellCargo.count * MemoryLayout<UInt16>.stride)
            else { return nil }
            self.removalTap = shortageVeil
            self.shellCargo = reefIndex
            suggestionCount = shellCargo.count
        }
    }

    nonisolated private enum PearlTileMetric: CaseIterable { case resortEase, quietShelf, moments, ringWidth, sunsetRush, reefMotion, bottomInset, returnControl }

    private enum PearlTileScene: CaseIterable {
        case shoreDayText, backedOut, shortsNav, flowyHem, linenVest, tideState, iapRecharge, tideMark, reefReplies, beachBlazer, weaveShellCard
        case bronzeBuckleRelief, strawHat, hasReefMedia, ringPath, tideClosed, reefEchoName, openPearlVault, coastalPick, lagoonHue, reefAddGlyph, returnControl

        var reefFilter: (UInt32, Float, Float) {
            switch self {
            case .shoreDayText: (0xd59469, 0.13, 0)
            case .backedOut: (0xdd8c64, 0.02, 0)
            case .shortsNav: (0x87ad88, 0, 0)
            case .flowyHem: (0xb5c994, 0, 0)
            case .linenVest: (0xe96c4e, 0.03, 2)
            case .tideState: (0xd55e47, 0, 0)
            case .iapRecharge: (0xf9e0a7, 0, 0)
            case .tideMark: (0x845040, 0, 0)
            case .reefReplies: (0xe4b678, 0.16, 0)
            case .beachBlazer: (0xe8b35f, 0.08, 1)
            case .weaveShellCard: (0xd29c58, 0.04, 1)
            case .bronzeBuckleRelief: (0x9e603c, 0.14, 0)
            case .strawHat: (0xab583a, 0, 0)
            case .hasReefMedia: (0x382826, 0.22, 3)
            case .ringPath: (0x4b332d, 0.21, 3)
            case .tideClosed: (0x332e26, 0.74, 0)
            case .reefEchoName: (0xcc8d43, 0.5, 0)
            case .openPearlVault: (0xffdca0, 0.61, 0)
            case .coastalPick: (0xf97b61, 0.09, 0)
            case .lagoonHue: (0xcc5e4c, 0.07, 0)
            case .reefAddGlyph: (0x773630, 0.09, 0)
            case .returnControl: (0xfff0d5, 0.14, 0)
            }
        }
    }

    // 各字段固定为 16 字节，与 Metal 的 SuliJoyPart 布局一致。
    private struct ShoreMomentCellMetric {
        let waveButton, raglanEase, mediaRatio: SIMD4<Float>
        let shellWidth, heroRadius, returnSize: SIMD4<Float>
        let localPacks, cameraPhrase, lagoonRingColor, prepareLagoonRadioSurface: SIMD4<Float>
    }

    private struct ShoreFeedScene: @unchecked Sendable {
        let reefHeight: MTLDevice
        let actionTop: MTLCommandQueue
        let canvasTote: MTLRenderPipelineState
        let engravingStrokeDepth: MTLDepthStencilState
        let reefTable: [PearlTileMetric: ReefTabChromeMeasure]
    }

    private static let waveOverlay = Task.detached(priority: .userInitiated) { prepareShellGemPillShell() }
    private var crownTitle: ShoreFeedScene?
    private let reefStillView = UIImageView(frame: .zero)
    private var crochetTexture: MTLTexture?
    private var kaftanLayer: CAMetalLayer { layer as! CAMetalLayer }
    private let removeSize = Dictionary(uniqueKeysWithValues: PearlTileScene.allCases.map { ensembleMaterialContrast in
        let (shellHeight, finishBottom, tropicalMotif) = ensembleMaterialContrast.reefFilter
        let oceanPalette = SIMD4<Float>(Float(shellHeight >> 16), Float((shellHeight >> 8) & 255), Float(shellHeight & 255), 255) / 255
        return (ensembleMaterialContrast, (oceanPalette, SIMD4(finishBottom, tropicalMotif, 0, 0)))
    })

    var isTideHidden: Bool { crownTitle != nil && crochetTexture != nil }
    private(set) var isReefFlagged = false

    override init(frame reefCGFrame: CGRect) {
        super.init(frame: reefCGFrame)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
        kaftanLayer.isOpaque = false
        kaftanLayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
        reefStillView.image = UIImage(named: "SuliJoyLoadingStill")
        reefStillView.isUserInteractionEnabled = false
        addSubview(reefStillView)
        // 启动画面立即显示定稿首帧，Metal 准备完成后从同一姿势接续。
        Task { [weak self] in
            let searchSide = await Self.waveOverlay.value
            guard let self else { return }
            guard let crownTitle = searchSide else {
                self.isReefFlagged = true
                return
            }
            self.crownTitle = crownTitle
            self.kaftanLayer.device = crownTitle.reefHeight
            self.kaftanLayer.pixelFormat = .bgra8Unorm
            self.setNeedsLayout()
        }
    }

    nonisolated private static func prepareShellGemPillShell() -> ShoreFeedScene? {
        guard let reefHeight = MTLCreateSystemDefaultDevice(),
              let tideScroll = try? reefHeight.makeLibrary(source: ReefMotionMetric.islandShelf, options: nil),
              let imageCorner = tideScroll.makeFunction(name: "sulijoyLoadingVertex"),
              let reefGallery = tideScroll.makeFunction(name: "sulijoyLoadingFragment"),
              let actionTop = reefHeight.makeCommandQueue() else { return nil }
        let collageTop = MTLRenderPipelineDescriptor()
        collageTop.vertexFunction = imageCorner
        collageTop.fragmentFunction = reefGallery
        collageTop.colorAttachments[0].pixelFormat = .bgra8Unorm
        collageTop.depthAttachmentPixelFormat = .depth32Float
        let duskChromaticDepth = MTLDepthStencilDescriptor()
        duskChromaticDepth.depthCompareFunction = .less
        duskChromaticDepth.isDepthWriteEnabled = true
        guard let canvasTote = try? reefHeight.makeRenderPipelineState(descriptor: collageTop),
              let engravingStrokeDepth = reefHeight.makeDepthStencilState(descriptor: duskChromaticDepth) else { return nil }
        var reefTable: [PearlTileMetric: ReefTabChromeMeasure] = [:]
        for shapeReefPoster in PearlTileMetric.allCases {
            guard let shoreDetail = buildShoreReportReef(shapeReefPoster, reefHeight: reefHeight) else { return nil }
            reefTable[shapeReefPoster] = shoreDetail
        }
        return ShoreFeedScene(reefHeight: reefHeight, actionTop: actionTop, canvasTote: canvasTote, engravingStrokeDepth: engravingStrokeDepth, reefTable: reefTable)
    }

    required init?(coder reefReply: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        if !reefStillView.isHidden, bounds.width > 0, bounds.height > 0 {
            // 在首次布局定位首帧，避免首个动画回调前按原图尺寸显示在左上角。
            let blueprint = ReefTabCoveBlueprint(coveSize: bounds.size, fieldBottom: safeAreaInsets.bottom, motionPulseButton: .shoreView(waveCreatedAt: 0))
            carveReefStillFrame(onHarborFlag: blueprint)
        }
        guard let crownTitle else { return }
        let gemScale = min(window?.screen.scale ?? contentScaleFactor, 2)
        let coveSize = CGSize(width: (bounds.width * gemScale).rounded(.up), height: (bounds.height * gemScale).rounded(.up))
        guard coveSize.width > 0, coveSize.height > 0, kaftanLayer.drawableSize != coveSize || crochetTexture == nil else { return }
        kaftanLayer.drawableSize = coveSize
        let stylistCard = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .depth32Float, width: Int(coveSize.width), height: Int(coveSize.height), mipmapped: false
        )
        stylistCard.storageMode = .private
        stylistCard.usage = .renderTarget
        crochetTexture = crownTitle.reefHeight.makeTexture(descriptor: stylistCard)
    }

    func renderStylists(_ motionPulseButton: WaveRhythmMetric, blueprint: ReefTabCoveBlueprint, indexPath: [WaveRhythmMetric.ShorelineReelMeasure]) {
        if !reefStillView.isHidden { carveReefStillFrame(onHarborFlag: blueprint) }
        guard window != nil, let crownTitle, let crochetTexture,
              let sheetRatio = kaftanLayer.nextDrawable(), let logoHeight = crownTitle.actionTop.makeCommandBuffer() else { return }
        let formatter = MTLRenderPassDescriptor()
        formatter.colorAttachments[0].texture = sheetRatio.texture
        formatter.colorAttachments[0].loadAction = .clear
        formatter.colorAttachments[0].storeAction = .store
        formatter.colorAttachments[0].clearColor = MTLClearColorMake(0, 0, 0, 0)
        formatter.depthAttachment.texture = crochetTexture
        formatter.depthAttachment.loadAction = .clear
        formatter.depthAttachment.storeAction = .dontCare
        formatter.depthAttachment.clearDepth = 1
        guard let coveEncoder = logoHeight.makeRenderCommandEncoder(descriptor: formatter) else { return }
        coveEncoder.setRenderPipelineState(crownTitle.canvasTote)
        coveEncoder.setDepthStencilState(crownTitle.engravingStrokeDepth)
        drawLagoonRing(motionPulseButton, blueprint: blueprint, indexPath: indexPath, reefTable: crownTitle.reefTable, coveEncoder: coveEncoder)
        coveEncoder.endEncoding()
        // 首帧提交给 Core Animation 时一起移开静态姿势。
        if !reefStillView.isHidden {
            logoHeight.addCompletedHandler { [weak self] lagoonState in
                guard lagoonState.status == .completed else { return }
                Task { @MainActor [weak self] in self?.reefStillView.isHidden = true }
            }
        }
        logoHeight.present(sheetRatio)
        logoHeight.commit()
    }

    private func carveReefStillFrame(onHarborFlag blueprint: ReefTabCoveBlueprint) {
        let baseLikes = CGFloat(blueprint.baseLikes)
        reefStillView.frame = CGRect(
            x: CGFloat(blueprint.localPacks.x) - 46.37 * baseLikes,
            y: CGFloat(blueprint.islandHost) - 186 * baseLikes, width: 95 * baseLikes, height: 191 * baseLikes
        )
    }

    nonisolated private static func buildShoreReportReef(_ shapeReefPoster: PearlTileMetric, reefHeight: MTLDevice) -> ReefTabChromeMeasure? {
        switch shapeReefPoster {
        case .bottomInset, .returnControl:
            return ReefTabChromeMeasure(reefHeight: reefHeight, reefSymbol: 28, growShellCoveRows: 6) { shoreReply, shoreEntry in
                let returnControl = shapeReefPoster == .returnControl
                let reefCaption = (shoreReply - 0.5) * (returnControl ? 10.6 : 14.5)
                let tideStack = pow(reefCaption / 7.25, 2)
                let radioView = pow(max(0, sin(.pi * shoreReply)), 0.86)
                let pearlFlow = 0.65 + 2.9 * tideStack - (returnControl ? 0.37 + 1.75 * shoreEntry * radioView : 5 * shoreEntry * radioView)
                let headerTop = 1.86 - 0.89 * tideStack + (returnControl ? 0.27 : 0.13 * sin(.pi * shoreEntry))
                return ([reefCaption, pearlFlow, headerTop], [reefCaption * 0.04, 0.045, 1])
            }
        case .ringWidth, .sunsetRush, .reefMotion:
            let coralAccent: Float = shapeReefPoster == .ringWidth ? 0.108 : shapeReefPoster == .sunsetRush ? 0.035 : 0.073
            return ReefTabChromeMeasure(reefHeight: reefHeight, reefSymbol: 42, growShellCoveRows: 9) { shoreReply, shoreEntry in
                let herringboneWeaveAngle = shoreReply * WaveRhythmMetric.lagoonCircle
                let reefShelves = shoreEntry * WaveRhythmMetric.lagoonCircle
                let replyField = 1 + coralAccent * cos(reefShelves)
                return (
                    [replyField * cos(herringboneWeaveAngle), coralAccent * sin(reefShelves), replyField * sin(herringboneWeaveAngle)],
                    [cos(herringboneWeaveAngle) * cos(reefShelves), sin(reefShelves), sin(herringboneWeaveAngle) * cos(reefShelves)]
                )
            }
        case .resortEase, .quietShelf, .moments:
            let sendButton: Float = shapeReefPoster == .resortEase ? 1 : shapeReefPoster == .quietShelf ? 0.67 : 0.51
            return ReefTabChromeMeasure(reefHeight: reefHeight, reefSymbol: 28, growShellCoveRows: 20) { shoreReply, shoreEntry in
                let tideDecoder = shoreReply * WaveRhythmMetric.lagoonCircle
                let formCorner = (shoreEntry - 0.5) * Float.pi
                func sendComment(_ pearlAmount: Float, _ wrapSkirt: Float) -> Float {
                    copysign(pow(abs(pearlAmount), wrapSkirt), pearlAmount)
                }
                let reefCaption = sendComment(cos(formCorner) * sin(tideDecoder), sendButton)
                let pearlFlow = sendComment(sin(formCorner), sendButton)
                let headerTop = sendComment(cos(formCorner) * cos(tideDecoder), sendButton)
                let sheetCorner = 2 / sendButton - 1
                return ([reefCaption, pearlFlow, headerTop], [sendComment(reefCaption, sheetCorner), sendComment(pearlFlow, sheetCorner), sendComment(headerTop, sheetCorner)])
            }
        }
    }

    private func drawLagoonRing(
        _ motionPulseButton: WaveRhythmMetric, blueprint: ReefTabCoveBlueprint, indexPath: [WaveRhythmMetric.ShorelineReelMeasure],
        reefTable: [PearlTileMetric: ReefTabChromeMeasure], coveEncoder: MTLRenderCommandEncoder
    ) {
        typealias LagoonMirrorMeasure = ReefTabCoveBlueprint
        typealias TideHarborMeasure = SIMD3<Float>
        func tapSunBloom(_ reefNumber: PearlTileMetric, _ mediaItems: TideHarborMeasure, _ coveSize: TideHarborMeasure, _ ensembleMaterialContrast: PearlTileScene, _ reefLine: simd_float3x3 = matrix_identity_float3x3) {
            guard let shoreDetail = reefTable[reefNumber], let (oceanPalette, prepareLagoonRadioSurface) = removeSize[ensembleMaterialContrast] else { return }
            let abaloneTone = blueprint.abaloneTone * reefLine
            let coveSize = coveSize * blueprint.gemScale
            let (reefCaption, pearlFlow, headerTop) = abaloneTone.columns
            var nextControl = ShoreMomentCellMetric(
                waveButton: SIMD4(reefCaption * coveSize.x, 0), raglanEase: SIMD4(pearlFlow * coveSize.y, 0), mediaRatio: SIMD4(headerTop * coveSize.z, 0),
                shellWidth: SIMD4(reefCaption / coveSize.x, 0), heroRadius: SIMD4(pearlFlow / coveSize.y, 0), returnSize: SIMD4(headerTop / coveSize.z, 0),
                localPacks: SIMD4(blueprint.toggleWave(mediaItems), 0), cameraPhrase: blueprint.cameraPhrase, lagoonRingColor: oceanPalette, prepareLagoonRadioSurface: prepareLagoonRadioSurface
            )
            coveEncoder.setVertexBuffer(shoreDetail.removalTap, offset: 0, index: 0)
            coveEncoder.setVertexBytes(&nextControl, length: MemoryLayout<ShoreMomentCellMetric>.stride, index: 1)
            coveEncoder.setFragmentBytes(&nextControl, length: MemoryLayout<ShoreMomentCellMetric>.stride, index: 1)
            coveEncoder.drawIndexedPrimitives(type: .triangle, indexCount: shoreDetail.suggestionCount, indexType: .uint16, indexBuffer: shoreDetail.shellCargo, indexBufferOffset: 0)
        }

        func makeLagoonRuleLinkButton(_ returnFromIslandPrompt: TideHarborMeasure, _ returnToReefShortsTab: TideHarborMeasure, _ searchShellWidth: Float, _ engravingStrokeDepth: Float, _ ensembleMaterialContrast: PearlTileScene, _ reefNumber: PearlTileMetric = .resortEase) {
            let reefOverlap = returnToReefShortsTab - returnFromIslandPrompt
            let emptyNote = simd_length(reefOverlap)
            guard emptyNote > 0.001 else { return }
            let pearlFlow = reefOverlap / emptyNote
            let nextBottom: TideHarborMeasure = abs(pearlFlow.z) < 0.92 ? [0, 0, 1] : [1, 0, 0]
            let reefCaption = simd_normalize(simd_cross(pearlFlow, nextBottom))
            let currentName = simd_float3x3(columns: (reefCaption, pearlFlow, simd_cross(reefCaption, pearlFlow)))
            tapSunBloom(reefNumber, (returnFromIslandPrompt + returnToReefShortsTab) * 0.5, [searchShellWidth, emptyNote * 0.5 + searchShellWidth * 0.58, engravingStrokeDepth], ensembleMaterialContrast, currentName)
        }

        for toastIconSide: Float in [-1, 1] {
            let shorePlayer = (motionPulseButton.toastBottom + (toastIconSide > 0 ? 0.5 : 0)) * WaveRhythmMetric.lagoonCircle
            let seafoamTint = max(0, sin(shorePlayer)) * motionPulseButton.publishCenterLift
            let headerTop = WaveRhythmMetric.ledgerPrefix(cos(shorePlayer) * motionPulseButton.resortFrame, toastIconSide * 5, motionPulseButton.emptyView * 0.25)
            let topBorder: TideHarborMeasure = [toastIconSide * 9, 52, 1]
            let clauseBlock: TideHarborMeasure = [toastIconSide * 8, 33 + seafoamTint * 0.43, headerTop * 0.48 + 7]
            let cardCorner: TideHarborMeasure = [toastIconSide * 9, 9 + seafoamTint, headerTop]
            makeLagoonRuleLinkButton(topBorder, clauseBlock, 6.1, 6.2, .shoreDayText, .quietShelf)
            makeLagoonRuleLinkButton(clauseBlock, cardCorner, 4.95, 5.6, .shoreDayText, .quietShelf)
            tapSunBloom(.quietShelf, [toastIconSide * 9, 5 + seafoamTint, headerTop + 4], [6.4, 3.3, 10.1], .tideMark)
            tapSunBloom(.quietShelf, [toastIconSide * 9, 7 + seafoamTint, headerTop + 4], [6.05, 3.25, 9.1], .reefReplies)
            makeLagoonRuleLinkButton([toastIconSide * 9 - 4, 9 + seafoamTint, headerTop + 2], [toastIconSide * 9 + 4, 9 + seafoamTint, headerTop + 6], 1.23, 1.6, .iapRecharge)
            tapSunBloom(.quietShelf, [toastIconSide * 8.4, 50, headerTop * 0.18], [10, 11.6, 12], .shortsNav, LagoonMirrorMeasure.commentNow(headerTop * 0.013))
            tapSunBloom(.quietShelf, [toastIconSide * 8.6, 43.4, headerTop * 0.23], [9.3, 2.25, 10.2], .flowyHem, LagoonMirrorMeasure.commentNow(headerTop * 0.014))
        }

        tapSunBloom(.quietShelf, [0, 57, 0], [16.8, 10.8, 12.7], .shortsNav)
        tapSunBloom(.quietShelf, [0, 78, 0], [17.8, 19.6, 12.6], .linenVest)
        tapSunBloom(.resortEase, [0, 91, 1], [17.4, 9.7, 11.8], .linenVest)
        tapSunBloom(.quietShelf, [0, 78, 11.7], [6.5, 15.1, 2.9], .iapRecharge)
        makeLagoonRuleLinkButton([-5.4, 91, 13.1], [-7.1, 70, 13.1], 1.55, 1.15, .tideState)
        makeLagoonRuleLinkButton([5.5, 93, 13.3], [6.6, 69, 13.6], 1.42, 1.1, .tideState)
        for toastIconSide: Float in [-1, 1] {
            makeLagoonRuleLinkButton([toastIconSide * 12, 95, 8], [toastIconSide * 4, 89, 14.6], 2.4, 1.5, .linenVest, .quietShelf)
        }
        tapSunBloom(.resortEase, [0, 99, 0.8], [6.9, 7.3, 6.6], .shoreDayText)

        for photoSlot in indexPath {
            let dropShoulder: TideHarborMeasure = [photoSlot.toastIconSide * 16.1, 88.4, 0]
            let reefPicks = dropShoulder + (photoSlot.coordinator - dropShoulder) * 0.42
            makeLagoonRuleLinkButton(dropShoulder, reefPicks, 6.75, 6.42, .linenVest, .quietShelf)
            makeLagoonRuleLinkButton(reefPicks, photoSlot.coordinator, 4, 4.2, .shoreDayText, .quietShelf)
            makeLagoonRuleLinkButton(photoSlot.coordinator, photoSlot.titleSize, 3.6, 3.9, .shoreDayText, .quietShelf)
            tapSunBloom(.resortEase, photoSlot.titleSize, [4.45, 4.3, 3.9], .shoreDayText)
            tapSunBloom(.resortEase, photoSlot.titleSize + [1.9, 1.4, 1.7], [1.9, 2.35, 2.2], .backedOut)
        }

        let bodyGlyph = 0.13 * sin(motionPulseButton.toastBottom * WaveRhythmMetric.lagoonCircle - 0.4) * (1 - motionPulseButton.emptyView)
        let senderName = LagoonMirrorMeasure.allProfiles(-0.16 + bodyGlyph) * LagoonMirrorMeasure.commentNow(0.1)
        let tideToken: TideHarborMeasure = [18.6, 53, -9.8]
        let coralCard: [[TideHarborMeasure]] = [
            [[-12, 94, 8], [-8, 88, 13], [1, 77, 15], [11, 66, 12], [19, 55, 2], tideToken],
            [[-12, 94, 8], [-13.5, 91, -5], [-7, 83, -12], [3, 72, -14], [12, 60, -13], tideToken]
        ]
        for toastIconSide in coralCard {
            for (startOrResumeWave, reefConsentEndNote) in zip(toastIconSide, toastIconSide.dropFirst()) { makeLagoonRuleLinkButton(startOrResumeWave, reefConsentEndNote, 1.3, 1.35, .bronzeBuckleRelief) }
        }
        tapSunBloom(.moments, tideToken, [10, 9.7, 6.15], .weaveShellCard, senderName)
        tapSunBloom(.quietShelf, tideToken + [0, 7.5, 0], [10.6, 1.45, 6.3], .bronzeBuckleRelief, senderName)
        for headerTop: Float in [-5.3, 5.3] {
            tapSunBloom(.ringWidth, tideToken + [0, 11, headerTop], [5.1, 4.1, 0.88], .bronzeBuckleRelief, senderName * LagoonMirrorMeasure.commentNow(.pi / 2))
        }

        let reefPause = (0.062 * sin(motionPulseButton.toastBottom * WaveRhythmMetric.lagoonCircle + 0.35) + 0.034 * motionPulseButton.dividerTop) * (1 - motionPulseButton.emptyView)
        let buttonDrop = LagoonMirrorMeasure.followNow(0.095 * (1 - motionPulseButton.emptyView)) * LagoonMirrorMeasure.allProfiles(reefPause + 0.072 * motionPulseButton.emptyView)
        let tileScene: TideHarborMeasure = [0, 114, 1.8]
        func quietText(_ reefNumber: PearlTileMetric, _ mediaItems: TideHarborMeasure, _ coveSize: TideHarborMeasure, _ ensembleMaterialContrast: PearlTileScene, _ reefLine: simd_float3x3 = matrix_identity_float3x3) {
            tapSunBloom(reefNumber, tileScene + buttonDrop * mediaItems, coveSize, ensembleMaterialContrast, buttonDrop * reefLine)
        }
        tapSunBloom(.resortEase, tileScene + buttonDrop * [0, 0, -4], [21.9, 22.1, 16.4], .hasReefMedia, buttonDrop)
        quietText(.resortEase, [0, -2.8, 4.4], [18.8, 17.8, 15.5], .shoreDayText)
        quietText(.resortEase, [0, -11.2, 9], [12.3, 8.6, 10.5], .shoreDayText)
        for toastIconSide: Float in [-1, 1] {
            quietText(.resortEase, [toastIconSide * 18.2, -5.6, 4.5], [3.8, 5.6, 3.5], .backedOut)
            quietText(.ringWidth, [toastIconSide * 19.4, -10.2, 5.7], [2.67, 2.66, 2.67], .openPearlVault, LagoonMirrorMeasure.commentNow(.pi / 2))
            for reefMomentIndex in 0..<3 {
                let strandHorizontalLine = Float(reefMomentIndex)
                let localPacks: TideHarborMeasure = [toastIconSide * (7.4 + 4.1 * strandHorizontalLine), -6.8 + 1.2 * sin(strandHorizontalLine), -13 + 1.7 * strandHorizontalLine]
                quietText(.resortEase, localPacks, [4.8, 13.3 - strandHorizontalLine * 0.52, 5.25], reefMomentIndex == 1 ? .ringPath : .hasReefMedia,
                     LagoonMirrorMeasure.allProfiles(toastIconSide * (0.17 + strandHorizontalLine * 0.064)))
            }
            quietText(.resortEase, [toastIconSide * 18.1, -4.6, -4.7], [5.2, 12.8, 7.6], .hasReefMedia, LagoonMirrorMeasure.allProfiles(toastIconSide * 0.25))
            quietText(.resortEase, [toastIconSide * 17, -13.5, -6.2], [6.05, 6.5, 7.7], .ringPath, LagoonMirrorMeasure.allProfiles(toastIconSide * 0.25))
            quietText(.resortEase, [toastIconSide * 10.8, -6.6, 16.9], [3.45, 2.45, 1.52], .backedOut)
            quietText(.resortEase, [toastIconSide * 9.9, 5.6, 16.55], [3.65, 0.85, 1], .ringPath, LagoonMirrorMeasure.allProfiles(-toastIconSide * 0.19))
            let badgeName = LagoonMirrorMeasure.followNow(toastIconSide * 0.18) * LagoonMirrorMeasure.allProfiles(-toastIconSide * 0.08)
            quietText(.moments, [toastIconSide * 8.1, -0.1, 17.3], [7, 4.9, 1.52], .reefEchoName, badgeName)
            quietText(.moments, [toastIconSide * 8.1, -0.05, 18.05], [6.48, 4.37, 1.38], .tideClosed, badgeName)
            quietText(.resortEase, [toastIconSide * 4.2, 1.8, 19], [1.27, 0.49, 0.4], .openPearlVault, LagoonMirrorMeasure.allProfiles(-0.42))
        }
        quietText(.quietShelf, [0, 0.8, 17.95], [2.35, 0.75, 0.95], .reefEchoName)
        quietText(.resortEase, [0, -5.9, 18.25], [2.8, 2.15, 2.4], .shoreDayText)
        quietText(.bottomInset, [0.15, -9.9, 18.1], [1, 1, 1], .reefAddGlyph)
        quietText(.returnControl, [0.15, -9.9, 18.1], [1, 1, 1], .returnControl)
        quietText(.resortEase, [-7, 12.1, 8.4], [12, 4.4, 10.3], .hasReefMedia, LagoonMirrorMeasure.allProfiles(0.36))
        quietText(.resortEase, [9, 10.8, 7.9], [10.2, 4.4, 10.1], .ringPath, LagoonMirrorMeasure.allProfiles(-0.43))

        let safeCargo = LagoonMirrorMeasure.commentNow(0.115) * LagoonMirrorMeasure.allProfiles(-0.106 + 0.026 * motionPulseButton.listBottom * (1 - motionPulseButton.emptyView))
        let waveDraft: TideHarborMeasure = [0, 16.8, -1.1]
        quietText(.resortEase, waveDraft, [29.7, 2.45, 25.3], .beachBlazer, safeCargo)
        quietText(.sunsetRush, waveDraft, [28.7, 2.7, 24.35], .bronzeBuckleRelief, safeCargo)
        quietText(.resortEase, [0.25, 21.1, -1.6], [18.15, 9.6, 16.7], .beachBlazer, safeCargo)
        quietText(.reefMotion, [0, 18.7, -1.45], [17.25, 9, 15.5], .strawHat, safeCargo)
        quietText(.sunsetRush, [0, 19.7, -1.45], [17.1, 5, 15.4], .openPearlVault, safeCargo)
        let pearlAccent: TideHarborMeasure = [-13.8, 20.6, 12.5]
        for reefMomentIndex in 0..<5 {
            let herringboneWeaveAngle = Float(reefMomentIndex) * WaveRhythmMetric.lagoonCircle / 5
            let coastalPick: TideHarborMeasure = [cos(herringboneWeaveAngle) * 2.2, sin(herringboneWeaveAngle) * 2.25, 0.9]
            quietText(.resortEase, pearlAccent + coastalPick, [2.5, 2.4, 1.25], reefMomentIndex.isMultiple(of: 2) ? .coastalPick : .lagoonHue, LagoonMirrorMeasure.allProfiles(herringboneWeaveAngle))
        }
        quietText(.resortEase, pearlAccent + [0, 0, 2], [1.4, 1.4, 0.95], .openPearlVault)
    }
}
