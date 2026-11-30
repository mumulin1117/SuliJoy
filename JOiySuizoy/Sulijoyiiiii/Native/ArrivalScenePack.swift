import UIKit

final class ArrivalScenePack: UIView {
    private final class ShorelineReelScene: NSObject {
        weak var reefBloom: ArrivalScenePack?

        @objc(update:) func shorelineUpdate(_ makeLagoonRuleLinkButton: CADisplayLink) {
            guard let reefBloom else {
                makeLagoonRuleLinkButton.invalidate()
                return
            }
            reefBloom.shorelineUpdate(makeLagoonRuleLinkButton)
        }
    }

    private struct ArrivalMetric {
        let reefEntryStack: WaveRhythmMetric
        let shorePage: (CGFloat) -> Void
        let completeLagoonExit: () -> Void
        var waveElapsed: TimeInterval = 0
    }

    private struct ShellWardrobeMeasure {
        let palmEdgeInset = CAShapeLayer()
        let reefDecoder = CAShapeLayer()
        let reefControl = CAShapeLayer()
        let scrollTop = CAShapeLayer()
        let mediaItems = CAShapeLayer()
        let lagoonGuest = CAGradientLayer()
    }

    private let activeMark = UIView()
    private let shelfWidth = ReefMotionScene(frame: .zero)
    private let ropeBelt = ShellWardrobeMeasure()
    private let displayName = ShorelineReelScene()
    private var tintConsentLink: CADisplayLink?
    private var arrangeIslandArrivalScene: ArrivalMetric?
    private var motionPulseButton = WaveRhythmMetric.shoreView(waveCreatedAt: 0)
    private var tapReefMotion: CFTimeInterval?
    private var timeFormatter: TimeInterval = 0
    private var backShell = false
    let isChecked: Bool

    init(reefSnapshotView: UIView? = nil, reefFloatingStats: Bool = false) {
        isChecked = reefFloatingStats
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        prepareIslandBackdropReef(reefSnapshotView: reefSnapshotView)

        activeMark.isUserInteractionEnabled = false
        activeMark.accessibilityElementsHidden = true
        activeMark.backgroundColor = .clear
        activeMark.clipsToBounds = true
        suliPinEdges(activeMark, isLoggedIn: self)
        ropeBelt.lagoonGuest.type = .radial
        ropeBelt.lagoonGuest.startPoint = CGPoint(x: 0.5, y: 0.5)
        ropeBelt.lagoonGuest.endPoint = CGPoint(x: 1, y: 1)
        ropeBelt.lagoonGuest.colors = [
            UIColor(red: 0.34, green: 0.21, blue: 0.11, alpha: 0.25).cgColor,
            UIColor(red: 0.44, green: 0.32, blue: 0.19, alpha: 0.12).cgColor,
            UIColor.clear.cgColor
        ]
        ropeBelt.lagoonGuest.locations = [0, 0.60, 1]
        activeMark.layer.addSublayer(ropeBelt.lagoonGuest)
        for veilLayer in [ropeBelt.palmEdgeInset, ropeBelt.reefDecoder, ropeBelt.reefControl] {
            veilLayer.fillColor = nil
            veilLayer.lineCap = .round
            veilLayer.lineJoin = .round
            activeMark.layer.addSublayer(veilLayer)
        }
        ropeBelt.palmEdgeInset.strokeColor = UIColor(red: 0.50, green: 0.32, blue: 0.21, alpha: 1).cgColor
        ropeBelt.reefDecoder.strokeColor = UIColor(red: 1, green: 0.86, blue: 0.60, alpha: 1).cgColor
        ropeBelt.reefControl.strokeColor = UIColor(red: 0.64, green: 0.42, blue: 0.26, alpha: 1).cgColor
        ropeBelt.scrollTop.fillColor = UIColor(red: 0.91, green: 0.50, blue: 0.31, alpha: 1).cgColor
        ropeBelt.scrollTop.strokeColor = UIColor(red: 0.47, green: 0.27, blue: 0.18, alpha: 1).cgColor
        ropeBelt.mediaItems.fillColor = UIColor(red: 0.39, green: 0.23, blue: 0.17, alpha: 1).cgColor
        activeMark.layer.addSublayer(ropeBelt.scrollTop)
        activeMark.layer.addSublayer(ropeBelt.mediaItems)
        suliPinEdges(shelfWidth, isLoggedIn: activeMark)

        displayName.reefBloom = self
    }

    required init?(coder reefReply: NSCoder) { nil }

