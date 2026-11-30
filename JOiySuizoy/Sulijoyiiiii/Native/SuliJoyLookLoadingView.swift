import UIKit

final class SuliJoyLookLoadingView: UIView {
    private final class DisplayTarget: NSObject {
        weak var owner: SuliJoyLookLoadingView?

        @objc func update(_ link: CADisplayLink) {
            guard let owner else {
                link.invalidate()
                return
            }
            owner.update(link)
        }
    }

    private struct Arrival {
        let entry: SuliJoyLoadingPose
        let movePage: (CGFloat) -> Void
        let complete: () -> Void
        var elapsed: TimeInterval = 0
    }

    private struct Layers {
        let edge = CAShapeLayer()
        let fiber = CAShapeLayer()
        let braid = CAShapeLayer()
        let hook = CAShapeLayer()
        let center = CAShapeLayer()
        let shadow = CAGradientLayer()
    }

    private let artwork = UIView()
    private let character = SuliJoyLoadingCharacterView(frame: .zero)
    private let rope = Layers()
    private let displayTarget = DisplayTarget()
    private var displayLink: CADisplayLink?
    private var arrival: Arrival?
    private var pose = SuliJoyLoadingPose.waiting(at: 0)
    private var lastTimestamp: CFTimeInterval?
    private var waitingTime: TimeInterval = 0
    private var started = false
    let isFloating: Bool

    init(snapshot: UIView? = nil, floating: Bool = false) {
        isFloating = floating
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        configureBackdrop(snapshot: snapshot)

        artwork.isUserInteractionEnabled = false
        artwork.accessibilityElementsHidden = true
        artwork.backgroundColor = .clear
        artwork.clipsToBounds = true
        pin(artwork, in: self)
        rope.shadow.type = .radial
        rope.shadow.startPoint = CGPoint(x: 0.5, y: 0.5)
        rope.shadow.endPoint = CGPoint(x: 1, y: 1)
        rope.shadow.colors = [
            UIColor(red: 0.34, green: 0.21, blue: 0.11, alpha: 0.25).cgColor,
            UIColor(red: 0.44, green: 0.32, blue: 0.19, alpha: 0.12).cgColor,
            UIColor.clear.cgColor
        ]
        rope.shadow.locations = [0, 0.60, 1]
        artwork.layer.addSublayer(rope.shadow)
        for layer in [rope.edge, rope.fiber, rope.braid] {
            layer.fillColor = nil
            layer.lineCap = .round
            layer.lineJoin = .round
            artwork.layer.addSublayer(layer)
        }
        rope.edge.strokeColor = UIColor(red: 0.50, green: 0.32, blue: 0.21, alpha: 1).cgColor
        rope.fiber.strokeColor = UIColor(red: 1, green: 0.86, blue: 0.60, alpha: 1).cgColor
        rope.braid.strokeColor = UIColor(red: 0.64, green: 0.42, blue: 0.26, alpha: 1).cgColor
        rope.hook.fillColor = UIColor(red: 0.91, green: 0.50, blue: 0.31, alpha: 1).cgColor
        rope.hook.strokeColor = UIColor(red: 0.47, green: 0.27, blue: 0.18, alpha: 1).cgColor
        rope.center.fillColor = UIColor(red: 0.39, green: 0.23, blue: 0.17, alpha: 1).cgColor
        artwork.layer.addSublayer(rope.hook)
        artwork.layer.addSublayer(rope.center)
        pin(character, in: artwork)

        displayTarget.owner = self
    }

    required init?(coder: NSCoder) { nil }

