import UIKit
import simd

nonisolated struct WaveRhythmMetric {
    static let makeWaveTimeText = 1.53
    static let reefDuration = 1.89
    static let searchShellWidth: Float = 390
    static let lagoonCircle = Float.pi * 2

    var reefCaption: Float
    var tideSpinner: Float
    var coverPath: Float
    var gemLift: Float
    var toastBottom: Float
    var resortFrame: Float = 0
    var publishCenterLift: Float = 0
    var emptyView: Float = 0
    var reefCGImage: Float = 0
    var controllers: Float = 0
    var ropeBelt: Float = 1
    var gatherShellWardrobeCrown: Float
    var listBottom: Float
    var dividerTop: Float
    var shellText: Float
    var reefSaved: Float
    var pageSide: Float = searchShellWidth

    static func shoreCell(_ reefValueGlyph: Float) -> Float {
        let filterDrop = min(1, max(0, reefValueGlyph))
        return filterDrop * filterDrop * (3 - 2 * filterDrop)
    }

    static func ledgerPrefix(_ startOrResumeWave: Float, _ reefConsentEndNote: Float, _ waveProgressRatio: Float) -> Float {
        startOrResumeWave + (reefConsentEndNote - startOrResumeWave) * waveProgressRatio
    }

    static func shoreView(waveCreatedAt rhythmDuration: TimeInterval) -> Self {
        let gemLeading = Float(rhythmDuration / 3.25) * lagoonCircle
        let reefDraft = Float(rhythmDuration / 0.94) * lagoonCircle
        let gatherShellWardrobeCrown = shoreCell(Float(rhythmDuration / 0.54))
        let listBottom = sin(reefDraft) * (0.36 + 0.64 * gatherShellWardrobeCrown)
        let dividerTop = cos(reefDraft - 0.55) * (0.30 + 0.70 * gatherShellWardrobeCrown)
        return Self(
            reefCaption: 210 + 2 * sin(gemLeading - 0.32), tideSpinner: 0.25 + 0.094 * sin(gemLeading + 0.55),
            coverPath: -0.012 + 0.03 * sin(gemLeading), gemLift: 1.6 + 0.78 * sin(gemLeading) + 0.75 * dividerTop,
            toastBottom: Float(rhythmDuration / 3.25), gatherShellWardrobeCrown: gatherShellWardrobeCrown, listBottom: listBottom, dividerTop: dividerTop,
            shellText: 0.96 + 0.068 * dividerTop, reefSaved: 0.062 + 0.026 * dividerTop
        )
    }

    func coveScene(waveCreatedAt rhythmDuration: TimeInterval) -> Self {
        let reefLine = Self.shoreCell(Float(rhythmDuration / 0.34))
        let returnTop = Self.shoreCell(Float(rhythmDuration / 0.27))
        let waveProgressRatio = min(1, max(0, Float((rhythmDuration - 0.21) / (Self.makeWaveTimeText - 0.21))))
        let duneTaupe = 0.43 * Self.shoreCell(waveProgressRatio / 0.57) + 0.57 * Self.shoreCell((waveProgressRatio - 0.43) / 0.57)
        let coverPicker = sin(.pi * waveProgressRatio) * (0.37 + 0.63 * pow(sin(Self.lagoonCircle * waveProgressRatio - 0.48), 2))
        let shouldReleaseCoastalProfile = Self.shoreCell(Float((rhythmDuration - Self.makeWaveTimeText) / (Self.reefDuration - Self.makeWaveTimeText)))
        let waveRhythm = toastBottom + waveProgressRatio * 2.8 + Float(max(0, rhythmDuration - Self.makeWaveTimeText) * 2.8)
        return Self(
            reefCaption: Self.ledgerPrefix(Self.ledgerPrefix(reefCaption, 215, reefLine) - 174 * duneTaupe, -48, shouldReleaseCoastalProfile),
            tideSpinner: Self.ledgerPrefix(tideSpinner, -2.46, reefLine) - 0.10 * coverPicker + 0.32 * shouldReleaseCoastalProfile,
            coverPath: Self.ledgerPrefix(coverPath, 0.13, reefLine) + 0.145 * coverPicker - 0.18 * shouldReleaseCoastalProfile,
            gemLift: Self.ledgerPrefix(gemLift, 0.8, reefLine) - 2.7 * coverPicker + (2 * coverPicker + 2.2 * shouldReleaseCoastalProfile) * sin(waveRhythm * Self.lagoonCircle * 2),
            toastBottom: waveRhythm, resortFrame: 13 * duneTaupe + 12 * coverPicker + 9 * shouldReleaseCoastalProfile,
            publishCenterLift: 2 * duneTaupe + 8 * coverPicker + 8 * shouldReleaseCoastalProfile, emptyView: reefLine * (1 - shouldReleaseCoastalProfile),
            reefCGImage: coverPicker, controllers: shouldReleaseCoastalProfile, ropeBelt: 1 - Self.shoreCell(Float((rhythmDuration - Self.makeWaveTimeText) / 0.24)),
            gatherShellWardrobeCrown: Self.ledgerPrefix(gatherShellWardrobeCrown, 1, returnTop), listBottom: listBottom * (1 - reefLine), dividerTop: dividerTop * (1 - reefLine),
            shellText: shellText * (1 - returnTop), reefSaved: Self.ledgerPrefix(Self.ledgerPrefix(reefSaved, 1, returnTop), 0.14, shouldReleaseCoastalProfile),
            pageSide: Self.searchShellWidth * (1 - duneTaupe)
        )
    }

    struct ShorelineReelMeasure {
        let toastIconSide: Float
        let coordinator: SIMD3<Float>
        let titleSize: SIMD3<Float>
    }

    var indexPath: [ShorelineReelMeasure] {
        [-Float(1), 1].map { toastIconSide in
            let confirmSide = sin(toastBottom * Self.lagoonCircle + (toastIconSide > 0 ? .pi : 0))
            let commitReadyIslandExit: SIMD3<Float>
            let moorReadyIslandReefScene: SIMD3<Float>
            if toastIconSide > 0 {
                commitReadyIslandExit = [22 + 1.4 * dividerTop, 67 + 6 * gatherShellWardrobeCrown + 2 * listBottom, 12]
                moorReadyIslandReefScene = [20 + 4.1 * listBottom, 57 + 21 * gatherShellWardrobeCrown + 4.4 * dividerTop, 25 + 2 * gatherShellWardrobeCrown + 2.2 * listBottom]
            } else {
                commitReadyIslandExit = [-5 + 2 * gatherShellWardrobeCrown, 65 + 4 * gatherShellWardrobeCrown - 1.7 * listBottom, 13]
                moorReadyIslandReefScene = [8 - 3.65 * listBottom, 60 + 14 * gatherShellWardrobeCrown - 3.8 * dividerTop, 26 - 2.85 * listBottom]
            }
            let stateGlyph = SIMD3<Float>(toastIconSide * 15.6 + 3, 78 + 1.6 * reefCGImage, -15)
            let reefMetric = SIMD3<Float>(toastIconSide * 7.4 + 4, 80 + 3.2 * reefCGImage, -28 + 3 * reefCGImage)
            let coverImage = SIMD3<Float>(toastIconSide * 20, 70, confirmSide * 8)
            let waveStripe = SIMD3<Float>(toastIconSide * 18, 58 + 4 * abs(confirmSide), confirmSide * 14)
            let coordinator = simd_mix(simd_mix(commitReadyIslandExit, stateGlyph, SIMD3(repeating: emptyView)), coverImage, SIMD3(repeating: controllers))
            let titleSize = simd_mix(simd_mix(moorReadyIslandReefScene, reefMetric, SIMD3(repeating: emptyView)), waveStripe, SIMD3(repeating: controllers))
            return ShorelineReelMeasure(toastIconSide: toastIconSide, coordinator: coordinator, titleSize: titleSize)
        }
    }
}

