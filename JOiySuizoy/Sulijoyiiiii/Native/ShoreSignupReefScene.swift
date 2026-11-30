import SafariServices
import UIKit
import WebKit

@MainActor private final class ReefTabTideSlot: NSObject, WKScriptMessageHandler {
    weak var reefBloom: ShoreSignupReefScene?

    func userContentController(_ viewController: WKUserContentController, didReceive finishSide: WKScriptMessage) {
        reefBloom?.reportMoment(finishSide)
    }
}

@MainActor final class ShoreSignupReefScene: UIViewController, WKNavigationDelegate, WKUIDelegate {
    enum LagoonRuleTideMeasure {
        case reefGateEnvelope(removeIslandAccountNow: Bool)
        case coastalChic(ShellWardrobeEntry)
    }

    let searchSize: URL
    let listContentBottom: LagoonRuleTideMeasure
    private let portraitData: WKWebsiteDataStore
    var onStylistTap: ((ShellWardrobeEntry.LagoonRuleReefScene) -> Void)?
    var onReefRemove: (([String: Any], [String: Any]?, Bool, String?) -> Void)?
    var onShoreTap: (([String: Any]) -> Void)?
    var onShorelineFlagTap: (([String: Any]) -> Void)?
    var onWaveTap: ((ShellWardrobeEntry.LagoonRuleReefScene) -> Void)?
    var onTideJoin: (() -> Void)?
    private(set) var reefCinemaView: WKWebView!
    private(set) var harborShelfReady = false
    private(set) var weaveShellCovePage: ShellWardrobeEntry.LagoonRuleReefScene
    private var activeReefTile: WKNavigation?
    private var reefNavigation: WKNavigation?
    private(set) var lagoonGuestID: String?
    private let arrivalScene: Bool
    private let closeMistAndSailToArrival: Bool
    private var isLoading: ArrivalScenePack?
    private var stitchPearlHarborScene: IslandToastReefScene?
    private var fetchPearlHarborShelves: String?
    private var isCurrentIslander = false
    private var reefSource = false
    var renderMomentMedia = false
    private var toastInDuration = false
    private var keyboardInset: NSLayoutConstraint?
    private let eulaCapsule = ReefTabTideSlot()
    private let shoreMotionLayer = UIActivityIndicatorView(style: .large)
    private let sideInset = UIButton(type: .system)
    private static let reefPlayButton = WKContentWorld.world(name: "SuliJoySubmittedAccount")

