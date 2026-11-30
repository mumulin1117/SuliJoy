import SafariServices
import UIKit
import WebKit

@MainActor private final class SuliJoyStartupScriptRelay: NSObject, WKScriptMessageHandler {
    weak var owner: SuliJoyStartupWebController?

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        owner?.receive(message)
    }
}

@MainActor final class SuliJoyStartupWebController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    enum Content {
        case auth(fillAccount: Bool)
        case remote(SuliJoyStartupDestination)
    }

    let address: URL
    let content: Content
    private let websiteDataStore: WKWebsiteDataStore
    var onConfirmation: ((SuliJoyStartupDestination.Page) -> Void)?
    var onHandoff: (([String: Any], [String: Any]?, Bool, String?) -> Void)?
    var onAccount: (([String: Any]) -> Void)?
    var onBusinessMessage: (([String: Any]) -> Void)?
    var onReady: ((SuliJoyStartupDestination.Page) -> Void)?
    var onUnavailable: (() -> Void)?
    private(set) var webView: WKWebView!
    private(set) var ready = false
    private(set) var page: SuliJoyStartupDestination.Page
    private var activeNavigation: WKNavigation?
    private var committedNavigation: WKNavigation?
    private(set) var businessDocumentID: String?
    private let usesArrivalLoading: Bool
    private let usesFloatingArrivalLoading: Bool
    private var arrivalLoading: SuliJoyLookLoadingView?
    private var purchaseFeedback: SuliJoyBusinessPurchaseFeedback?
    private var purchaseFeedbackOrder: String?
    private var isRevealingArrival = false
    private var closed = false
    var businessMediaAuthorized = false
    private var messageInFlight = false
    private var keyboardBottom: NSLayoutConstraint?
    private let relay = SuliJoyStartupScriptRelay()
    private let loading = UIActivityIndicatorView(style: .large)
    private let retry = UIButton(type: .system)
    private static let submittedWorld = WKContentWorld.world(name: "SuliJoySubmittedAccount")

    init(
        address: URL, content: Content, websiteDataStore: WKWebsiteDataStore? = nil,
        arrivalLoading: SuliJoyLookLoadingView? = nil
    ) {
        self.address = address
        self.content = content
        self.websiteDataStore = websiteDataStore ?? .nonPersistent()
        self.arrivalLoading = arrivalLoading
        usesArrivalLoading = arrivalLoading != nil
        usesFloatingArrivalLoading = arrivalLoading?.isFloating == true
        if case .remote(let destination) = content {
            page = destination.page
        } else {
            page = .web
        }
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 1, green: 0.95, blue: 0.93, alpha: 1)
        if usesArrivalLoading { view.clipsToBounds = true }
        relay.owner = self
        let config = WKWebViewConfiguration()
        config.websiteDataStore = websiteDataStore
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let scripts = config.userContentController
        switch content {
        case .auth(let fillAccount):
            scripts.add(relay, name: "openUrl")
            scripts.add(relay, contentWorld: Self.submittedWorld, name: "sulijoyAccount")
            scripts.addUserScript(WKUserScript(
                source: Self.trackAccount(fillAccount: fillAccount),
                injectionTime: .atDocumentStart, forMainFrameOnly: true, in: Self.submittedWorld
            ))
            scripts.addUserScript(WKUserScript(
                source: Self.trackHandoff, injectionTime: .atDocumentStart, forMainFrameOnly: true
            ))
        case .remote:
            config.preferences.javaScriptCanOpenWindowsAutomatically = false
            for name in ["sulijoyWelcome", "sulijoyCommunityRules", "acceptLagoonControl"] {
                scripts.add(relay, name: name)
            }
            if page == .web {
                scripts.addUserScript(WKUserScript(
                    source: Self.identifyBusinessDocument, injectionTime: .atDocumentStart, forMainFrameOnly: true
                ))
            }
            if page != .web {
                scripts.addUserScript(WKUserScript(
                    source: Self.onboardingGestures, injectionTime: .atDocumentEnd, forMainFrameOnly: true
                ))
            }
        }
        let web = WKWebView(frame: .zero, configuration: config)
        webView = web
        web.navigationDelegate = self
        web.uiDelegate = self
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.backgroundColor = .clear
        if usesArrivalLoading { web.underPageBackgroundColor = .clear }
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.scrollView.keyboardDismissMode = .interactive
        web.scrollView.bounces = page == .web
        if case .remote = content { web.allowsBackForwardNavigationGestures = page == .web }
        web.allowsLinkPreview = false
        web.translatesAutoresizingMaskIntoConstraints = false
        loading.translatesAutoresizingMaskIntoConstraints = false
        retry.translatesAutoresizingMaskIntoConstraints = false
        retry.setTitle("Couldn’t load. Tap to retry", for: .normal)
        retry.addTarget(self, action: #selector(loadPage), for: .touchUpInside)
        view.addSubview(web)
        if !usesArrivalLoading { view.addSubview(loading) }
        view.addSubview(retry)
        let bottom = web.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        keyboardBottom = bottom
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: view.topAnchor),
            web.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottom,
            retry.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            retry.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            retry.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        if !usesArrivalLoading {
            NSLayoutConstraint.activate([
                loading.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
                loading.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
            ])
        }
        if case .auth = content {
            for name in [UIResponder.keyboardWillShowNotification, UIResponder.keyboardWillHideNotification,
                         UIResponder.keyboardWillChangeFrameNotification] {
                NotificationCenter.default.addObserver(self, selector: #selector(keyboardChanged), name: name, object: nil)
            }
        }
        loadPage()
    }

    @objc private func loadPage() {
        guard !closed else { return }
        clearPurchaseFeedback()
        stopBusinessMedia()
        ready = false
        messageInFlight = false
        committedNavigation = nil
        businessDocumentID = nil
        retry.isHidden = true
        if usesArrivalLoading {
            webView.transform = .identity
            webView.isUserInteractionEnabled = false
            let backdrop = arrivalLoading ?? SuliJoyLookLoadingView(floating: usesFloatingArrivalLoading)
            arrivalLoading = backdrop
            backdrop.cover(in: view)
            webView.isHidden = false
        } else {
            loading.startAnimating()
            webView.isHidden = true
        }
        switch content {
        case .auth:
            let authDirectory = URL(fileURLWithPath: address.deletingLastPathComponent().path, isDirectory: true)
            activeNavigation = webView.loadFileURL(address, allowingReadAccessTo: authDirectory)
        case .remote:
            activeNavigation = webView.load(URLRequest(url: address, timeoutInterval: 20))
        }
    }

    private func clearArrivalLoading() {
        isRevealingArrival = false
        arrivalLoading?.stop()
        arrivalLoading?.removeFromSuperview()
        arrivalLoading = nil
        if let webView {
            webView.transform = .identity
            webView.isUserInteractionEnabled = true
        }
    }

    private func finishArrivalLoading() {
        guard let arrivalLoading, !isRevealingArrival else { return }
        isRevealingArrival = true
        arrivalLoading.reveal(webView, in: view) { [weak self] in
            self?.clearArrivalLoading()
        }
    }

    func coverForNativeArrival() -> SuliJoyLookLoadingView {
        clearArrivalLoading()
        let loading = SuliJoyLookLoadingView(snapshot: webView.snapshotView(afterScreenUpdates: false))
        webView.isUserInteractionEnabled = false
        loading.cover(in: view)
        return loading
    }

    func close() {
        stopBusinessMedia()
        closed = true
        ready = false
        businessDocumentID = nil
        clearPurchaseFeedback()
        clearArrivalLoading()
        NotificationCenter.default.removeObserver(self)
        guard let webView else { return }
        webView.stopLoading()
        webView.navigationDelegate = nil
        webView.uiDelegate = nil
        webView.configuration.userContentController.removeAllScriptMessageHandlers()
        webView.configuration.userContentController.removeAllUserScripts()
    }

    @objc private func keyboardChanged(_ note: Notification) {
        guard let window = view.window,
              let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let localFrame = view.convert(frame, from: window.screen.coordinateSpace)
        let height = localFrame.maxY >= view.bounds.maxY - 1 ? max(0, view.bounds.maxY - localFrame.minY) : 0
        keyboardBottom?.constant = note.name == UIResponder.keyboardWillHideNotification ? 0 : -height
        if height > 0 {
            webView.evaluateJavaScript("document.documentElement.style.setProperty('--native-safe-bottom','0px')")
        } else {
            webView.evaluateJavaScript("document.documentElement.style.removeProperty('--native-safe-bottom')")
        }
        let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        let curve = note.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? 7
        UIView.animate(withDuration: duration, delay: 0, options: UIView.AnimationOptions(rawValue: curve << 16)) {
            self.view.layoutIfNeeded()
        }
    }

    private func trusted(_ url: URL?) -> Bool {
        guard let url else { return false }
        if address.isFileURL {
            return url.isFileURL && url.standardizedFileURL.path == address.standardizedFileURL.path
        }
        guard SuliJoyStartupJSON.sameOrigin(url, address) else { return false }
        if case .remote(let destination) = content, destination.page != .web,
           committedNavigation != nil || ready {
            // 同源重定向结束后，仍校验欢迎页或规则页的主文档路径。
            return url.path == webView.url?.path
        }
        return true
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard !closed, let url = action.request.url else { return .cancel }
        if action.targetFrame == nil {
            guard canOpenBusinessLink(from: action), SuliJoyStartupJSON.browserURL(url.absoluteString) != nil else { return .cancel }
            return .allow
        }
        if case .remote = content, page == .web,
           let storeURL = SuliJoyStartupJSON.browserURL(url.absoluteString), storeURL.scheme == "itms-apps" {
            if canOpenBusinessLink(from: action) { openBusinessLink(storeURL.absoluteString) }
            return .cancel
        }
        if action.targetFrame?.isMainFrame == false {
            if case .remote = content, page == .web, url.absoluteString == "about:srcdoc" { return .allow }
            return SuliJoyStartupJSON.https(url.absoluteString) != nil || url.absoluteString == "about:blank" ? .allow : .cancel
        }
        if trusted(url), !action.shouldPerformDownload { return .allow }
        if canOpenBusinessLink(from: action) {
            openBusinessLink(url.absoluteString)
        } else if case .remote = content, page != .web, !action.shouldPerformDownload,
                  action.navigationType == .linkActivated, action.sourceFrame.isMainFrame,
                  trusted(action.sourceFrame.request.url), trusted(webView.url) {
            openBusinessLink(url.absoluteString)
        }
        return .cancel
    }

    func webView(
        _ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
        for action: WKNavigationAction, windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard action.targetFrame == nil, canOpenBusinessLink(from: action),
              let url = action.request.url else { return nil }
        openBusinessLink(url.absoluteString)
        return nil
    }

    private var isVisibleBusinessPage: Bool {
        guard case .remote = content, !closed, ready, page == .web, businessDocumentID != nil,
              viewIfLoaded?.window != nil, UIApplication.shared.applicationState != .background else { return false }
        return trusted(webView.url)
    }

    private func canOpenBusinessLink(from action: WKNavigationAction) -> Bool {
        isVisibleBusinessPage && action.sourceFrame.isMainFrame && trusted(action.sourceFrame.request.url) &&
            (action.request.httpMethod ?? "GET") == "GET"
    }

    func webView(_ webView: WKWebView, decidePolicyFor response: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        guard response.isForMainFrame else { return .allow }
        guard response.canShowMIMEType, trusted(response.response.url),
              (response.response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? address.isFileURL else {
            failed()
            return .cancel
        }
        return .allow
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        if isRevealingArrival { clearArrivalLoading() }
        clearPurchaseFeedback()
        stopBusinessMedia()
        businessMediaAuthorized = false
        activeNavigation = navigation
        committedNavigation = nil
        ready = false
        businessDocumentID = nil
        messageInFlight = false
        onUnavailable?()
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        if navigation === activeNavigation { committedNavigation = navigation }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard !closed, navigation === activeNavigation, trusted(webView.url) else { return }
        Task { [weak self] in
            guard let self else { return }
            // 通用入口名以页面声明补充判断，避免把业务站的 index.html 当作欢迎页。
            if case .remote(let destination) = self.content, destination.page == .web {
                let document = try? await webView.evaluateJavaScript("""
                    ({ page: document.querySelector('main[data-page]')?.dataset.page ?? '',
                       id: window.sulijoyBusinessDocumentID ?? '' })
                    """) as? [String: String]
                guard self.activeNavigation === navigation, !self.closed else { return }
                if let url = webView.url { self.page = SuliJoyStartupDestination.Page(url: url) }
                if document?["page"] == "welcome" { self.page = .welcome }
                if document?["page"] == "community" { self.page = .community }
                if self.page != .web {
                    webView.scrollView.bounces = false
                    webView.allowsLinkPreview = false
                    _ = try? await webView.evaluateJavaScript(Self.onboardingGestures)
                } else {
                    self.businessDocumentID = SuliJoyStartupJSON.text(document?["id"], limit: 64)
                }
                webView.scrollView.bounces = self.page == .web
                webView.allowsBackForwardNavigationGestures = self.page == .web
            }
            guard self.activeNavigation === navigation, !self.closed else { return }
            self.ready = true
            self.loading.stopAnimating()
            self.finishArrivalLoading()
            webView.isHidden = false
            self.applyBusinessInsets()
            self.onReady?(self.page)
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        if navigation === activeNavigation { failed() }
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        if navigation === activeNavigation && (error as NSError).code != NSURLErrorCancelled { failed() }
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if usesArrivalLoading { failed() }
        else { loadPage() }
    }

    private func failed() {
        guard !closed else { return }
        clearPurchaseFeedback()
        stopBusinessMedia()
        businessMediaAuthorized = false
        ready = false
        committedNavigation = nil
        businessDocumentID = nil
        onUnavailable?()
        clearArrivalLoading()
        loading.stopAnimating()
        webView.isHidden = true
        retry.isHidden = false
    }

    @available(iOS 15.0, *)
    func webView(
        _ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
        initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
        decisionHandler: @escaping (WKPermissionDecision) -> Void
    ) {
        if case .auth = content, address.isFileURL, frame.isMainFrame, trusted(frame.request.url),
           trusted(webView.url), webView.url?.fragment == "/register/face", type == .camera {
            // WebKit 已检查系统相机权限，内置活体页沿用该授权。
            decisionHandler(.grant)
        } else if businessMediaAuthorized, isVisibleBusinessPage, frame.isMainFrame,
                  let url = webView.url, trusted(frame.request.url),
                  origin.protocol.lowercased() == "https", origin.host.lowercased() == url.host?.lowercased(),
                  origin.port == 0 || origin.port == 443 {
            // 系统相机和麦克风授权由 WebKit 检查，可信主文档无需再弹网页确认。
            decisionHandler(.grant)
        } else {
            decisionHandler(.deny)
        }
    }

    fileprivate func receive(_ message: WKScriptMessage) {
        guard !closed, message.webView === webView, message.frameInfo.isMainFrame,
              trusted(message.frameInfo.request.url), trusted(webView.url) else { return }
        // 网页已经可操作时允许现有确认按钮工作，不必等其余资源全部下载。
        let isVisibleConfirmation = usesArrivalLoading && committedNavigation != nil &&
            (message.name == "sulijoyWelcome" || message.name == "sulijoyCommunityRules")
        guard ready || isVisibleConfirmation else { return }
        switch content {
        case .auth(let fillAccount):
            if fillAccount, message.name == "sulijoyAccount",
               let account = SuliJoyStartupJSON.object(message.body), !messageInFlight {
                messageInFlight = true
                onAccount?(account)
            } else if message.name == "openUrl", !messageInFlight,
                      let url = SuliJoyStartupJSON.https(message.body) {
                messageInFlight = true
                readHandoff(url)
            }
        case .remote:
            guard let body = SuliJoyStartupJSON.object(message.body) else { return }
            var confirmation = page
            if page == .web, webView.url?.path == address.path {
                // 部署地址可任意命名，主文档的专用桥接消息仍可标识欢迎页或规则页。
                for candidate in [SuliJoyStartupDestination.Page.welcome, .community] {
                    if candidate.accepts(handler: message.name, body: body) {
                        confirmation = candidate
                        break
                    }
                }
            }
            if confirmation.accepts(handler: message.name, body: body), !messageInFlight {
                messageInFlight = true
                onConfirmation?(confirmation)
            } else if page == .web, message.name == "acceptLagoonControl" {
                onBusinessMessage?(body)
            }
        }
    }

    private func readHandoff(_ url: URL) {
        let navigation = activeNavigation
        Task { [weak self] in
            guard let self else { return }
            let handoff = try? await self.webView.callAsyncJavaScript(
                "return window.sulijoyHandoff(address);",
                arguments: ["address": url.absoluteString], in: nil, contentWorld: .page
            ) as? [String: Any]
            let account = try? await self.webView.callAsyncJavaScript(
                "return window.sulijoySubmittedAccount();", arguments: [:],
                in: nil, contentWorld: Self.submittedWorld
            ) as? [String: Any]
            guard !self.closed, self.ready, self.trusted(self.webView.url),
                  self.activeNavigation === navigation else { return }
            guard let handoff, let body = SuliJoyStartupJSON.object(handoff["body"]) else {
                self.allowRetry("The authentication service did not provide a usable page. Please try again.", reloadAuth: true)
                return
            }
            let submittedEmail = SuliJoyStartupJSON.text(account?["email"], limit: 254)
            let openAccount = SuliJoyStartupJSON.text(handoff["openAccount"], limit: 254)
            let loginAccount = submittedEmail != nil && submittedEmail == openAccount ? account : nil
            let submittedNickname = SuliJoyStartupJSON.text(account?["nickname"], limit: 120)
            let handoffNickname = SuliJoyStartupJSON.text(handoff["nickname"], limit: 120) ?? openAccount
            let nickname = submittedNickname == handoffNickname ? submittedNickname : nil
            self.onHandoff?(body, loginAccount, handoff["registered"] as? Bool == true, nickname)
        }
    }

    func allowRetry(_ message: String, reloadAuth: Bool = false) {
        messageInFlight = false
        webView.evaluateJavaScript("window.dispatchEvent(new Event('sulijoy:navigation-failed'))")
        let alert = UIAlertController(title: "Couldn’t continue", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            if reloadAuth { self?.loadPage() }
        })
        present(alert, animated: true)
    }

    func openBusinessLink(_ value: Any?, completion: ((Bool) -> Void)? = nil) {
        guard !closed, viewIfLoaded?.window != nil, presentedViewController == nil,
              UIApplication.shared.applicationState == .active,
              let url = SuliJoyStartupJSON.browserURL(value) else {
            completion?(false)
            return
        }
        if page == .web {
            guard isVisibleBusinessPage else {
                completion?(false)
                return
            }
            stopBusinessMedia()
        } else if url.scheme == "https" {
            present(SFSafariViewController(url: url), animated: true)
            completion?(true)
            return
        } else if url.scheme != "itms-apps" {
            completion?(false)
            return
        }
        UIApplication.shared.open(url) { completion?($0) }
    }

    func stopBusinessMedia() {
        guard case .remote = content, businessDocumentID != nil else { return }
        webView.setCameraCaptureState(.none, completionHandler: nil)
        webView.setMicrophoneCaptureState(.none, completionHandler: nil)
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        applyBusinessInsets()
    }

    private func applyBusinessInsets() {
        guard ready, let documentID = businessDocumentID, trusted(webView.url) else { return }
        let insets = view.safeAreaInsets
        webView.callAsyncJavaScript(
            """
            if (window.sulijoyBusinessDocumentID === documentID) {
              for (const [edge, value] of Object.entries(insets)) {
                document.documentElement.style.setProperty('--sulijoy-safe-area-' + edge, value + 'px');
              }
            }
            """,
            arguments: ["documentID": documentID,
                        "insets": ["top": insets.top, "right": insets.right, "bottom": insets.bottom, "left": insets.left]],
            in: nil, in: .page, completionHandler: nil
        )
    }

    func beginPurchaseFeedback(order: String, forDocument documentID: String) {
        guard ready, businessDocumentID == documentID else { return }
        purchaseFeedback?.hide()
        purchaseFeedbackOrder = order
    }

    func showPurchaseProgress(_ progress: SuliJoyBusinessPurchase.Progress, order: String, forDocument documentID: String) {
        guard ready, businessDocumentID == documentID, purchaseFeedbackOrder == order else { return }
        webView.endEditing(true)
        let feedback = purchaseFeedback ?? SuliJoyBusinessPurchaseFeedback()
        purchaseFeedback = feedback
        feedback.showProgress(progress, in: view)
    }

    func deliverPurchaseResult(_ result: [String: Any], forDocument documentID: String, showFailure: Bool = false) {
        post(result, forDocument: documentID)
        guard ready, businessDocumentID == documentID, let status = result["status"] as? String,
              let order = result["lagoonRuleSheet"] as? String, let message = result["message"] as? String else { return }
        let tracked = purchaseFeedbackOrder == order
        let blocking = purchaseFeedback?.isBlocking == true
        // 后台补验仍回传网页，只有当前页面发起的订单才更新原生提示。
        guard tracked || (showFailure && status == "failed" && !blocking) else { return }
        if status == "cancelled" {
            clearPurchaseFeedback()
            return
        }
        if blocking, result["reason"] as? String == "purchaseInProgress" { return }
        if tracked, status != "pending" { purchaseFeedbackOrder = nil }
        let feedback = purchaseFeedback ?? SuliJoyBusinessPurchaseFeedback()
        purchaseFeedback = feedback
        feedback.showResult(status: status, message: message, in: view)
    }

    func finishPurchaseFeedback(order: String, forDocument documentID: String) {
        guard ready, businessDocumentID == documentID, purchaseFeedbackOrder == order,
              purchaseFeedback?.isBlocking == true else { return }
        clearPurchaseFeedback()
    }

    func resumePurchaseFeedback() {
        purchaseFeedback?.resumeResult()
    }

    func pausePurchaseFeedback() {
        purchaseFeedback?.pauseResult()
    }

    private func clearPurchaseFeedback() {
        purchaseFeedback?.hide()
        purchaseFeedback = nil
        purchaseFeedbackOrder = nil
    }

    func post(_ body: [String: Any], forDocument expectedID: String? = nil) {
        guard !closed, ready, page == .web, let documentID = businessDocumentID,
              expectedID == nil || expectedID == documentID,
              trusted(webView.url), JSONSerialization.isValidJSONObject(body) else { return }
        let navigation = activeNavigation
        Task { [weak self] in
            guard let self, self.ready, self.activeNavigation === navigation,
                  self.businessDocumentID == documentID, self.trusted(self.webView.url) else { return }
            // 异步调用送达 WebKit 时，主文档可能已经更换。
            _ = try? await self.webView.callAsyncJavaScript(
                """
                if (window.sulijoyBusinessDocumentID === documentID) {
                  if (payload.event === 'nativeOpenState') {
                    window.dispatchEvent(new CustomEvent('nativeOpenState', { detail: payload }));
                  }
                  window.dispatchEvent(new MessageEvent('message', { data: payload }));
                }
                """,
                arguments: ["payload": body, "documentID": documentID], in: nil, contentWorld: .page
            )
        }
    }

    private static let identifyBusinessDocument = """
    (() => {
      const id = crypto.getRandomValues(new Uint32Array(4)).join('-');
      let state = Object.freeze({event: 'sulijoyBusinessState', version: 1, business: false,
        subscribed: false, purchaseEnabled: false, reason: 'pageLoading'});
      Object.defineProperty(window, 'sulijoyBusinessDocumentID', { value: id });
      Object.defineProperty(window, 'sulijoyBusinessState', { get: () => state });
      window.addEventListener('message', ({source, data}) => {
        if (source === null && data?.event === 'sulijoyBusinessState' && data.version === 1) {
          state = Object.freeze({...data});
        }
      });
    })();
    """

    private static func trackAccount(fillAccount: Bool) -> String {
        """
        (() => {
          const completion = \(fillAccount ? "true" : "false");
          let account = null;
          function remember(event) {
            const form = event.type === 'submit' ? event.target : event.target.form;
            if (!(form instanceof HTMLFormElement)) return;
            const route = location.hash.split('?')[0];
            if (route === '#/register/nickname' && form.id === 'register-form' && event.type === 'submit') {
              const nickname = form.querySelector('input[autocomplete=nickname]')?.value.trim();
              account = nickname ? { nickname } : null;
              return;
            }
            if (route !== '#/login' || form.id !== 'login-form') return;
            if (event.type === 'keydown' && (event.key !== 'Enter' || event.repeat || event.isComposing ||
                event.target.name !== 'Password')) return;
            const submit = document.querySelector('button[form=login-form][type=submit]');
            if (submit?.disabled) return;
            const email = form.querySelector('input[autocomplete=username]')?.value.trim();
            const password = form.querySelector('input[autocomplete=current-password]')?.value;
            if (!email || !password) return;
            account = { email, password };
            if (completion) {
              event.preventDefault();
              event.stopImmediatePropagation();
              window.webkit.messageHandlers.sulijoyAccount.postMessage(account);
              account = null;
            }
          }
          document.addEventListener('submit', remember, true);
          document.addEventListener('keydown', remember, true);
          window.sulijoySubmittedAccount = () => {
            const route = location.hash.split('?')[0];
            let submitted = null;
            if (route === '#/login' && account?.email) submitted = account;
            if ((route === '#/register/nickname' || route === '#/register/face') && account?.nickname) {
              submitted = account;
            }
            account = null;
            return submitted;
          };
        })();
        """
    }

    private static let trackHandoff = """
    (() => {
      let handoffs = [];
      let faceAttempt = 0;
      let alreadyVerified = false;
      const currentRoute = () => location.hash.split('?')[0];
      window.addEventListener('hashchange', event => {
        const previous = new URL(event.oldURL).hash.split('?')[0];
        if (previous === '#/register/face' && currentRoute() !== previous) {
          faceAttempt += 1;
          alreadyVerified = false;
          handoffs = handoffs.filter(item => item.route !== previous);
        }
      });
      const nativeFetch = window.fetch;
      window.fetch = async function(...args) {
        const route = currentRoute();
        const attempt = faceAttempt;
        const response = await nativeFetch.apply(this, args);
        try {
          const request = new URL(typeof args[0] === 'string' ? args[0] : args[0].url, location.href);
          const method = args[1]?.method ?? args[0]?.method;
          if (request.origin !== '\(SuliJoyStartupIdentity.faceOrigin)' || method !== 'POST' ||
              !response.ok || response.url !== request.href || currentRoute() !== route) return response;
          const open = request.pathname === '/client/face-verification/open';
          const result = request.pathname === '/client/face-verification/result';
          const session = request.pathname === '/client/face-verification/session';
          const onFace = route === '#/register/face';
          if (!open && !(onFace && (result || session))) return response;
          const fields = JSON.parse(args[1]?.body || '{}');
          const body = await response.clone().json();
          if (currentRoute() !== route || attempt !== faceAttempt || args[1]?.signal?.aborted) return response;
          if (session) {
            // 只有设备已认证的会话可以授权接下来由 Open 交接注册。
            alreadyVerified = fields.consent === true && body.code === 0 && body.status === 'ALREADY_VERIFIED' &&
              body.accessMode === 'FULL' && typeof body.verificationId === 'string' && !!body.verificationId.trim();
          } else if (body.code === 0 && typeof body.h5Url === 'string' && body.h5Url.trim()) {
            const url = new URL(body.h5Url).href;
            handoffs.push({ url, route, body, result, registered: result || (onFace && alreadyVerified),
              nickname: result ? fields.nickname : undefined, openAccount: open ? fields.email : undefined });
            handoffs = handoffs.slice(-8);
          }
        } catch (_) {}
        return response;
      };
      window.sulijoyHandoff = address => {
        const url = new URL(address).href;
        const route = currentRoute();
        const matching = handoffs.filter(item => item.url === url && item.route === route).reverse();
        const selected = matching.find(item => item.result) ?? matching.find(item => !item.result);
        handoffs = [];
        alreadyVerified = false;
        return selected ?? null;
      };
    })();
    """

    private static let onboardingGestures = """
    (() => {
      if (document.documentElement.dataset.sulijoyGestures) return;
      document.documentElement.dataset.sulijoyGestures = '1';
      const style = document.createElement('style');
      style.textContent = 'html,body{overscroll-behavior:none;-webkit-touch-callout:none;user-select:none}';
      document.head.appendChild(style);
      for (const type of ['contextmenu', 'dragstart', 'gesturestart', 'gesturechange', 'dblclick']) {
        document.addEventListener(type, event => event.preventDefault(), { passive: false });
      }
      document.addEventListener('touchmove', event => {
        if (event.touches.length > 1) event.preventDefault();
      }, { passive: false });
    })();
    """
}