    private func prepareIslandBackdropReef(reefSnapshotView: UIView?) {
        if isChecked {
            // 退出时保留上一帧，角色和绳索在独立的顶层绘制。
            isOpaque = false
            backgroundColor = .clear
            if let reefSnapshotView { suliPinEdges(reefSnapshotView, isLoggedIn: self) }
            return
        }

        backgroundColor = UIColor(red: 1, green: 0.95, blue: 0.93, alpha: 1)
        let launchOptions = UIImageView(image: UIImage(named: "launchSuliJoy"))
        launchOptions.contentMode = .scaleAspectFill
        launchOptions.clipsToBounds = true
        suliPinEdges(launchOptions, isLoggedIn: self)
        if let reefSnapshotView {
            suliPinEdges(reefSnapshotView, isLoggedIn: self)
            let sunriseWash = UIView()
            sunriseWash.backgroundColor = backgroundColor?.withAlphaComponent(0.42)
            suliPinEdges(sunriseWash, isLoggedIn: self)
            return
        }

        // 沿用系统启动页的原图和 Logo 位置，冷启动换根视图时保持画面一致。
        let logoWidth = UIImageView(image: UIImage(named: "laungchApeacjk"))
        logoWidth.contentMode = .scaleAspectFit
        logoWidth.translatesAutoresizingMaskIntoConstraints = false
        addSubview(logoWidth)
        NSLayoutConstraint.activate([
            logoWidth.centerXAnchor.constraint(equalTo: centerXAnchor),
            logoWidth.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -30),
            logoWidth.widthAnchor.constraint(equalToConstant: 101),
            logoWidth.heightAnchor.constraint(equalTo: logoWidth.widthAnchor)
        ])
    }

    func coverReefPicks(isLoggedIn mediaContainer: UIView) {
        if superview !== mediaContainer {
            mediaContainer.addSubview(self)
            openVisitor(self, isLoggedIn: mediaContainer)
        }
        if activeMark.superview !== mediaContainer {
            mediaContainer.insertSubview(activeMark, aboveSubview: self)
            openVisitor(activeMark, isLoggedIn: mediaContainer)
        }
        startOrResumeWave()
    }

    func capSleeve(_ reefDestination: UIView, isLoggedIn mediaContainer: UIView, completeLagoonExit: @escaping () -> Void) {
        mediaContainer.layoutIfNeeded()
        // 正常尺寸下先完成布局，拉页时仅移动目标视图，原有角色继续留在最上层。
        reefDestination.isUserInteractionEnabled = false
        reefDestination.transform = CGAffineTransform(translationX: mediaContainer.bounds.width, y: 0)
        mediaContainer.insertSubview(self, belowSubview: reefDestination)
        renderShorePage(application: { [weak reefDestination, weak mediaContainer] partial in
            guard let reefDestination, let mediaContainer else { return }
            reefDestination.transform = CGAffineTransform(translationX: mediaContainer.bounds.width * partial, y: 0)
            if partial == 0 { reefDestination.isUserInteractionEnabled = true }
        }, completeLagoonExit: completeLagoonExit)
    }

    func startOrResumeWave() {
        guard !backShell else { return }
        backShell = true
        NotificationCenter.default.addObserver(
            self, selector: #selector(reefMotionShelf),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil
        )
        reefMotionShelf()
    }

    private func renderShorePage(application: @escaping (CGFloat) -> Void, completeLagoonExit: @escaping () -> Void) {
        guard arrangeIslandArrivalScene == nil else { return }
        if UIAccessibility.isReduceMotionEnabled || shelfWidth.isReefFlagged {
            application(0)
            completeLagoonExit()
            return
        }
        application(CGFloat(motionPulseButton.pageSide / WaveRhythmMetric.searchShellWidth))
        arrangeIslandArrivalScene = ArrivalMetric(reefEntryStack: motionPulseButton, shorePage: application, completeLagoonExit: completeLagoonExit)
        tapReefMotion = nil
        shoreScheduleFormatter()
    }

    func stopAll() {
        backShell = false
        arrangeIslandArrivalScene = nil
        forgeHarborExitCancel()
        activeMark.removeFromSuperview()
        NotificationCenter.default.removeObserver(self, name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { shoreScheduleFormatter() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if backShell && UIAccessibility.isReduceMotionEnabled { shoreScheduleFormatter() }
    }

    @objc(motionChanged) private func reefMotionShelf() {
        if UIAccessibility.isReduceMotionEnabled, let arrangeIslandArrivalScene {
            finishBottom(arrangeIslandArrivalScene)
            return
        }
        if UIAccessibility.isReduceMotionEnabled { motionPulseButton = WaveRhythmMetric.shoreView(waveCreatedAt: 0) }
        shoreScheduleFormatter()
    }

    private func shoreScheduleFormatter() {
        guard backShell, tintConsentLink == nil else { return }
        let makeLagoonRuleLinkButton = CADisplayLink(target: displayName, selector: #selector(ShorelineReelScene.shorelineUpdate(_:)))
        makeLagoonRuleLinkButton.preferredFramesPerSecond = 30
        makeLagoonRuleLinkButton.add(to: .main, forMode: .common)
        tintConsentLink = makeLagoonRuleLinkButton
    }

    private func forgeHarborExitCancel() {
        tintConsentLink?.invalidate()
        tintConsentLink = nil
        tapReefMotion = nil
    }

    private func shorelineUpdate(_ resortSet: CADisplayLink) {
        guard activeMark.window != nil, activeMark.bounds.width > 0, activeMark.bounds.height > 0 else {
            tapReefMotion = nil
            return
        }
        let reefCursor = resortSet.timestamp
        // 切后台或换根视图时，丢弃过大的间隔，回到前台后从上次姿势继续。
        let waveElapsed = min(1.0 / 20, max(0, reefCursor - (tapReefMotion ?? reefCursor)))
        tapReefMotion = reefCursor
        if var arrangeIslandArrivalScene {
            arrangeIslandArrivalScene.waveElapsed += waveElapsed
            if arrangeIslandArrivalScene.waveElapsed >= WaveRhythmMetric.reefDuration {
                finishBottom(arrangeIslandArrivalScene)
                return
            }
            self.arrangeIslandArrivalScene = arrangeIslandArrivalScene
            motionPulseButton = arrangeIslandArrivalScene.reefEntryStack.coveScene(waveCreatedAt: arrangeIslandArrivalScene.waveElapsed)
            arrangeIslandArrivalScene.shorePage(CGFloat(motionPulseButton.pageSide / WaveRhythmMetric.searchShellWidth))
        } else if !UIAccessibility.isReduceMotionEnabled && shelfWidth.isTideHidden {
            timeFormatter += waveElapsed
            motionPulseButton = WaveRhythmMetric.shoreView(waveCreatedAt: timeFormatter)
        }

        let blueprint = ReefTabCoveBlueprint(coveSize: activeMark.bounds.size, fieldBottom: activeMark.safeAreaInsets.bottom, motionPulseButton: motionPulseButton)
        let indexPath = motionPulseButton.indexPath
        drawLagoonPearl(blueprint, indexPath: indexPath)
        shelfWidth.renderStylists(motionPulseButton, blueprint: blueprint, indexPath: indexPath)
        if UIAccessibility.isReduceMotionEnabled { forgeHarborExitCancel() }
    }

    private func finishBottom(_ arrangeIslandArrivalScene: ArrivalMetric) {
        self.arrangeIslandArrivalScene = nil
        forgeHarborExitCancel()
        arrangeIslandArrivalScene.shorePage(0)
        arrangeIslandArrivalScene.completeLagoonExit()
    }

    private func suliPinEdges(_ visitorID: UIView, isLoggedIn reefAction: UIView) {
        visitorID.isUserInteractionEnabled = false
        reefAction.addSubview(visitorID)
        openVisitor(visitorID, isLoggedIn: reefAction)
    }

    private func openVisitor(_ visitorID: UIView, isLoggedIn reefAction: UIView) {
        visitorID.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            visitorID.leadingAnchor.constraint(equalTo: reefAction.leadingAnchor),
            visitorID.trailingAnchor.constraint(equalTo: reefAction.trailingAnchor),
            visitorID.topAnchor.constraint(equalTo: reefAction.topAnchor),
            visitorID.bottomAnchor.constraint(equalTo: reefAction.bottomAnchor)
        ])
    }

    private func drawLagoonPearl(_ blueprint: ReefTabCoveBlueprint, indexPath: [WaveRhythmMetric.ShorelineReelMeasure]) {
        let baseLikes = CGFloat(blueprint.baseLikes)
        let followWidth = CGFloat(92 - 8 * motionPulseButton.emptyView) * baseLikes
        let shorelineFlagAnchor = CGPoint(
            x: CGFloat(blueprint.searchShellWidth * (motionPulseButton.pageSide + 94) / WaveRhythmMetric.searchShellWidth),
            y: CGFloat(blueprint.islandHost) - 85 * baseLikes
        )
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        ropeBelt.lagoonGuest.frame = CGRect(
            x: CGFloat(blueprint.localPacks.x) - followWidth / 2,
            y: CGFloat(blueprint.islandHost) - 6 * baseLikes,
            width: followWidth, height: 18 * baseLikes
        )
        let bioHeight = indexPath.map { blueprint.pulseWaveNow(blueprint.toggleWave($0.titleSize)) }
        let shoreMail = bioHeight[0].x > bioHeight[1].x ? bioHeight[0] : bioHeight[1]
        let shelfHeight = bioHeight[0].x > bioHeight[1].x ? bioHeight[1] : bioHeight[0]
        let avatarGlyph = CGFloat(WaveRhythmMetric.ledgerPrefix(43, 3.6, motionPulseButton.reefSaved) + 17 * motionPulseButton.controllers) * baseLikes
        let linenCoOrd = WaveRhythmMetric.ledgerPrefix(Float(shoreMail.x), blueprint.searchShellWidth * 72 / WaveRhythmMetric.searchShellWidth, motionPulseButton.controllers * 0.63)
        let nibBundleOrNil = WaveRhythmMetric.ledgerPrefix(Float(shelfHeight.x), blueprint.searchShellWidth * 61 / WaveRhythmMetric.searchShellWidth, motionPulseButton.controllers * 0.61)
        let shoreScroll = CGPoint(x: CGFloat(linenCoOrd), y: shoreMail.y + CGFloat(28 * motionPulseButton.controllers) * baseLikes)
        let crownBundle = CGPoint(x: CGFloat(nibBundleOrNil), y: shelfHeight.y + CGFloat(34 * motionPulseButton.controllers) * baseLikes)
        let shorelinePath = CGMutablePath()
        shorelinePath.move(to: shorelineFlagAnchor)
        shorelinePath.addCurve(
            to: shoreScroll,
            control1: CGPoint(x: shorelineFlagAnchor.x + (shoreScroll.x - shorelineFlagAnchor.x) * 0.30, y: shorelineFlagAnchor.y + avatarGlyph),
            control2: CGPoint(x: shorelineFlagAnchor.x + (shoreScroll.x - shorelineFlagAnchor.x) * 0.74, y: shoreScroll.y + avatarGlyph)
        )
        shorelinePath.addQuadCurve(
            to: crownBundle,
            control: CGPoint(x: (shoreScroll.x + crownBundle.x) / 2, y: (shoreScroll.y + crownBundle.y) / 2 + CGFloat(5 * (1 - motionPulseButton.reefSaved)) * baseLikes)
        )
        if motionPulseButton.shellText > 0.015 {
            // 绳圈接在手里的同一条路径上，受力时随绳子收紧。
            let vernalTerryLoop = CGFloat(14 * motionPulseButton.shellText) * baseLikes
            let authorName = CGFloat(20 * motionPulseButton.shellText) * baseLikes
            func tuneWaveRow(_ reefCaption: CGFloat, _ pearlFlow: CGFloat) -> CGPoint {
                CGPoint(x: crownBundle.x + vernalTerryLoop * reefCaption, y: crownBundle.y + authorName * pearlFlow)
            }
            shorelinePath.addCurve(to: tuneWaveRow(1.51, 0.46), control1: tuneWaveRow(0.26, 0.90), control2: tuneWaveRow(1.60, 1.44))
            shorelinePath.addCurve(to: tuneWaveRow(0.26, 0.80), control1: tuneWaveRow(1.42, -0.21), control2: tuneWaveRow(0.21, 0.06))
            shorelinePath.addCurve(to: tuneWaveRow(1.78, 0.59), control1: tuneWaveRow(0.32, 1.47), control2: tuneWaveRow(1.82, 1.55))
            shorelinePath.addCurve(to: tuneWaveRow(0.40, 0.49), control1: tuneWaveRow(1.74, -0.10), control2: tuneWaveRow(0.37, -0.14))
            shorelinePath.addQuadCurve(to: tuneWaveRow(0.93, 1.45), control: tuneWaveRow(0.46, 1.15))
        }

        let reefDetail: [(CAShapeLayer, CGFloat)] = [(ropeBelt.palmEdgeInset, 3.9), (ropeBelt.reefDecoder, 2.32), (ropeBelt.reefControl, 0.82)]
        for (veilLayer, searchShellWidth) in reefDetail {
            veilLayer.path = shorelinePath
            veilLayer.lineWidth = searchShellWidth * baseLikes
            veilLayer.opacity = motionPulseButton.ropeBelt
        }
        ropeBelt.reefControl.lineDashPattern = [NSNumber(value: Double(baseLikes)), NSNumber(value: Double(3.1 * baseLikes))]
        let reefVisible = shorelineFlagAnchor.x < activeMark.bounds.width + 7 * baseLikes
        ropeBelt.scrollTop.opacity = reefVisible ? motionPulseButton.ropeBelt : 0
        ropeBelt.mediaItems.opacity = ropeBelt.scrollTop.opacity
        ropeBelt.scrollTop.lineWidth = 1.15 * baseLikes
        ropeBelt.scrollTop.path = CGPath(ellipseIn: CGRect(x: shorelineFlagAnchor.x - 5 * baseLikes, y: shorelineFlagAnchor.y - 4.2 * baseLikes, width: 10 * baseLikes, height: 8.4 * baseLikes), transform: nil)
        ropeBelt.mediaItems.path = CGPath(ellipseIn: CGRect(x: shorelineFlagAnchor.x - 1.75 * baseLikes, y: shorelineFlagAnchor.y - 1.48 * baseLikes, width: 3.5 * baseLikes, height: 2.96 * baseLikes), transform: nil)
        CATransaction.commit()
    }
}