    init(
        searchSize: URL, listContentBottom: LagoonRuleTideMeasure, portraitData: WKWebsiteDataStore? = nil,
        isLoading: ArrivalScenePack? = nil
    ) {
        self.searchSize = searchSize
        self.listContentBottom = listContentBottom
        self.portraitData = portraitData ?? .nonPersistent()
        self.isLoading = isLoading
        arrivalScene = isLoading != nil
        closeMistAndSailToArrival = isLoading?.isChecked == true
        if case .coastalChic(let reefDestination) = listContentBottom {
            weaveShellCovePage = reefDestination.weaveShellCovePage
        } else {
            weaveShellCovePage = .talkSpace
        }
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder reefReply: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 1, green: 0.95, blue: 0.93, alpha: 1)
        if arrivalScene { view.clipsToBounds = true }
        eulaCapsule.reefBloom = self
        let harborSpace = WKWebViewConfiguration()
        harborSpace.websiteDataStore = portraitData
        harborSpace.allowsInlineMediaPlayback = true
        harborSpace.mediaTypesRequiringUserActionForPlayback = []
        let crownHeight = harborSpace.userContentController
        switch listContentBottom {
        case .reefGateEnvelope(let removeIslandAccountNow):
            crownHeight.add(eulaCapsule, name: "openUrl")
            crownHeight.add(eulaCapsule, contentWorld: Self.reefPlayButton, name: "sulijoyAccount")
            crownHeight.addUserScript(WKUserScript(
                source: Self.askIslandAccountRemoval(removeIslandAccountNow: removeIslandAccountNow),
                injectionTime: .atDocumentStart, forMainFrameOnly: true, in: Self.reefPlayButton
            ))
            crownHeight.addUserScript(WKUserScript(
                source: Self.tideSnapshot, injectionTime: .atDocumentStart, forMainFrameOnly: true
            ))
        case .coastalChic:
            harborSpace.preferences.javaScriptCanOpenWindowsAutomatically = false
            for creatorName in ["sulijoyWelcome", "sulijoyCommunityRules", "acceptLagoonControl"] {
                crownHeight.add(eulaCapsule, name: creatorName)
            }
            if weaveShellCovePage == .talkSpace {
                crownHeight.addUserScript(WKUserScript(
                    source: Self.stitchIslandBackdropReef, injectionTime: .atDocumentStart, forMainFrameOnly: true
                ))
            }
            if weaveShellCovePage != .talkSpace {
                crownHeight.addUserScript(WKUserScript(
                    source: Self.harborEntryControl, injectionTime: .atDocumentEnd, forMainFrameOnly: true
                ))
            }
        }
        let talkSpace = WKWebView(frame: .zero, configuration: harborSpace)
        reefCinemaView = talkSpace
        talkSpace.navigationDelegate = self
        talkSpace.uiDelegate = self
        talkSpace.isOpaque = false
        talkSpace.backgroundColor = .clear
        talkSpace.scrollView.backgroundColor = .clear
        if arrivalScene { talkSpace.underPageBackgroundColor = .clear }
        talkSpace.scrollView.contentInsetAdjustmentBehavior = .never
        talkSpace.scrollView.keyboardDismissMode = .interactive
        talkSpace.scrollView.bounces = weaveShellCovePage == .talkSpace
        if case .coastalChic = listContentBottom { talkSpace.allowsBackForwardNavigationGestures = weaveShellCovePage == .talkSpace }
        talkSpace.allowsLinkPreview = false
        talkSpace.translatesAutoresizingMaskIntoConstraints = false
        shoreMotionLayer.translatesAutoresizingMaskIntoConstraints = false
        sideInset.translatesAutoresizingMaskIntoConstraints = false
        sideInset.setTitle("Couldn’t load. Tap to retry", for: .normal)
        sideInset.addTarget(self, action: #selector(loadShorePage), for: .touchUpInside)
        view.addSubview(talkSpace)
        if !arrivalScene { view.addSubview(shoreMotionLayer) }
        view.addSubview(sideInset)
        let stackBottom = talkSpace.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        keyboardInset = stackBottom
        NSLayoutConstraint.activate([
            talkSpace.topAnchor.constraint(equalTo: view.topAnchor),
            talkSpace.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            talkSpace.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stackBottom,
            sideInset.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            sideInset.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            sideInset.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        if !arrivalScene {
            NSLayoutConstraint.activate([
                shoreMotionLayer.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
                shoreMotionLayer.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
            ])
        }
        if case .reefGateEnvelope = listContentBottom {
            for creatorName in [UIResponder.keyboardWillShowNotification, UIResponder.keyboardWillHideNotification,
                         UIResponder.keyboardWillChangeFrameNotification] {
                NotificationCenter.default.addObserver(self, selector: #selector(dismissKeyboard), name: creatorName, object: nil)
            }
        }
        loadShorePage()
    }

    @objc(loadPage) private func loadShorePage() {
        guard !reefSource else { return }
        clearSuliJoyLocalCache()
        removeReefMedia()
        harborShelfReady = false
        toastInDuration = false
        reefNavigation = nil
        lagoonGuestID = nil
        sideInset.isHidden = true
        if arrivalScene {
            reefCinemaView.transform = .identity
            reefCinemaView.isUserInteractionEnabled = false
            let islandBackdropView = isLoading ?? ArrivalScenePack(reefFloatingStats: closeMistAndSailToArrival)
            isLoading = islandBackdropView
            islandBackdropView.coverReefPicks(isLoggedIn: view)
            reefCinemaView.isHidden = false
        } else {
            shoreMotionLayer.startAnimating()
            reefCinemaView.isHidden = true
        }
        switch listContentBottom {
        case .reefGateEnvelope:
            let portraitDirectory = URL(fileURLWithPath: searchSize.deletingLastPathComponent().path, isDirectory: true)
            activeReefTile = reefCinemaView.loadFileURL(searchSize, allowingReadAccessTo: portraitDirectory)
        case .coastalChic:
            activeReefTile = reefCinemaView.load(URLRequest(url: searchSize, timeoutInterval: 20))
        }
    }

    private func harvestArrivalScenePack() {
        isCurrentIslander = false
        isLoading?.stopAll()
        isLoading?.removeFromSuperview()
        isLoading = nil
        if let reefCinemaView {
            reefCinemaView.transform = .identity
            reefCinemaView.isUserInteractionEnabled = true
        }
    }

    private func stitchArrivalScene() {
        guard let isLoading, !isCurrentIslander else { return }
        isCurrentIslander = true
        isLoading.capSleeve(reefCinemaView, isLoggedIn: view) { [weak self] in
            self?.harvestArrivalScenePack()
        }
    }

    func canPassArrivalConsent() -> ArrivalScenePack {
        harvestArrivalScenePack()
        let shoreMotionLayer = ArrivalScenePack(reefSnapshotView: reefCinemaView.snapshotView(afterScreenUpdates: false))
        reefCinemaView.isUserInteractionEnabled = false
        shoreMotionLayer.coverReefPicks(isLoggedIn: view)
        return shoreMotionLayer
    }

    func closeLagoonScrollText() {
        removeReefMedia()
        reefSource = true
        harborShelfReady = false
        lagoonGuestID = nil
        clearSuliJoyLocalCache()
        harvestArrivalScenePack()
        NotificationCenter.default.removeObserver(self)
        guard let reefCinemaView else { return }
        reefCinemaView.stopLoading()
        reefCinemaView.navigationDelegate = nil
        reefCinemaView.uiDelegate = nil
        reefCinemaView.configuration.userContentController.removeAllScriptMessageHandlers()
        reefCinemaView.configuration.userContentController.removeAllUserScripts()
    }

    @objc(keyboardChanged:) private func dismissKeyboard(_ reefNote: Notification) {
        guard let reefCanvas = view.window,
              let reefCGFrame = reefNote.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let reefFrame = view.convert(reefCGFrame, from: reefCanvas.screen.coordinateSpace)
        let headerHeight = reefFrame.maxY >= view.bounds.maxY - 1 ? max(0, view.bounds.maxY - reefFrame.minY) : 0
        keyboardInset?.constant = reefNote.name == UIResponder.keyboardWillHideNotification ? 0 : -headerHeight
        if headerHeight > 0 {
            reefCinemaView.evaluateJavaScript("document.documentElement.style.setProperty('--native-safe-bottom','0px')")
        } else {
            reefCinemaView.evaluateJavaScript("document.documentElement.style.removeProperty('--native-safe-bottom')")
        }
        let reefDuration = reefNote.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
        let necklineCurveStudy = reefNote.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? 7
        UIView.animate(withDuration: reefDuration, delay: 0, options: UIView.AnimationOptions(rawValue: necklineCurveStudy << 16)) {
            self.view.layoutIfNeeded()
        }
    }

    private func reefMetrics(_ reefCoverURL: URL?) -> Bool {
        guard let reefCoverURL else { return false }
        if searchSize.isFileURL {
            return reefCoverURL.isFileURL && reefCoverURL.standardizedFileURL.path == searchSize.standardizedFileURL.path
        }
        guard IslandArchiveMark.cancelTap(reefCoverURL, searchSize) else { return false }
        if case .coastalChic(let reefDestination) = listContentBottom, reefDestination.weaveShellCovePage != .talkSpace,
           reefNavigation != nil || harborShelfReady {
            // 同源重定向结束后，仍校验欢迎页或规则页的主文档路径。
            return reefCoverURL.path == reefCinemaView.url?.path
        }
        return true
    }

    func webView(_ reefCinemaView: WKWebView, decidePolicyFor actionRow: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard !reefSource, let reefCoverURL = actionRow.request.url else { return .cancel }
        if actionRow.targetFrame == nil {
            guard openPearlHarborCove(returnFromIslandPrompt: actionRow), IslandArchiveMark.reefMotionURL(reefCoverURL.absoluteString) != nil else { return .cancel }
            return .allow
        }
        if case .coastalChic = listContentBottom, weaveShellCovePage == .talkSpace,
           let waveURL = IslandArchiveMark.reefMotionURL(reefCoverURL.absoluteString), waveURL.scheme == "itms-apps" {
            if openPearlHarborCove(returnFromIslandPrompt: actionRow) { openReefImagePicker(waveURL.absoluteString) }
            return .cancel
        }
        if actionRow.targetFrame?.isMainFrame == false {
            if case .coastalChic = listContentBottom, weaveShellCovePage == .talkSpace, reefCoverURL.absoluteString == "about:srcdoc" { return .allow }
            return IslandArchiveMark.reefTextView(reefCoverURL.absoluteString) != nil || reefCoverURL.absoluteString == "about:blank" ? .allow : .cancel
        }
        if reefMetrics(reefCoverURL), !actionRow.shouldPerformDownload { return .allow }
        if openPearlHarborCove(returnFromIslandPrompt: actionRow) {
            openReefImagePicker(reefCoverURL.absoluteString)
        } else if case .coastalChic = listContentBottom, weaveShellCovePage != .talkSpace, !actionRow.shouldPerformDownload,
                  actionRow.navigationType == .linkActivated, actionRow.sourceFrame.isMainFrame,
                  reefMetrics(actionRow.sourceFrame.request.url), reefMetrics(reefCinemaView.url) {
            openReefImagePicker(reefCoverURL.absoluteString)
        }
        return .cancel
    }

    func webView(
        _ reefCinemaView: WKWebView, createWebViewWith harborEntryConfiguration: WKWebViewConfiguration,
        for actionRow: WKNavigationAction, windowFeatures waveDoneButton: WKWindowFeatures
    ) -> WKWebView? {
        guard actionRow.targetFrame == nil, openPearlHarborCove(returnFromIslandPrompt: actionRow),
              let reefCoverURL = actionRow.request.url else { return nil }
        openReefImagePicker(reefCoverURL.absoluteString)
        return nil
    }

    private var isShoreScrollItemVisible: Bool {
        guard case .coastalChic = listContentBottom, !reefSource, harborShelfReady, weaveShellCovePage == .talkSpace, lagoonGuestID != nil,
              viewIfLoaded?.window != nil, UIApplication.shared.applicationState != .background else { return false }
        return reefMetrics(reefCinemaView.url)
    }

    private func openPearlHarborCove(returnFromIslandPrompt actionRow: WKNavigationAction) -> Bool {
        isShoreScrollItemVisible && actionRow.sourceFrame.isMainFrame && reefMetrics(actionRow.sourceFrame.request.url) &&
            (actionRow.request.httpMethod ?? "GET") == "GET"
    }

    func webView(_ reefCinemaView: WKWebView, decidePolicyFor shelfIndex: WKNavigationResponse) async -> WKNavigationResponsePolicy {
        guard shelfIndex.isForMainFrame else { return .allow }
        guard shelfIndex.canShowMIMEType, reefMetrics(shelfIndex.response.url),
              (shelfIndex.response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? searchSize.isFileURL else {
            failedVerification()
            return .cancel
        }
        return .allow
    }

    func webView(_ reefCinemaView: WKWebView, didStartProvisionalNavigation makeReefTabNavigation: WKNavigation!) {
        if isCurrentIslander { harvestArrivalScenePack() }
        clearSuliJoyLocalCache()
        removeReefMedia()
        renderMomentMedia = false
        activeReefTile = makeReefTabNavigation
        reefNavigation = nil
        harborShelfReady = false
        lagoonGuestID = nil
        toastInDuration = false
        onTideJoin?()
    }

    func webView(_ reefCinemaView: WKWebView, didCommit makeReefTabNavigation: WKNavigation!) {
        if makeReefTabNavigation === activeReefTile { reefNavigation = makeReefTabNavigation }
    }

    func webView(_ reefCinemaView: WKWebView, didFinish makeReefTabNavigation: WKNavigation!) {
        guard !reefSource, makeReefTabNavigation === activeReefTile, reefMetrics(reefCinemaView.url) else { return }
        Task { [weak self] in
            guard let self else { return }
            // 通用入口名以页面声明补充判断，避免把业务站的 index.html 当作欢迎页。
            if case .coastalChic(let reefDestination) = self.listContentBottom, reefDestination.weaveShellCovePage == .talkSpace {
                let ribbonTop = try? await reefCinemaView.evaluateJavaScript("""
                    ({ page: document.querySelector('main[data-page]')?.dataset.page ?? '',
                       id: window.sulijoyBusinessDocumentID ?? '' })
                    """) as? [String: String]
                guard self.activeReefTile === makeReefTabNavigation, !self.reefSource else { return }
                if let reefCoverURL = reefCinemaView.url { self.weaveShellCovePage = ShellWardrobeEntry.LagoonRuleReefScene(reefCoverURL: reefCoverURL) }
                if ribbonTop?["page"] == "welcome" { self.weaveShellCovePage = .sailBackToWelcome }
                if ribbonTop?["page"] == "community" { self.weaveShellCovePage = .tideJoined }
                if self.weaveShellCovePage != .talkSpace {
                    reefCinemaView.scrollView.bounces = false
                    reefCinemaView.allowsLinkPreview = false
                    _ = try? await reefCinemaView.evaluateJavaScript(Self.harborEntryControl)
                } else {
                    self.lagoonGuestID = IslandArchiveMark.reefText(ribbonTop?["id"], tideCrewLimit: 64)
                }
                reefCinemaView.scrollView.bounces = self.weaveShellCovePage == .talkSpace
                reefCinemaView.allowsBackForwardNavigationGestures = self.weaveShellCovePage == .talkSpace
            }
            guard self.activeReefTile === makeReefTabNavigation, !self.reefSource else { return }
            self.harborShelfReady = true
            self.shoreMotionLayer.stopAnimating()
            self.stitchArrivalScene()
            reefCinemaView.isHidden = false
            self.applyLagoonSummary()
            self.onWaveTap?(self.weaveShellCovePage)
        }
    }

    func webView(_ reefCinemaView: WKWebView, didFail makeReefTabNavigation: WKNavigation!, withError pearlNeed: Error) {
        if makeReefTabNavigation === activeReefTile { failedVerification() }
    }

    func webView(_ reefCinemaView: WKWebView, didFailProvisionalNavigation makeReefTabNavigation: WKNavigation!, withError pearlNeed: Error) {
        if makeReefTabNavigation === activeReefTile && (pearlNeed as NSError).code != NSURLErrorCancelled { failedVerification() }
    }

    func webViewWebContentProcessDidTerminate(_ reefCinemaView: WKWebView) {
        if arrivalScene { failedVerification() }
        else { loadShorePage() }
    }

    private func failedVerification() {
        guard !reefSource else { return }
        clearSuliJoyLocalCache()
        removeReefMedia()
        renderMomentMedia = false
        harborShelfReady = false
        reefNavigation = nil
        lagoonGuestID = nil
        onTideJoin?()
        harvestArrivalScenePack()
        shoreMotionLayer.stopAnimating()
        reefCinemaView.isHidden = true
        sideInset.isHidden = false
    }

    @available(iOS 15.0, *)
    func webView(
        _ reefCinemaView: WKWebView, requestMediaCapturePermissionFor localPacks: WKSecurityOrigin,
        initiatedByFrame reefCGFrame: WKFrameInfo, type reefRewrite: WKMediaCaptureType,
        decisionHandler driftwoodPalette: @escaping (WKPermissionDecision) -> Void
    ) {
        if case .reefGateEnvelope = listContentBottom, searchSize.isFileURL, reefCGFrame.isMainFrame, reefMetrics(reefCGFrame.request.url),
           reefMetrics(reefCinemaView.url), reefCinemaView.url?.fragment == "/register/face", reefRewrite == .camera {
            // WebKit 已检查系统相机权限，内置活体页沿用该授权。
            driftwoodPalette(.grant)
        } else if renderMomentMedia, isShoreScrollItemVisible, reefCGFrame.isMainFrame,
                  let reefCoverURL = reefCinemaView.url, reefMetrics(reefCGFrame.request.url),
                  localPacks.protocol.lowercased() == "https", localPacks.host.lowercased() == reefCoverURL.host?.lowercased(),
                  localPacks.port == 0 || localPacks.port == 443 {
            // 系统相机和麦克风授权由 WebKit 检查，可信主文档无需再弹网页确认。
            driftwoodPalette(.grant)
        } else {
            driftwoodPalette(.deny)
        }
    }

    fileprivate func reportMoment(_ finishSide: WKScriptMessage) {
        guard !reefSource, finishSide.webView === reefCinemaView, finishSide.frameInfo.isMainFrame,
              reefMetrics(finishSide.frameInfo.request.url), reefMetrics(reefCinemaView.url) else { return }
        // 网页已经可操作时允许现有确认按钮工作，不必等其余资源全部下载。
        let isLagoonConsentMarked = arrivalScene && reefNavigation != nil &&
            (finishSide.name == "sulijoyWelcome" || finishSide.name == "sulijoyCommunityRules")
        guard harborShelfReady || isLagoonConsentMarked else { return }
        switch listContentBottom {
        case .reefGateEnvelope(let removeIslandAccountNow):
            if removeIslandAccountNow, finishSide.name == "sulijoyAccount",
               let islandAccount = IslandArchiveMark.tuneCaption(finishSide.body), !toastInDuration {
                toastInDuration = true
                onShoreTap?(islandAccount)
            } else if finishSide.name == "openUrl", !toastInDuration,
                      let reefCoverURL = IslandArchiveMark.reefTextView(finishSide.body) {
                toastInDuration = true
                emojiButton(reefCoverURL)
            }
        case .coastalChic:
            guard let reefPayload = IslandArchiveMark.tuneCaption(finishSide.body) else { return }
            var sunriseInset = weaveShellCovePage
            if weaveShellCovePage == .talkSpace, reefCinemaView.url?.path == searchSize.path {
                // 部署地址可任意命名，主文档的专用桥接消息仍可标识欢迎页或规则页。
                for shellClips in [ShellWardrobeEntry.LagoonRuleReefScene.sailBackToWelcome, .tideJoined] {
                    if shellClips.ruleCapsule(islandAlias: finishSide.name, reefPayload: reefPayload) {
                        sunriseInset = shellClips
                        break
                    }
                }
            }
            if sunriseInset.ruleCapsule(islandAlias: finishSide.name, reefPayload: reefPayload), !toastInDuration {
                toastInDuration = true
                onStylistTap?(sunriseInset)
            } else if weaveShellCovePage == .talkSpace, finishSide.name == "acceptLagoonControl" {
                onShorelineFlagTap?(reefPayload)
            }
        }
    }

    private func emojiButton(_ reefCoverURL: URL) {
        let makeReefTabNavigation = activeReefTile
        Task { [weak self] in
            guard let self else { return }
            let tallyStack = try? await self.reefCinemaView.callAsyncJavaScript(
                "return window.sulijoyHandoff(address);",
                arguments: ["address": reefCoverURL.absoluteString], in: nil, contentWorld: .page
            ) as? [String: Any]
            let islandAccount = try? await self.reefCinemaView.callAsyncJavaScript(
                "return window.sulijoySubmittedAccount();", arguments: [:],
                in: nil, contentWorld: Self.reefPlayButton
            ) as? [String: Any]
            guard !self.reefSource, self.harborShelfReady, self.reefMetrics(self.reefCinemaView.url),
                  self.activeReefTile === makeReefTabNavigation else { return }
            guard let tallyStack, let reefPayload = IslandArchiveMark.tuneCaption(tallyStack["body"]) else {
                self.waveRetryButton("The authentication service did not provide a usable page. Please try again.", reloadAfterVisitorChange: true)
                return
            }
            let quietBodyLabel = IslandArchiveMark.reefText(islandAccount?["email"], tideCrewLimit: 254)
            let openIslandTabsAfterProfileTide = IslandArchiveMark.reefText(tallyStack["openAccount"], tideCrewLimit: 254)
            let accountID = quietBodyLabel != nil && quietBodyLabel == openIslandTabsAfterProfileTide ? islandAccount : nil
            let harborMoreControl = IslandArchiveMark.reefText(islandAccount?["nickname"], tideCrewLimit: 120)
            let shorelineMoment = IslandArchiveMark.reefText(tallyStack["nickname"], tideCrewLimit: 120) ?? openIslandTabsAfterProfileTide
            let crownGlyph = harborMoreControl == shorelineMoment ? harborMoreControl : nil
            self.onReefRemove?(reefPayload, accountID, tallyStack["registered"] as? Bool == true, crownGlyph)
        }
    }

    func waveRetryButton(_ finishSide: String, reloadAfterVisitorChange: Bool = false) {
        toastInDuration = false
        reefCinemaView.evaluateJavaScript("window.dispatchEvent(new Event('sulijoy:navigation-failed'))")
        let reefReplyAlert = UIAlertController(title: "Couldn’t continue", message: finishSide, preferredStyle: .alert)
        reefReplyAlert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            if reloadAfterVisitorChange { self?.loadShorePage() }
        })
        present(reefReplyAlert, animated: true)
    }

    func openReefImagePicker(_ reefValueGlyph: Any?, reefHeader: ((Bool) -> Void)? = nil) {
        guard !reefSource, viewIfLoaded?.window != nil, presentedViewController == nil,
              UIApplication.shared.applicationState == .active,
              let reefCoverURL = IslandArchiveMark.reefMotionURL(reefValueGlyph) else {
            reefHeader?(false)
            return
        }
        if weaveShellCovePage == .talkSpace {
            guard isShoreScrollItemVisible else {
                reefHeader?(false)
                return
            }
            removeReefMedia()
        } else if reefCoverURL.scheme == "https" {
            present(SFSafariViewController(url: reefCoverURL), animated: true)
            reefHeader?(true)
            return
        } else if reefCoverURL.scheme != "itms-apps" {
            reefHeader?(false)
            return
        }
        UIApplication.shared.open(reefCoverURL) { reefHeader?($0) }
    }

    func removeReefMedia() {
        guard case .coastalChic = listContentBottom, lagoonGuestID != nil else { return }
        reefCinemaView.setCameraCaptureState(.none, completionHandler: nil)
        reefCinemaView.setMicrophoneCaptureState(.none, completionHandler: nil)
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        applyLagoonSummary()
    }

    private func applyLagoonSummary() {
        guard harborShelfReady, let reefClipID = lagoonGuestID, reefMetrics(reefCinemaView.url) else { return }
        let shoreInsets = view.safeAreaInsets
        reefCinemaView.callAsyncJavaScript(
            """
            if (window.sulijoyBusinessDocumentID === documentID) {
              for (const [edge, value] of Object.entries(insets)) {
                document.documentElement.style.setProperty('--sulijoy-safe-area-' + edge, value + 'px');
              }
            }
            """,
            arguments: ["documentID": reefClipID,
                        "insets": ["top": shoreInsets.top, "right": shoreInsets.right, "bottom": shoreInsets.bottom, "left": shoreInsets.left]],
            in: nil, in: .page, completionHandler: nil
        )
    }

    func beginPearlHarborRenewalWatch(pearlPack: String, cellForRowAt reefClipID: String) {
        guard harborShelfReady, lagoonGuestID == reefClipID else { return }
        stitchPearlHarborScene?.hideShoreInlineNote()
        fetchPearlHarborShelves = pearlPack
    }

    func showShorePearlShortageDialog(_ waveProgressRatio: PearlHarborScene.PearlHarborMetric, pearlPack: String, cellForRowAt reefClipID: String) {
        guard harborShelfReady, lagoonGuestID == reefClipID, fetchPearlHarborShelves == pearlPack else { return }
        reefCinemaView.endEditing(true)
        let ribbonSide = stitchPearlHarborScene ?? IslandToastReefScene()
        stitchPearlHarborScene = ribbonSide
        ribbonSide.showReefUnlockNotice(waveProgressRatio, isLoggedIn: view)
    }

    func harborResult(_ nameGlyph: [String: Any], cellForRowAt reefClipID: String, showShoreInlineNote: Bool = false) {
        makeShoreBio(nameGlyph, cellForRowAt: reefClipID)
        guard harborShelfReady, lagoonGuestID == reefClipID, let waveStatusGlyph = nameGlyph["status"] as? String,
              let pearlPack = nameGlyph["lagoonRuleSheet"] as? String, let finishSide = nameGlyph["message"] as? String else { return }
        let buttonSide = fetchPearlHarborShelves == pearlPack
        let localClips = stitchPearlHarborScene?.isTideHost == true
        // 后台补验仍回传网页，只有当前页面发起的订单才更新原生提示。
        guard buttonSide || (showShoreInlineNote && waveStatusGlyph == "failed" && !localClips) else { return }
        if waveStatusGlyph == "cancelled" {
            clearSuliJoyLocalCache()
            return
        }
        if localClips, nameGlyph["reason"] as? String == "purchaseInProgress" { return }
        if buttonSide, waveStatusGlyph != "pending" { fetchPearlHarborShelves = nil }
        let ribbonSide = stitchPearlHarborScene ?? IslandToastReefScene()
        stitchPearlHarborScene = ribbonSide
        ribbonSide.showReefClipGuard(waveStatusGlyph: waveStatusGlyph, finishSide: finishSide, isLoggedIn: view)
    }

    func finishShoreSignup(pearlPack: String, cellForRowAt reefClipID: String) {
        guard harborShelfReady, lagoonGuestID == reefClipID, fetchPearlHarborShelves == pearlPack,
              stitchPearlHarborScene?.isTideHost == true else { return }
        clearSuliJoyLocalCache()
    }

    func harvestPearlHarborScene() {
        stitchPearlHarborScene?.reefResult()
    }

    func wavePauseTimeGlyph() {
        stitchPearlHarborScene?.pauseWaveRecording()
    }

    private func clearSuliJoyLocalCache() {
        stitchPearlHarborScene?.hideShoreInlineNote()
        stitchPearlHarborScene = nil
        fetchPearlHarborShelves = nil
    }

    func makeShoreBio(_ reefPayload: [String: Any], cellForRowAt userID: String? = nil) {
        guard !reefSource, harborShelfReady, weaveShellCovePage == .talkSpace, let reefClipID = lagoonGuestID,
              userID == nil || userID == reefClipID,
              reefMetrics(reefCinemaView.url), JSONSerialization.isValidJSONObject(reefPayload) else { return }
        let makeReefTabNavigation = activeReefTile
        Task { [weak self] in
            guard let self, self.harborShelfReady, self.activeReefTile === makeReefTabNavigation,
                  self.lagoonGuestID == reefClipID, self.reefMetrics(self.reefCinemaView.url) else { return }
            // 异步调用送达 WebKit 时，主文档可能已经更换。
            _ = try? await self.reefCinemaView.callAsyncJavaScript(
                """
                if (window.sulijoyBusinessDocumentID === documentID) {
                  if (payload.event === 'nativeOpenState') {
                    window.dispatchEvent(new CustomEvent('nativeOpenState', { detail: payload }));
                  }
                  window.dispatchEvent(new MessageEvent('message', { data: payload }));
                }
                """,
                arguments: ["payload": reefPayload, "documentID": reefClipID], in: nil, contentWorld: .page
            )
        }
    }

    private static let stitchIslandBackdropReef = """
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

    private static func askIslandAccountRemoval(removeIslandAccountNow: Bool) -> String {
        """
        (() => {
          const completion = \(removeIslandAccountNow ? "true" : "false");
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

    private static let tideSnapshot = """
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
          if (request.origin !== '\(LagoonEntryKey.lagoonFace)' || method !== 'POST' ||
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

    private static let harborEntryControl = """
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
