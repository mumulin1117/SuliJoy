import UIKit

@MainActor final class SuliJoyBusinessPurchaseFeedback: UIView {
    private let indicator = UIActivityIndicatorView(style: .medium)
    private let icon = UIImageView()
    private let label = UILabel()
    private var dismissal: Task<Void, Never>?

    var isBlocking: Bool { superview != nil && isUserInteractionEnabled }

    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false

        let card = UIView()
        card.backgroundColor = UIColor(red: 1, green: 0.97, blue: 0.90, alpha: 1)
        card.layer.cornerRadius = 22
        card.translatesAutoresizingMaskIntoConstraints = false
        addSubview(card)

        indicator.color = UIColor(red: 0.63, green: 0.36, blue: 0.15, alpha: 1)
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 27, weight: .semibold)
        icon.contentMode = .scaleAspectFit
        label.font = .preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = UIColor(red: 0.16, green: 0.12, blue: 0.08, alpha: 1)
        label.textAlignment = .center
        label.numberOfLines = 0

        let content = UIStackView(arrangedSubviews: [indicator, icon, label])
        content.axis = .vertical
        content.alignment = .center
        content.spacing = 12
        content.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(content)
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: safeAreaLayoutGuide.centerYAnchor),
            card.leadingAnchor.constraint(greaterThanOrEqualTo: safeAreaLayoutGuide.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.trailingAnchor, constant: -16),
            card.widthAnchor.constraint(lessThanOrEqualToConstant: 320),
            content.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            content.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            content.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            content.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
    }

    required init?(coder: NSCoder) { nil }

    func showProgress(_ progress: SuliJoyBusinessPurchase.Progress, in host: UIView) {
        hide()
        place(in: host)
        backgroundColor = UIColor.black.withAlphaComponent(0.22)
        isUserInteractionEnabled = true
        accessibilityViewIsModal = true
        icon.isHidden = true
        label.text = progress == .preparing ? "Opening App Store…" : "Confirming your purchase…"
        indicator.startAnimating()
        // 等待过久只解除遮罩，StoreKit 和验单仍继续处理同一笔订单。
        dismissal = Task { [weak self, weak host] in
            try? await Task.sleep(nanoseconds: 60_000_000_000)
            guard !Task.isCancelled, let self, let host else { return }
            self.showResult(status: "pending", message: "Your purchase is still processing.", in: host)
        }
    }

    func showResult(status: String, message: String, in host: UIView) {
        hide()
        place(in: host)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        accessibilityViewIsModal = false
        icon.isHidden = false
        switch status {
        case "verified":
            icon.image = UIImage(systemName: "checkmark.circle.fill")
            icon.tintColor = UIColor(red: 0.26, green: 0.52, blue: 0.24, alpha: 1)
        case "failed":
            icon.image = UIImage(systemName: "xmark.circle.fill")
            icon.tintColor = UIColor(red: 0.78, green: 0.32, blue: 0.23, alpha: 1)
        default:
            icon.image = UIImage(systemName: "clock.fill")
            icon.tintColor = indicator.color
        }
        label.text = message
        resumeResult()
    }

    func resumeResult() {
        guard window != nil, !isBlocking, dismissal == nil, UIApplication.shared.applicationState == .active else { return }
        UIAccessibility.post(notification: .announcement, argument: label.text)
        dismissal = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            guard !Task.isCancelled else { return }
            self?.hide()
        }
    }

    func pauseResult() {
        guard !isBlocking else { return }
        dismissal?.cancel()
        dismissal = nil
    }

    func hide() {
        dismissal?.cancel()
        dismissal = nil
        indicator.stopAnimating()
        removeFromSuperview()
    }

    private func place(in host: UIView) {
        host.addSubview(self)
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: host.leadingAnchor),
            trailingAnchor.constraint(equalTo: host.trailingAnchor),
            topAnchor.constraint(equalTo: host.topAnchor),
            bottomAnchor.constraint(equalTo: host.bottomAnchor)
        ])
    }
}
