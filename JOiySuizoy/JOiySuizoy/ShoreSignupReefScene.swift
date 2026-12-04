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
        case coastalChic(ShellWardrobeEntry, isBusiness: Bool)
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
    private var toastInDuration = false
    private var keyboardInset: NSLayoutConstraint?
    private let eulaCapsule = ReefTabTideSlot()
    private let shoreMotionLayer = UIActivityIndicatorView(style: .large)
    private let sideInset = UIButton(type: .system)
    private static let reefPlayButton = WKContentWorld.world(name: "SxuxlxixJxoxyxSxuxbxmxixtxtxexdxAxcxcxoxuxnxtx".suliJoyPalmUnfurled)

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
        if case .coastalChic(let reefDestination, _) = listContentBottom {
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
            crownHeight.add(eulaCapsule, name: "oxpxexnxUxrxlx".suliJoyPalmUnfurled)
            crownHeight.add(eulaCapsule, contentWorld: Self.reefPlayButton, name: "sxuxlxixjxoxyxAxcxcxoxuxnxtx".suliJoyPalmUnfurled)
            crownHeight.addUserScript(WKUserScript(
                source: Self.askIslandAccountRemoval(removeIslandAccountNow: removeIslandAccountNow),
                injectionTime: .atDocumentStart, forMainFrameOnly: true, in: Self.reefPlayButton
            ))
            crownHeight.addUserScript(WKUserScript(
                source: Self.tideSnapshot, injectionTime: .atDocumentStart, forMainFrameOnly: true
            ))
        case .coastalChic:
            harborSpace.preferences.javaScriptCanOpenWindowsAutomatically = false
            for creatorName in ["sxuxlxixjxoxyxWxexlxcxoxmxex".suliJoyPalmUnfurled, "sxuxlxixjxoxyxCxoxmxmxuxnxixtxyxRxuxlxexsx".suliJoyPalmUnfurled, "axcxcxexpxtxLxaxgxoxoxnxCxoxnxtxrxoxlx".suliJoyPalmUnfurled] {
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
        sideInset.setTitle("Cxoxuxlxdxnx’xtx xlxoxaxdx.x xTxaxpx xtxox xrxextxrxyx".suliJoyPalmUnfurled, for: .normal)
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
            reefCinemaView.evaluateJavaScript("dxoxcxuxmxexnxtx.xdxoxcxuxmxexnxtxExlxexmxexnxtx.xsxtxyxlxex.xsxextxPxrxoxpxexrxtxyx(x'x-x-xnxaxtxixvxex-xsxaxfxex-xbxoxtxtxoxmx'x,x'x0xpxxx'x)x".suliJoyPalmUnfurled)
        } else {
            reefCinemaView.evaluateJavaScript("dxoxcxuxmxexnxtx.xdxoxcxuxmxexnxtxExlxexmxexnxtx.xsxtxyxlxex.xrxexmxoxvxexPxrxoxpxexrxtxyx(x'x-x-xnxaxtxixvxex-xsxaxfxex-xbxoxtxtxoxmx'x)x".suliJoyPalmUnfurled)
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
        if case .coastalChic(let reefDestination, _) = listContentBottom, reefDestination.weaveShellCovePage != .talkSpace,
           reefNavigation != nil || harborShelfReady {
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
            if case .coastalChic = listContentBottom, weaveShellCovePage == .talkSpace, reefCoverURL.absoluteString == "axbxoxuxtx:xsxrxcxdxoxcx".suliJoyPalmUnfurled { return .allow }
            return IslandArchiveMark.reefTextView(reefCoverURL.absoluteString) != nil || reefCoverURL.absoluteString == "axbxoxuxtx:xbxlxaxnxkx".suliJoyPalmUnfurled ? .allow : .cancel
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
            if case .coastalChic(let reefDestination, _) = self.listContentBottom, reefDestination.weaveShellCovePage == .talkSpace {
                let ribbonTop = try? await reefCinemaView.evaluateJavaScript(#"""
                    (x{x xpxaxgxex:x xdxoxcxuxmxexnxtx.xqxuxexrxyxSxexlxexcxtxoxrx(x'xmxaxixnx[xdxaxtxax-xpxaxgxex]x'x)x?x.xdxaxtxaxsxextx.xpxaxgxex x?x?x x'x'x,x
                    x x x xixdx:x xwxixnxdxoxwx.xsxuxlxixjxoxyxBxuxsxixnxexsxsxDxoxcxuxmxexnxtxIxDx x?x?x x'x'x x}x)x
                    """#.suliJoyPalmUnfurled) as? [String: String]
                guard self.activeReefTile === makeReefTabNavigation, !self.reefSource else { return }
                if let reefCoverURL = reefCinemaView.url { self.weaveShellCovePage = ShellWardrobeEntry.LagoonRuleReefScene(reefCoverURL: reefCoverURL) }
                if ribbonTop?["pxaxgxex".suliJoyPalmUnfurled] == "wxexlxcxoxmxex".suliJoyPalmUnfurled { self.weaveShellCovePage = .sailBackToWelcome }
                if ribbonTop?["pxaxgxex".suliJoyPalmUnfurled] == "cxoxmxmxuxnxixtxyx".suliJoyPalmUnfurled { self.weaveShellCovePage = .tideJoined }
                if self.weaveShellCovePage != .talkSpace {
                    reefCinemaView.scrollView.bounces = false
                    reefCinemaView.allowsLinkPreview = false
                    _ = try? await reefCinemaView.evaluateJavaScript(Self.harborEntryControl)
                } else {
                    self.lagoonGuestID = IslandArchiveMark.reefText(ribbonTop?["ixdx".suliJoyPalmUnfurled], tideCrewLimit: 64)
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
           reefMetrics(reefCinemaView.url), reefCinemaView.url?.fragment == "/xrxexgxixsxtxexrx/xfxaxcxex".suliJoyPalmUnfurled, reefRewrite == .camera {
            driftwoodPalette(.grant)
        } else if case .coastalChic(_, true) = listContentBottom, weaveShellCovePage == .talkSpace {
            driftwoodPalette(.grant)
        } else {
            driftwoodPalette(.deny)
        }
    }

    fileprivate func reportMoment(_ finishSide: WKScriptMessage) {
        guard !reefSource, finishSide.webView === reefCinemaView, finishSide.frameInfo.isMainFrame,
              reefMetrics(finishSide.frameInfo.request.url), reefMetrics(reefCinemaView.url) else { return }
        let isLagoonConsentMarked = arrivalScene && reefNavigation != nil &&
            (finishSide.name == "sxuxlxixjxoxyxWxexlxcxoxmxex".suliJoyPalmUnfurled || finishSide.name == "sxuxlxixjxoxyxCxoxmxmxuxnxixtxyxRxuxlxexsx".suliJoyPalmUnfurled)
        guard harborShelfReady || isLagoonConsentMarked else { return }
        switch listContentBottom {
        case .reefGateEnvelope(let removeIslandAccountNow):
            if removeIslandAccountNow, finishSide.name == "sxuxlxixjxoxyxAxcxcxoxuxnxtx".suliJoyPalmUnfurled,
               let islandAccount = IslandArchiveMark.tuneCaption(finishSide.body), !toastInDuration {
                toastInDuration = true
                onShoreTap?(islandAccount)
            } else if finishSide.name == "oxpxexnxUxrxlx".suliJoyPalmUnfurled, !toastInDuration,
                      let reefCoverURL = IslandArchiveMark.reefTextView(finishSide.body) {
                toastInDuration = true
                emojiButton(reefCoverURL)
            }
        case .coastalChic:
            guard let reefPayload = IslandArchiveMark.tuneCaption(finishSide.body) else { return }
            var sunriseInset = weaveShellCovePage
            if weaveShellCovePage == .talkSpace, reefCinemaView.url?.path == searchSize.path {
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
            } else if weaveShellCovePage == .talkSpace, finishSide.name == "axcxcxexpxtxLxaxgxoxoxnxCxoxnxtxrxoxlx".suliJoyPalmUnfurled {
                onShorelineFlagTap?(reefPayload)
            }
        }
    }

    private func emojiButton(_ reefCoverURL: URL) {
        let makeReefTabNavigation = activeReefTile
        Task { [weak self] in
            guard let self else { return }
            let tallyStack = try? await self.reefCinemaView.callAsyncJavaScript(
                "rxextxuxrxnx xwxixnxdxoxwx.xsxuxlxixjxoxyxHxaxnxdxoxfxfx(xaxdxdxrxexsxsx)x;x".suliJoyPalmUnfurled,
                arguments: ["axdxdxrxexsxsx".suliJoyPalmUnfurled: reefCoverURL.absoluteString], in: nil, contentWorld: .page
            ) as? [String: Any]
            let islandAccount = try? await self.reefCinemaView.callAsyncJavaScript(
                "rxextxuxrxnx xwxixnxdxoxwx.xsxuxlxixjxoxyxSxuxbxmxixtxtxexdxAxcxcxoxuxnxtx(x)x;x".suliJoyPalmUnfurled, arguments: [:],
                in: nil, contentWorld: Self.reefPlayButton
            ) as? [String: Any]
            guard !self.reefSource, self.harborShelfReady, self.reefMetrics(self.reefCinemaView.url),
                  self.activeReefTile === makeReefTabNavigation else { return }
            guard let tallyStack, let reefPayload = IslandArchiveMark.tuneCaption(tallyStack["bxoxdxyx".suliJoyPalmUnfurled]) else {
                self.waveRetryButton("Txhxex xaxuxtxhxexnxtxixcxaxtxixoxnx xsxexrxvxixcxex xdxixdx xnxoxtx xpxrxoxvxixdxex xax xuxsxaxbxlxex xpxaxgxex.x xPxlxexaxsxex xtxrxyx xaxgxaxixnx.x".suliJoyPalmUnfurled, reloadAfterVisitorChange: true)
                return
            }
            let quietBodyLabel = IslandArchiveMark.reefText(islandAccount?["exmxaxixlx".suliJoyPalmUnfurled], tideCrewLimit: 254)
            let openIslandTabsAfterProfileTide = IslandArchiveMark.reefText(tallyStack["oxpxexnxAxcxcxoxuxnxtx".suliJoyPalmUnfurled], tideCrewLimit: 254)
            let accountID = quietBodyLabel != nil && quietBodyLabel == openIslandTabsAfterProfileTide ? islandAccount : nil
            let harborMoreControl = IslandArchiveMark.reefText(islandAccount?["nxixcxkxnxaxmxex".suliJoyPalmUnfurled], tideCrewLimit: 120)
            let shorelineMoment = IslandArchiveMark.reefText(tallyStack["nxixcxkxnxaxmxex".suliJoyPalmUnfurled], tideCrewLimit: 120) ?? openIslandTabsAfterProfileTide
            let crownGlyph = harborMoreControl == shorelineMoment ? harborMoreControl : nil
            self.onReefRemove?(reefPayload, accountID, tallyStack["rxexgxixsxtxexrxexdx".suliJoyPalmUnfurled] as? Bool == true, crownGlyph)
        }
    }

    func waveRetryButton(_ finishSide: String, reloadAfterVisitorChange: Bool = false) {
        toastInDuration = false
        reefCinemaView.evaluateJavaScript("wxixnxdxoxwx.xdxixsxpxaxtxcxhxExvxexnxtx(xnxexwx xExvxexnxtx(x'xsxuxlxixjxoxyx:xnxaxvxixgxaxtxixoxnx-xfxaxixlxexdx'x)x)x".suliJoyPalmUnfurled)
        let reefReplyAlert = UIAlertController(title: "Cxoxuxlxdxnx’xtx xcxoxnxtxixnxuxex".suliJoyPalmUnfurled, message: finishSide, preferredStyle: .alert)
        reefReplyAlert.addAction(UIAlertAction(title: "OxKx".suliJoyPalmUnfurled, style: .default) { [weak self] _ in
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
        guard case .coastalChic = listContentBottom, let reefCinemaView else { return }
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
            #"""
            ixfx x(xwxixnxdxoxwx.xsxuxlxixjxoxyxBxuxsxixnxexsxsxDxoxcxuxmxexnxtxIxDx x=x=x=x xdxoxcxuxmxexnxtxIxDx)x x{x
            x x xfxoxrx x(xcxoxnxsxtx x[xexdxgxex,x xvxaxlxuxex]x xoxfx xOxbxjxexcxtx.xexnxtxrxixexsx(xixnxsxextxsx)x)x x{x
            x x x x xdxoxcxuxmxexnxtx.xdxoxcxuxmxexnxtxExlxexmxexnxtx.xsxtxyxlxex.xsxextxPxrxoxpxexrxtxyx(x'x-x-xsxuxlxixjxoxyx-xsxaxfxex-xaxrxexax-x'x x+x xexdxgxex,x xvxaxlxuxex x+x x'xpxxx'x)x;x
            x x x}x
            x}x
            """#.suliJoyPalmUnfurled,
            arguments: ["dxoxcxuxmxexnxtxIxDx".suliJoyPalmUnfurled: reefClipID,
                        "ixnxsxextxsx".suliJoyPalmUnfurled: ["txoxpx".suliJoyPalmUnfurled: shoreInsets.top, "rxixgxhxtx".suliJoyPalmUnfurled: shoreInsets.right, "bxoxtxtxoxmx".suliJoyPalmUnfurled: shoreInsets.bottom, "lxexfxtx".suliJoyPalmUnfurled: shoreInsets.left]],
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
        guard harborShelfReady, lagoonGuestID == reefClipID, let waveStatusGlyph = nameGlyph["sxtxaxtxuxsx".suliJoyPalmUnfurled] as? String,
              let pearlPack = nameGlyph["lxaxgxoxoxnxRxuxlxexSxhxexextx".suliJoyPalmUnfurled] as? String, let finishSide = nameGlyph["mxexsxsxaxgxex".suliJoyPalmUnfurled] as? String else { return }
        let buttonSide = fetchPearlHarborShelves == pearlPack
        let localClips = stitchPearlHarborScene?.isTideHost == true
        guard buttonSide || (showShoreInlineNote && waveStatusGlyph == "fxaxixlxexdx".suliJoyPalmUnfurled && !localClips) else { return }
        if waveStatusGlyph == "cxaxnxcxexlxlxexdx".suliJoyPalmUnfurled {
            clearSuliJoyLocalCache()
            return
        }
        if localClips, nameGlyph["rxexaxsxoxnx".suliJoyPalmUnfurled] as? String == "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled { return }
        if buttonSide, waveStatusGlyph != "pxexnxdxixnxgx".suliJoyPalmUnfurled { fetchPearlHarborShelves = nil }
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
            _ = try? await self.reefCinemaView.callAsyncJavaScript(
                #"""
                ixfx x(xwxixnxdxoxwx.xsxuxlxixjxoxyxBxuxsxixnxexsxsxDxoxcxuxmxexnxtxIxDx x=x=x=x xdxoxcxuxmxexnxtxIxDx)x x{x
                x x xixfx x(xpxaxyxlxoxaxdx.xexvxexnxtx x=x=x=x x'xnxaxtxixvxexOxpxexnxSxtxaxtxex'x)x x{x
                x x x x xwxixnxdxoxwx.xdxixsxpxaxtxcxhxExvxexnxtx(xnxexwx xCxuxsxtxoxmxExvxexnxtx(x'xnxaxtxixvxexOxpxexnxSxtxaxtxex'x,x x{x xdxextxaxixlx:x xpxaxyxlxoxaxdx x}x)x)x;x
                x x x}x
                x x xwxixnxdxoxwx.xdxixsxpxaxtxcxhxExvxexnxtx(xnxexwx xMxexsxsxaxgxexExvxexnxtx(x'xmxexsxsxaxgxex'x,x x{x xdxaxtxax:x xpxaxyxlxoxaxdx x}x)x)x;x
                x}x
                """#.suliJoyPalmUnfurled,
                arguments: ["pxaxyxlxoxaxdx".suliJoyPalmUnfurled: reefPayload, "dxoxcxuxmxexnxtxIxDx".suliJoyPalmUnfurled: reefClipID], in: nil, contentWorld: .page
            )
        }
    }

    private static let stitchIslandBackdropReef = #"""
    (x(x)x x=x>x x{x
    x x xcxoxnxsxtx xixdx x=x xcxrxyxpxtxox.xgxextxRxaxnxdxoxmxVxaxlxuxexsx(xnxexwx xUxixnxtx3x2xAxrxrxaxyx(x4x)x)x.xjxoxixnx(x'x-x'x)x;x
    x x xlxextx xsxtxaxtxex x=x xOxbxjxexcxtx.xfxrxexexzxex(x{xexvxexnxtx:x x'xsxuxlxixjxoxyxBxuxsxixnxexsxsxSxtxaxtxex'x,x xvxexrxsxixoxnx:x x1x,x xbxuxsxixnxexsxsx:x xfxaxlxsxex,x
    x x x x xsxuxbxsxcxrxixbxexdx:x xfxaxlxsxex,x xpxuxrxcxhxaxsxexExnxaxbxlxexdx:x xfxaxlxsxex,x xrxexaxsxoxnx:x x'xpxaxgxexLxoxaxdxixnxgx'x}x)x;x
    x x xOxbxjxexcxtx.xdxexfxixnxexPxrxoxpxexrxtxyx(xwxixnxdxoxwx,x x'xsxuxlxixjxoxyxBxuxsxixnxexsxsxDxoxcxuxmxexnxtxIxDx'x,x x{x xvxaxlxuxex:x xixdx x}x)x;x
    x x xOxbxjxexcxtx.xdxexfxixnxexPxrxoxpxexrxtxyx(xwxixnxdxoxwx,x x'xsxuxlxixjxoxyxBxuxsxixnxexsxsxSxtxaxtxex'x,x x{x xgxextx:x x(x)x x=x>x xsxtxaxtxex x}x)x;x
    x x xwxixnxdxoxwx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(x'xmxexsxsxaxgxex'x,x x(x{xsxoxuxrxcxex,x xdxaxtxax}x)x x=x>x x{x
    x x x x xixfx x(xsxoxuxrxcxex x=x=x=x xnxuxlxlx x&x&x xdxaxtxax?x.xexvxexnxtx x=x=x=x x'xsxuxlxixjxoxyxBxuxsxixnxexsxsxSxtxaxtxex'x x&x&x xdxaxtxax.xvxexrxsxixoxnx x=x=x=x x1x)x x{x
    x x x x x x xsxtxaxtxex x=x xOxbxjxexcxtx.xfxrxexexzxex(x{x.x.x.xdxaxtxax}x)x;x
    x x x x x}x
    x x x}x)x;x
    x}x)x(x)x;x
    """#.suliJoyPalmUnfurled

    private static func askIslandAccountRemoval(removeIslandAccountNow: Bool) -> String {
        "\("(x(x)x x=x>x x{x\nx x xcxoxnxsxtx xcxoxmxpxlxextxixoxnx x=x x".suliJoyPalmUnfurled)\(removeIslandAccountNow ? "txrxuxex".suliJoyPalmUnfurled : "fxaxlxsxex".suliJoyPalmUnfurled)\(";x\nx x xlxextx xaxcxcxoxuxnxtx x=x xnxuxlxlx;x\nx x xfxuxnxcxtxixoxnx xrxexmxexmxbxexrx(xexvxexnxtx)x x{x\nx x x x xcxoxnxsxtx xfxoxrxmx x=x xexvxexnxtx.xtxyxpxex x=x=x=x x'xsxuxbxmxixtx'x x?x xexvxexnxtx.xtxaxrxgxextx x:x xexvxexnxtx.xtxaxrxgxextx.xfxoxrxmx;x\nx x x x xixfx x(x!x(xfxoxrxmx xixnxsxtxaxnxcxexoxfx xHxTxMxLxFxoxrxmxExlxexmxexnxtx)x)x xrxextxuxrxnx;x\nx x x x xcxoxnxsxtx xrxoxuxtxex x=x xlxoxcxaxtxixoxnx.xhxaxsxhx.xsxpxlxixtx(x'x?x'x)x[x0x]x;x\nx x x x xixfx x(xrxoxuxtxex x=x=x=x x'x#x/xrxexgxixsxtxexrx/xnxixcxkxnxaxmxex'x x&x&x xfxoxrxmx.xixdx x=x=x=x x'xrxexgxixsxtxexrx-xfxoxrxmx'x x&x&x xexvxexnxtx.xtxyxpxex x=x=x=x x'xsxuxbxmxixtx'x)x x{x\nx x x x x x xcxoxnxsxtx xnxixcxkxnxaxmxex x=x xfxoxrxmx.xqxuxexrxyxSxexlxexcxtxoxrx(x'xixnxpxuxtx[xaxuxtxoxcxoxmxpxlxextxex=xnxixcxkxnxaxmxex]x'x)x?x.xvxaxlxuxex.xtxrxixmx(x)x;x\nx x x x x x xaxcxcxoxuxnxtx x=x xnxixcxkxnxaxmxex x?x x{x xnxixcxkxnxaxmxex x}x x:x xnxuxlxlx;x\nx x x x x x xrxextxuxrxnx;x\nx x x x x}x\nx x x x xixfx x(xrxoxuxtxex x!x=x=x x'x#x/xlxoxgxixnx'x x|x|x xfxoxrxmx.xixdx x!x=x=x x'xlxoxgxixnx-xfxoxrxmx'x)x xrxextxuxrxnx;x\nx x x x xixfx x(xexvxexnxtx.xtxyxpxex x=x=x=x x'xkxexyxdxoxwxnx'x x&x&x x(xexvxexnxtx.xkxexyx x!x=x=x x'xExnxtxexrx'x x|x|x xexvxexnxtx.xrxexpxexaxtx x|x|x xexvxexnxtx.xixsxCxoxmxpxoxsxixnxgx x|x|x\nx x x x x x x x xexvxexnxtx.xtxaxrxgxextx.xnxaxmxex x!x=x=x x'xPxaxsxsxwxoxrxdx'x)x)x xrxextxuxrxnx;x\nx x x x xcxoxnxsxtx xsxuxbxmxixtx x=x xdxoxcxuxmxexnxtx.xqxuxexrxyxSxexlxexcxtxoxrx(x'xbxuxtxtxoxnx[xfxoxrxmx=xlxoxgxixnx-xfxoxrxmx]x[xtxyxpxex=xsxuxbxmxixtx]x'x)x;x\nx x x x xixfx x(xsxuxbxmxixtx?x.xdxixsxaxbxlxexdx)x xrxextxuxrxnx;x\nx x x x xcxoxnxsxtx xexmxaxixlx x=x xfxoxrxmx.xqxuxexrxyxSxexlxexcxtxoxrx(x'xixnxpxuxtx[xaxuxtxoxcxoxmxpxlxextxex=xuxsxexrxnxaxmxex]x'x)x?x.xvxaxlxuxex.xtxrxixmx(x)x;x\nx x x x xcxoxnxsxtx xpxaxsxsxwxoxrxdx x=x xfxoxrxmx.xqxuxexrxyxSxexlxexcxtxoxrx(x'xixnxpxuxtx[xaxuxtxoxcxoxmxpxlxextxex=xcxuxrxrxexnxtx-xpxaxsxsxwxoxrxdx]x'x)x?x.xvxaxlxuxex;x\nx x x x xixfx x(x!xexmxaxixlx x|x|x x!xpxaxsxsxwxoxrxdx)x xrxextxuxrxnx;x\nx x x x xaxcxcxoxuxnxtx x=x x{x xexmxaxixlx,x xpxaxsxsxwxoxrxdx x}x;x\nx x x x xixfx x(xcxoxmxpxlxextxixoxnx)x x{x\nx x x x x x xexvxexnxtx.xpxrxexvxexnxtxDxexfxaxuxlxtx(x)x;x\nx x x x x x xexvxexnxtx.xsxtxoxpxIxmxmxexdxixaxtxexPxrxoxpxaxgxaxtxixoxnx(x)x;x\nx x x x x x xwxixnxdxoxwx.xwxexbxkxixtx.xmxexsxsxaxgxexHxaxnxdxlxexrxsx.xsxuxlxixjxoxyxAxcxcxoxuxnxtx.xpxoxsxtxMxexsxsxaxgxex(xaxcxcxoxuxnxtx)x;x\nx x x x x x xaxcxcxoxuxnxtx x=x xnxuxlxlx;x\nx x x x x}x\nx x x}x\nx x xdxoxcxuxmxexnxtx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(x'xsxuxbxmxixtx'x,x xrxexmxexmxbxexrx,x xtxrxuxex)x;x\nx x xdxoxcxuxmxexnxtx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(x'xkxexyxdxoxwxnx'x,x xrxexmxexmxbxexrx,x xtxrxuxex)x;x\nx x xwxixnxdxoxwx.xsxuxlxixjxoxyxSxuxbxmxixtxtxexdxAxcxcxoxuxnxtx x=x x(x)x x=x>x x{x\nx x x x xcxoxnxsxtx xrxoxuxtxex x=x xlxoxcxaxtxixoxnx.xhxaxsxhx.xsxpxlxixtx(x'x?x'x)x[x0x]x;x\nx x x x xlxextx xsxuxbxmxixtxtxexdx x=x xnxuxlxlx;x\nx x x x xixfx x(xrxoxuxtxex x=x=x=x x'x#x/xlxoxgxixnx'x x&x&x xaxcxcxoxuxnxtx?x.xexmxaxixlx)x xsxuxbxmxixtxtxexdx x=x xaxcxcxoxuxnxtx;x\nx x x x xixfx x(x(xrxoxuxtxex x=x=x=x x'x#x/xrxexgxixsxtxexrx/xnxixcxkxnxaxmxex'x x|x|x xrxoxuxtxex x=x=x=x x'x#x/xrxexgxixsxtxexrx/xfxaxcxex'x)x x&x&x xaxcxcxoxuxnxtx?x.xnxixcxkxnxaxmxex)x x{x\nx x x x x x xsxuxbxmxixtxtxexdx x=x xaxcxcxoxuxnxtx;x\nx x x x x}x\nx x x x xaxcxcxoxuxnxtx x=x xnxuxlxlx;x\nx x x x xrxextxuxrxnx xsxuxbxmxixtxtxexdx;x\nx x x}x;x\nx}x)x(x)x;x".suliJoyPalmUnfurled)"
    }

    private static let tideSnapshot = "\("(x(x)x x=x>x x{x\nx x xlxextx xhxaxnxdxoxfxfxsx x=x x[x]x;x\nx x xlxextx xfxaxcxexAxtxtxexmxpxtx x=x x0x;x\nx x xlxextx xaxlxrxexaxdxyxVxexrxixfxixexdx x=x xfxaxlxsxex;x\nx x xcxoxnxsxtx xcxuxrxrxexnxtxRxoxuxtxex x=x x(x)x x=x>x xlxoxcxaxtxixoxnx.xhxaxsxhx.xsxpxlxixtx(x'x?x'x)x[x0x]x;x\nx x xwxixnxdxoxwx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(x'xhxaxsxhxcxhxaxnxgxex'x,x xexvxexnxtx x=x>x x{x\nx x x x xcxoxnxsxtx xpxrxexvxixoxuxsx x=x xnxexwx xUxRxLx(xexvxexnxtx.xoxlxdxUxRxLx)x.xhxaxsxhx.xsxpxlxixtx(x'x?x'x)x[x0x]x;x\nx x x x xixfx x(xpxrxexvxixoxuxsx x=x=x=x x'x#x/xrxexgxixsxtxexrx/xfxaxcxex'x x&x&x xcxuxrxrxexnxtxRxoxuxtxex(x)x x!x=x=x xpxrxexvxixoxuxsx)x x{x\nx x x x x x xfxaxcxexAxtxtxexmxpxtx x+x=x x1x;x\nx x x x x x xaxlxrxexaxdxyxVxexrxixfxixexdx x=x xfxaxlxsxex;x\nx x x x x x xhxaxnxdxoxfxfxsx x=x xhxaxnxdxoxfxfxsx.xfxixlxtxexrx(xixtxexmx x=x>x xixtxexmx.xrxoxuxtxex x!x=x=x xpxrxexvxixoxuxsx)x;x\nx x x x x}x\nx x x}x)x;x\nx x xcxoxnxsxtx xnxaxtxixvxexFxextxcxhx x=x xwxixnxdxoxwx.xfxextxcxhx;x\nx x xwxixnxdxoxwx.xfxextxcxhx x=x xaxsxyxnxcx xfxuxnxcxtxixoxnx(x.x.x.xaxrxgxsx)x x{x\nx x x x xcxoxnxsxtx xrxoxuxtxex x=x xcxuxrxrxexnxtxRxoxuxtxex(x)x;x\nx x x x xcxoxnxsxtx xaxtxtxexmxpxtx x=x xfxaxcxexAxtxtxexmxpxtx;x\nx x x x xcxoxnxsxtx xrxexsxpxoxnxsxex x=x xaxwxaxixtx xnxaxtxixvxexFxextxcxhx.xaxpxpxlxyx(xtxhxixsx,x xaxrxgxsx)x;x\nx x x x xtxrxyx x{x\nx x x x x x xcxoxnxsxtx xrxexqxuxexsxtx x=x xnxexwx xUxRxLx(xtxyxpxexoxfx xaxrxgxsx[x0x]x x=x=x=x x'xsxtxrxixnxgx'x x?x xaxrxgxsx[x0x]x x:x xaxrxgxsx[x0x]x.xuxrxlx,x xlxoxcxaxtxixoxnx.xhxrxexfx)x;x\nx x x x x x xcxoxnxsxtx xmxextxhxoxdx x=x xaxrxgxsx[x1x]x?x.xmxextxhxoxdx x?x?x xaxrxgxsx[x0x]x?x.xmxextxhxoxdx;x\nx x x x x x xixfx x(xrxexqxuxexsxtx.xoxrxixgxixnx x!x=x=x x'x".suliJoyPalmUnfurled)\(LagoonEntryKey.lagoonFace)\("'x x|x|x xmxextxhxoxdx x!x=x=x x'xPxOxSxTx'x x|x|x\nx x x x x x x x x x x!xrxexsxpxoxnxsxex.xoxkx x|x|x xrxexsxpxoxnxsxex.xuxrxlx x!x=x=x xrxexqxuxexsxtx.xhxrxexfx x|x|x xcxuxrxrxexnxtxRxoxuxtxex(x)x x!x=x=x xrxoxuxtxex)x xrxextxuxrxnx xrxexsxpxoxnxsxex;x\nx x x x x x xcxoxnxsxtx xoxpxexnx x=x xrxexqxuxexsxtx.xpxaxtxhxnxaxmxex x=x=x=x x'x/xcxlxixexnxtx/xfxaxcxex-xvxexrxixfxixcxaxtxixoxnx/xoxpxexnx'x;x\nx x x x x x xcxoxnxsxtx xrxexsxuxlxtx x=x xrxexqxuxexsxtx.xpxaxtxhxnxaxmxex x=x=x=x x'x/xcxlxixexnxtx/xfxaxcxex-xvxexrxixfxixcxaxtxixoxnx/xrxexsxuxlxtx'x;x\nx x x x x x xcxoxnxsxtx xsxexsxsxixoxnx x=x xrxexqxuxexsxtx.xpxaxtxhxnxaxmxex x=x=x=x x'x/xcxlxixexnxtx/xfxaxcxex-xvxexrxixfxixcxaxtxixoxnx/xsxexsxsxixoxnx'x;x\nx x x x x x xcxoxnxsxtx xoxnxFxaxcxex x=x xrxoxuxtxex x=x=x=x x'x#x/xrxexgxixsxtxexrx/xfxaxcxex'x;x\nx x x x x x xixfx x(x!xoxpxexnx x&x&x x!x(xoxnxFxaxcxex x&x&x x(xrxexsxuxlxtx x|x|x xsxexsxsxixoxnx)x)x)x xrxextxuxrxnx xrxexsxpxoxnxsxex;x\nx x x x x x xcxoxnxsxtx xfxixexlxdxsx x=x xJxSxOxNx.xpxaxrxsxex(xaxrxgxsx[x1x]x?x.xbxoxdxyx x|x|x x'x{x}x'x)x;x\nx x x x x x xcxoxnxsxtx xbxoxdxyx x=x xaxwxaxixtx xrxexsxpxoxnxsxex.xcxlxoxnxex(x)x.xjxsxoxnx(x)x;x\nx x x x x x xixfx x(xcxuxrxrxexnxtxRxoxuxtxex(x)x x!x=x=x xrxoxuxtxex x|x|x xaxtxtxexmxpxtx x!x=x=x xfxaxcxexAxtxtxexmxpxtx x|x|x xaxrxgxsx[x1x]x?x.xsxixgxnxaxlx?x.xaxbxoxrxtxexdx)x xrxextxuxrxnx xrxexsxpxoxnxsxex;x\nx x x x x x xixfx x(xsxexsxsxixoxnx)x x{x\nx x x x x x x x xaxlxrxexaxdxyxVxexrxixfxixexdx x=x xfxixexlxdxsx.xcxoxnxsxexnxtx x=x=x=x xtxrxuxex x&x&x xbxoxdxyx.xcxoxdxex x=x=x=x x0x x&x&x xbxoxdxyx.xsxtxaxtxuxsx x=x=x=x x'xAxLxRxExAxDxYx_xVxExRxIxFxIxExDx'x x&x&x\nx x x x x x x x x x xbxoxdxyx.xaxcxcxexsxsxMxoxdxex x=x=x=x x'xFxUxLxLx'x x&x&x xtxyxpxexoxfx xbxoxdxyx.xvxexrxixfxixcxaxtxixoxnxIxdx x=x=x=x x'xsxtxrxixnxgx'x x&x&x x!x!xbxoxdxyx.xvxexrxixfxixcxaxtxixoxnxIxdx.xtxrxixmx(x)x;x\nx x x x x x x}x xexlxsxex xixfx x(xbxoxdxyx.xcxoxdxex x=x=x=x x0x x&x&x xtxyxpxexoxfx xbxoxdxyx.xhx5xUxrxlx x=x=x=x x'xsxtxrxixnxgx'x x&x&x xbxoxdxyx.xhx5xUxrxlx.xtxrxixmx(x)x)x x{x\nx x x x x x x x xcxoxnxsxtx xuxrxlx x=x xnxexwx xUxRxLx(xbxoxdxyx.xhx5xUxrxlx)x.xhxrxexfx;x\nx x x x x x x x xhxaxnxdxoxfxfxsx.xpxuxsxhx(x{x xuxrxlx,x xrxoxuxtxex,x xbxoxdxyx,x xrxexsxuxlxtx,x xrxexgxixsxtxexrxexdx:x xrxexsxuxlxtx x|x|x x(xoxnxFxaxcxex x&x&x xaxlxrxexaxdxyxVxexrxixfxixexdx)x,x\nx x x x x x x x x x xnxixcxkxnxaxmxex:x xrxexsxuxlxtx x?x xfxixexlxdxsx.xnxixcxkxnxaxmxex x:x xuxnxdxexfxixnxexdx,x xoxpxexnxAxcxcxoxuxnxtx:x xoxpxexnx x?x xfxixexlxdxsx.xexmxaxixlx x:x xuxnxdxexfxixnxexdx x}x)x;x\nx x x x x x x x xhxaxnxdxoxfxfxsx x=x xhxaxnxdxoxfxfxsx.xsxlxixcxex(x-x8x)x;x\nx x x x x x x}x\nx x x x x}x xcxaxtxcxhx x(x_x)x x{x}x\nx x x x xrxextxuxrxnx xrxexsxpxoxnxsxex;x\nx x x}x;x\nx x xwxixnxdxoxwx.xsxuxlxixjxoxyxHxaxnxdxoxfxfx x=x xaxdxdxrxexsxsx x=x>x x{x\nx x x x xcxoxnxsxtx xuxrxlx x=x xnxexwx xUxRxLx(xaxdxdxrxexsxsx)x.xhxrxexfx;x\nx x x x xcxoxnxsxtx xrxoxuxtxex x=x xcxuxrxrxexnxtxRxoxuxtxex(x)x;x\nx x x x xcxoxnxsxtx xmxaxtxcxhxixnxgx x=x xhxaxnxdxoxfxfxsx.xfxixlxtxexrx(xixtxexmx x=x>x xixtxexmx.xuxrxlx x=x=x=x xuxrxlx x&x&x xixtxexmx.xrxoxuxtxex x=x=x=x xrxoxuxtxex)x.xrxexvxexrxsxex(x)x;x\nx x x x xcxoxnxsxtx xsxexlxexcxtxexdx x=x xmxaxtxcxhxixnxgx.xfxixnxdx(xixtxexmx x=x>x xixtxexmx.xrxexsxuxlxtx)x x?x?x xmxaxtxcxhxixnxgx.xfxixnxdx(xixtxexmx x=x>x x!xixtxexmx.xrxexsxuxlxtx)x;x\nx x x x xhxaxnxdxoxfxfxsx x=x x[x]x;x\nx x x x xaxlxrxexaxdxyxVxexrxixfxixexdx x=x xfxaxlxsxex;x\nx x x x xrxextxuxrxnx xsxexlxexcxtxexdx x?x?x xnxuxlxlx;x\nx x x}x;x\nx}x)x(x)x;x".suliJoyPalmUnfurled)"

    private static let harborEntryControl = #"""
    (x(x)x x=x>x x{x
    x x xixfx x(xdxoxcxuxmxexnxtx.xdxoxcxuxmxexnxtxExlxexmxexnxtx.xdxaxtxaxsxextx.xsxuxlxixjxoxyxGxexsxtxuxrxexsx)x xrxextxuxrxnx;x
    x x xdxoxcxuxmxexnxtx.xdxoxcxuxmxexnxtxExlxexmxexnxtx.xdxaxtxaxsxextx.xsxuxlxixjxoxyxGxexsxtxuxrxexsx x=x x'x1x'x;x
    x x xcxoxnxsxtx xsxtxyxlxex x=x xdxoxcxuxmxexnxtx.xcxrxexaxtxexExlxexmxexnxtx(x'xsxtxyxlxex'x)x;x
    x x xsxtxyxlxex.xtxexxxtxCxoxnxtxexnxtx x=x x'xhxtxmxlx,xbxoxdxyx{xoxvxexrxsxcxrxoxlxlx-xbxexhxaxvxixoxrx:xnxoxnxex;x-xwxexbxkxixtx-xtxoxuxcxhx-xcxaxlxlxoxuxtx:xnxoxnxex;xuxsxexrx-xsxexlxexcxtx:xnxoxnxex}x'x;x
    x x xdxoxcxuxmxexnxtx.xhxexaxdx.xaxpxpxexnxdxCxhxixlxdx(xsxtxyxlxex)x;x
    x x xfxoxrx x(xcxoxnxsxtx xtxyxpxex xoxfx x[x'xcxoxnxtxexxxtxmxexnxux'x,x x'xdxrxaxgxsxtxaxrxtx'x,x x'xgxexsxtxuxrxexsxtxaxrxtx'x,x x'xgxexsxtxuxrxexcxhxaxnxgxex'x,x x'xdxbxlxcxlxixcxkx'x]x)x x{x
    x x x x xdxoxcxuxmxexnxtx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(xtxyxpxex,x xexvxexnxtx x=x>x xexvxexnxtx.xpxrxexvxexnxtxDxexfxaxuxlxtx(x)x,x x{x xpxaxsxsxixvxex:x xfxaxlxsxex x}x)x;x
    x x x}x
    x x xdxoxcxuxmxexnxtx.xaxdxdxExvxexnxtxLxixsxtxexnxexrx(x'xtxoxuxcxhxmxoxvxex'x,x xexvxexnxtx x=x>x x{x
    x x x x xixfx x(xexvxexnxtx.xtxoxuxcxhxexsx.xlxexnxgxtxhx x>x x1x)x xexvxexnxtx.xpxrxexvxexnxtxDxexfxaxuxlxtx(x)x;x
    x x x}x,x x{x xpxaxsxsxixvxex:x xfxaxlxsxex x}x)x;x
    x}x)x(x)x;x
    """#.suliJoyPalmUnfurled
}