    private func configureBackdrop(snapshot: UIView?) {
        if isFloating {
            // 退出时保留上一帧，角色和绳索在独立的顶层绘制。
            isOpaque = false
            backgroundColor = .clear
            if let snapshot { pin(snapshot, in: self) }
            return
        }

        backgroundColor = UIColor(red: 1, green: 0.95, blue: 0.93, alpha: 1)
        let launch = UIImageView(image: UIImage(named: "launchSuliJoy"))
        launch.contentMode = .scaleAspectFill
        launch.clipsToBounds = true
        pin(launch, in: self)
        if let snapshot {
            pin(snapshot, in: self)
            let wash = UIView()
            wash.backgroundColor = backgroundColor?.withAlphaComponent(0.42)
            pin(wash, in: self)
            return
        }

        // 沿用系统启动页的原图和 Logo 位置，冷启动换根视图时保持画面一致。
        let logo = UIImageView(image: UIImage(named: "laungchApeacjk"))
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false
        addSubview(logo)
        NSLayoutConstraint.activate([
            logo.centerXAnchor.constraint(equalTo: centerXAnchor),
            logo.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -30),
            logo.widthAnchor.constraint(equalToConstant: 101),
            logo.heightAnchor.constraint(equalTo: logo.widthAnchor)
        ])
    }

    func cover(in container: UIView) {
        if superview !== container {
            container.addSubview(self)
            constrain(self, in: container)
        }
        if artwork.superview !== container {
            container.insertSubview(artwork, aboveSubview: self)
            constrain(artwork, in: container)
        }
        start()
    }

    func reveal(_ destination: UIView, in container: UIView, complete: @escaping () -> Void) {
        container.layoutIfNeeded()
        // 正常尺寸下先完成布局，拉页时仅移动目标视图，原有角色继续留在最上层。
        destination.isUserInteractionEnabled = false
        destination.transform = CGAffineTransform(translationX: container.bounds.width, y: 0)
        container.insertSubview(self, belowSubview: destination)
        revealPage(move: { [weak destination, weak container] fraction in
            guard let destination, let container else { return }
            destination.transform = CGAffineTransform(translationX: container.bounds.width * fraction, y: 0)
            if fraction == 0 { destination.isUserInteractionEnabled = true }
        }, complete: complete)
    }

    func start() {
        guard !started else { return }
        started = true
        NotificationCenter.default.addObserver(
            self, selector: #selector(motionChanged),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil
        )
        motionChanged()
    }

    private func revealPage(move: @escaping (CGFloat) -> Void, complete: @escaping () -> Void) {
        guard arrival == nil else { return }
        if UIAccessibility.isReduceMotionEnabled || character.isUnavailable {
            move(0)
            complete()
            return
        }
        move(CGFloat(pose.pageX / SuliJoyLoadingPose.width))
        arrival = Arrival(entry: pose, movePage: move, complete: complete)
        lastTimestamp = nil
        scheduleDisplay()
    }

    func stop() {
        started = false
        arrival = nil
        cancelDisplay()
        artwork.removeFromSuperview()
        NotificationCenter.default.removeObserver(self, name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { scheduleDisplay() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if started && UIAccessibility.isReduceMotionEnabled { scheduleDisplay() }
    }

    @objc private func motionChanged() {
        if UIAccessibility.isReduceMotionEnabled, let arrival {
            finish(arrival)
            return
        }
        if UIAccessibility.isReduceMotionEnabled { pose = SuliJoyLoadingPose.waiting(at: 0) }
        scheduleDisplay()
    }

    private func scheduleDisplay() {
        guard started, displayLink == nil else { return }
        let link = CADisplayLink(target: displayTarget, selector: #selector(DisplayTarget.update(_:)))
        link.preferredFramesPerSecond = 30
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    private func cancelDisplay() {
        displayLink?.invalidate()
        displayLink = nil
        lastTimestamp = nil
    }

    private func update(_ display: CADisplayLink) {
        guard artwork.window != nil, artwork.bounds.width > 0, artwork.bounds.height > 0 else {
            lastTimestamp = nil
            return
        }
        let timestamp = display.timestamp
        // 切后台或换根视图时，丢弃过大的间隔，回到前台后从上次姿势继续。
        let elapsed = min(1.0 / 20, max(0, timestamp - (lastTimestamp ?? timestamp)))
        lastTimestamp = timestamp
        if var arrival {
            arrival.elapsed += elapsed
            if arrival.elapsed >= SuliJoyLoadingPose.duration {
                finish(arrival)
                return
            }
            self.arrival = arrival
            pose = arrival.entry.pulling(at: arrival.elapsed)
            arrival.movePage(CGFloat(pose.pageX / SuliJoyLoadingPose.width))
        } else if !UIAccessibility.isReduceMotionEnabled && character.isPrepared {
            waitingTime += elapsed
            pose = SuliJoyLoadingPose.waiting(at: waitingTime)
        }

        let stage = SuliJoyLoadingStage(size: artwork.bounds.size, safeBottom: artwork.safeAreaInsets.bottom, pose: pose)
        let arms = pose.arms
        drawRope(stage, arms: arms)
        character.render(pose, stage: stage, arms: arms)
        if UIAccessibility.isReduceMotionEnabled { cancelDisplay() }
    }

    private func finish(_ arrival: Arrival) {
        self.arrival = nil
        cancelDisplay()
        arrival.movePage(0)
        arrival.complete()
    }

    private func pin(_ child: UIView, in parent: UIView) {
        child.isUserInteractionEnabled = false
        parent.addSubview(child)
        constrain(child, in: parent)
    }

    private func constrain(_ child: UIView, in parent: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor)
        ])
    }

    private func drawRope(_ stage: SuliJoyLoadingStage, arms: [SuliJoyLoadingPose.Arm]) {
        let unit = CGFloat(stage.unit)
        let shadowWidth = CGFloat(92 - 8 * pose.grip) * unit
        let anchor = CGPoint(
            x: CGFloat(stage.width * (pose.pageX + 94) / SuliJoyLoadingPose.width),
            y: CGFloat(stage.ground) - 85 * unit
        )
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        rope.shadow.frame = CGRect(
            x: CGFloat(stage.origin.x) - shadowWidth / 2,
            y: CGFloat(stage.ground) - 6 * unit,
            width: shadowWidth, height: 18 * unit
        )
        let wrists = arms.map { stage.project(stage.world($0.hand)) }
        let near = wrists[0].x > wrists[1].x ? wrists[0] : wrists[1]
        let far = wrists[0].x > wrists[1].x ? wrists[1] : wrists[0]
        let slack = CGFloat(SuliJoyLoadingPose.mix(43, 3.6, pose.tension) + 17 * pose.free) * unit
        let caughtX = SuliJoyLoadingPose.mix(Float(near.x), stage.width * 72 / SuliJoyLoadingPose.width, pose.free * 0.63)
        let bundleX = SuliJoyLoadingPose.mix(Float(far.x), stage.width * 61 / SuliJoyLoadingPose.width, pose.free * 0.61)
        let caught = CGPoint(x: CGFloat(caughtX), y: near.y + CGFloat(28 * pose.free) * unit)
        let bundle = CGPoint(x: CGFloat(bundleX), y: far.y + CGFloat(34 * pose.free) * unit)
        let path = CGMutablePath()
        path.move(to: anchor)
        path.addCurve(
            to: caught,
            control1: CGPoint(x: anchor.x + (caught.x - anchor.x) * 0.30, y: anchor.y + slack),
            control2: CGPoint(x: anchor.x + (caught.x - anchor.x) * 0.74, y: caught.y + slack)
        )
        path.addQuadCurve(
            to: bundle,
            control: CGPoint(x: (caught.x + bundle.x) / 2, y: (caught.y + bundle.y) / 2 + CGFloat(5 * (1 - pose.tension)) * unit)
        )
        if pose.coil > 0.015 {
            // 绳圈接在手里的同一条路径上，受力时随绳子收紧。
            let loopX = CGFloat(14 * pose.coil) * unit
            let loopY = CGFloat(20 * pose.coil) * unit
            func loop(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: bundle.x + loopX * x, y: bundle.y + loopY * y)
            }
            path.addCurve(to: loop(1.51, 0.46), control1: loop(0.26, 0.90), control2: loop(1.60, 1.44))
            path.addCurve(to: loop(0.26, 0.80), control1: loop(1.42, -0.21), control2: loop(0.21, 0.06))
            path.addCurve(to: loop(1.78, 0.59), control1: loop(0.32, 1.47), control2: loop(1.82, 1.55))
            path.addCurve(to: loop(0.40, 0.49), control1: loop(1.74, -0.10), control2: loop(0.37, -0.14))
            path.addQuadCurve(to: loop(0.93, 1.45), control: loop(0.46, 1.15))
        }

        let strokes: [(CAShapeLayer, CGFloat)] = [(rope.edge, 3.9), (rope.fiber, 2.32), (rope.braid, 0.82)]
        for (layer, width) in strokes {
            layer.path = path
            layer.lineWidth = width * unit
            layer.opacity = pose.rope
        }
        rope.braid.lineDashPattern = [NSNumber(value: Double(unit)), NSNumber(value: Double(3.1 * unit))]
        let hookVisible = anchor.x < artwork.bounds.width + 7 * unit
        rope.hook.opacity = hookVisible ? pose.rope : 0
        rope.center.opacity = rope.hook.opacity
        rope.hook.lineWidth = 1.15 * unit
        rope.hook.path = CGPath(ellipseIn: CGRect(x: anchor.x - 5 * unit, y: anchor.y - 4.2 * unit, width: 10 * unit, height: 8.4 * unit), transform: nil)
        rope.center.path = CGPath(ellipseIn: CGRect(x: anchor.x - 1.75 * unit, y: anchor.y - 1.48 * unit, width: 3.5 * unit, height: 2.96 * unit), transform: nil)
        CATransaction.commit()
    }
}
