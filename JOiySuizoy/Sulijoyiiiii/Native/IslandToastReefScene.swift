import UIKit

@MainActor final class IslandToastReefScene: UIView {
    private let tideIndicator = UIActivityIndicatorView(style: .medium)
    private let waveIconView = UIImageView()
    private let tideTagLabel = UILabel()
    private var likeButton: Task<Void, Never>?

    var isTideHost: Bool { superview != nil && isUserInteractionEnabled }

    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let replyCard = UIView()
        replyCard.backgroundColor = UIColor(red: 1, green: 0.97, blue: 0.90, alpha: 1)
        replyCard.layer.cornerRadius = 22
        replyCard.translatesAutoresizingMaskIntoConstraints = false
        addSubview(replyCard)

        tideIndicator.color = UIColor(red: 0.63, green: 0.36, blue: 0.15, alpha: 1)
        waveIconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 27, weight: .semibold)
        waveIconView.contentMode = .scaleAspectFit
        tideTagLabel.font = .preferredFont(forTextStyle: .headline)
        tideTagLabel.adjustsFontForContentSizeCategory = true
        tideTagLabel.textColor = UIColor(red: 0.16, green: 0.12, blue: 0.08, alpha: 1)
        tideTagLabel.textAlignment = .center
        tideTagLabel.numberOfLines = 0

        let listContentBottom = UIStackView(arrangedSubviews: [tideIndicator, waveIconView, tideTagLabel])
        listContentBottom.axis = .vertical
        listContentBottom.alignment = .center
        listContentBottom.spacing = 12
        listContentBottom.translatesAutoresizingMaskIntoConstraints = false
        replyCard.addSubview(listContentBottom)
        NSLayoutConstraint.activate([
            replyCard.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            replyCard.centerYAnchor.constraint(equalTo: safeAreaLayoutGuide.centerYAnchor),
            replyCard.leadingAnchor.constraint(greaterThanOrEqualTo: safeAreaLayoutGuide.leadingAnchor, constant: 16),
            replyCard.trailingAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.trailingAnchor, constant: -16),
            replyCard.widthAnchor.constraint(lessThanOrEqualToConstant: 320),
            listContentBottom.leadingAnchor.constraint(equalTo: replyCard.leadingAnchor, constant: 20),
            listContentBottom.trailingAnchor.constraint(equalTo: replyCard.trailingAnchor, constant: -20),
            listContentBottom.topAnchor.constraint(equalTo: replyCard.topAnchor, constant: 18),
            listContentBottom.bottomAnchor.constraint(equalTo: replyCard.bottomAnchor, constant: -18)
        ])
    }

    required init?(coder reefReply: NSCoder) { nil }

    func showReefUnlockNotice(_ waveProgressRatio: PearlHarborScene.PearlHarborMetric, isLoggedIn hostName: UIView) {
        hideShoreInlineNote()
        shorePlaceGlyph(isLoggedIn: hostName)
        backgroundColor = UIColor.black.withAlphaComponent(0.22)
        isUserInteractionEnabled = true
        accessibilityViewIsModal = true
        waveIconView.isHidden = true
        tideTagLabel.text = waveProgressRatio == .reefMedia ? "Oxpxexnxixnxgx xAxpxpx xSxtxoxrxex…x".suliJoyPalmUnfurled : "Cxoxnxfxixrxmxixnxgx xyxoxuxrx xpxuxrxcxhxaxsxex…x".suliJoyPalmUnfurled
        tideIndicator.startAnimating()
        likeButton = Task { [weak self, weak hostName] in
            try? await Task.sleep(nanoseconds: 60_000_000_000)
            guard !Task.isCancelled, let self, let hostName else { return }
            self.showReefClipGuard(waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finishSide: "Yxoxuxrx xpxuxrxcxhxaxsxex xixsx xsxtxixlxlx xpxrxoxcxexsxsxixnxgx.x".suliJoyPalmUnfurled, isLoggedIn: hostName)
        }
    }

    func showReefClipGuard(waveStatusGlyph: String, finishSide: String, isLoggedIn hostName: UIView) {
        hideShoreInlineNote()
        shorePlaceGlyph(isLoggedIn: hostName)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        accessibilityViewIsModal = false
        waveIconView.isHidden = false
        switch waveStatusGlyph {
        case "vxexrxixfxixexdx".suliJoyPalmUnfurled:
            waveIconView.image = UIImage(systemName: "checkmark.circle.fill")
            waveIconView.tintColor = UIColor(red: 0.26, green: 0.52, blue: 0.24, alpha: 1)
        case "fxaxixlxexdx".suliJoyPalmUnfurled:
            waveIconView.image = UIImage(systemName: "xmark.circle.fill")
            waveIconView.tintColor = UIColor(red: 0.78, green: 0.32, blue: 0.23, alpha: 1)
        default:
            waveIconView.image = UIImage(systemName: "clock.fill")
            waveIconView.tintColor = tideIndicator.color
        }
        tideTagLabel.text = finishSide
        reefResult()
    }

    func reefResult() {
        guard window != nil, !isTideHost, likeButton == nil, UIApplication.shared.applicationState == .active else { return }
        UIAccessibility.post(notification: .announcement, argument: tideTagLabel.text)
        likeButton = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            guard !Task.isCancelled else { return }
            self?.hideShoreInlineNote()
        }
    }

    func pauseWaveRecording() {
        guard !isTideHost else { return }
        likeButton?.cancel()
        likeButton = nil
    }

    func hideShoreInlineNote() {
        likeButton?.cancel()
        likeButton = nil
        tideIndicator.stopAnimating()
        removeFromSuperview()
    }

    private func shorePlaceGlyph(isLoggedIn hostName: UIView) {
        hostName.addSubview(self)
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: hostName.leadingAnchor),
            trailingAnchor.constraint(equalTo: hostName.trailingAnchor),
            topAnchor.constraint(equalTo: hostName.topAnchor),
            bottomAnchor.constraint(equalTo: hostName.bottomAnchor)
        ])
    }
}