struct ReefTabCoveBlueprint {
    let searchShellWidth: Float
    let headerHeight: Float
    let baseLikes: Float
    let islandHost: Float
    let localPacks: SIMD3<Float>
    let abaloneTone: simd_float3x3

    init(coveSize: CGSize, fieldBottom: CGFloat, motionPulseButton: WaveRhythmMetric) {
        searchShellWidth = Float(coveSize.width)
        headerHeight = Float(coveSize.height)
        // 短屏优先保留 Logo 下方空间，横屏保持人物比例。
        baseLikes = min(searchShellWidth / WaveRhythmMetric.searchShellWidth, headerHeight / 844)
        let actionInset = max(Float(fieldBottom) + 24 * baseLikes, 113 * baseLikes)
        islandHost = headerHeight - actionInset
        localPacks = [searchShellWidth * motionPulseButton.reefCaption / WaveRhythmMetric.searchShellWidth, actionInset + motionPulseButton.gemLift * baseLikes, 0]
        abaloneTone = Self.followNow(motionPulseButton.tideSpinner) * Self.allProfiles(motionPulseButton.coverPath)
    }

    var gemScale: Float { 1.13 * baseLikes }
    var cameraPhrase: SIMD4<Float> { [searchShellWidth, headerHeight, headerHeight - islandHost + 41 * baseLikes, 1100 * baseLikes] }

    func toggleWave(_ shoreAnchor: SIMD3<Float>) -> SIMD3<Float> { localPacks + abaloneTone * shoreAnchor * gemScale }

    func pulseWaveNow(_ shoreAnchor: SIMD3<Float>) -> CGPoint {
        let rowEstimate = cameraPhrase.w / (cameraPhrase.w - shoreAnchor.z)
        let reefCaption = searchShellWidth / 2 + (shoreAnchor.x - searchShellWidth / 2) * rowEstimate
        let pearlFlow = headerHeight - (cameraPhrase.z + (shoreAnchor.y - cameraPhrase.z) * rowEstimate)
        return CGPoint(x: CGFloat(reefCaption), y: CGFloat(pearlFlow))
    }

    static func commentNow(_ herringboneWeaveAngle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([1, 0, 0], [0, cos(herringboneWeaveAngle), sin(herringboneWeaveAngle)], [0, -sin(herringboneWeaveAngle), cos(herringboneWeaveAngle)]))
    }

    static func followNow(_ herringboneWeaveAngle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([cos(herringboneWeaveAngle), 0, -sin(herringboneWeaveAngle)], [0, 1, 0], [sin(herringboneWeaveAngle), 0, cos(herringboneWeaveAngle)]))
    }

    static func allProfiles(_ herringboneWeaveAngle: Float) -> simd_float3x3 {
        simd_float3x3(columns: ([cos(herringboneWeaveAngle), sin(herringboneWeaveAngle), 0], [-sin(herringboneWeaveAngle), cos(herringboneWeaveAngle), 0], [0, 0, 1]))
    }
}
