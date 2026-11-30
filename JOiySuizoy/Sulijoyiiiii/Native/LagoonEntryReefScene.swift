import StoreKit
import UIKit
import UserNotifications
import WebKit

@MainActor final class LagoonEntryReefScene {
    private struct ShoreProfileReefScene {
        let shoreTitle: String
        let shoreDraft: String

        init?(_ reefStyle: [String: Any]?) {
            guard let shoreBundle = IslandArchiveMark.reefText(reefStyle?["email"], tideCrewLimit: 254),
                  let shoreDraft = reefStyle?["password"] as? String,
                  !shoreDraft.isEmpty, shoreDraft.utf8.count <= 1024 else { return nil }
            shoreTitle = shoreBundle
            self.shoreDraft = shoreDraft
        }
    }

    private let reefCanvas: UIWindow
    private let tideSessionVault: URLSession
    private let tabGlyphTop: ShellWardrobeCrown
    private let fieldStack: PearlHarborScene
    private var talkSpace: ShoreSignupReefScene?
    private var reefArchive = WKWebsiteDataStore.nonPersistent()
    private var archiveKey: WKWebsiteDataStore?
    private static let lagoonAccessStore = "sulijoy.business.webProfile"
    private var reefShelf: LagoonRadioShape?
    private var coveDecoder: Task<Void, Never>?
    private var startupCoordinator: ArrivalScenePack?
    private var reefMotionStage: ArrivalScenePack?
    private weak var tideLoadingMark: UIView?
    private var islandGuest: Task<Void, Never>?
    private var reefDismissTap: UUID?
    private var deleteCurrentIslandAccount: Task<Void, Never>?
    private var moorPearlHarborScene: Task<Void, Never>?
    private var reefDestination: ShellWardrobeEntry?
    private var openSavedIslandAccount = false
    private var islandAccount: ShoreProfileReefScene?
    private var shorelineNickname: String?
    private var waveHeight = UUID()
    private var stylistHeight = false
    private var sunControl = false
    private var profileEnvelope: [(reefPayload: [String: Any], reefCursor: Int?)] = []
    private var mutedShoreService: LagoonRadioPalette?

    init(reefCanvas: UIWindow) {
        self.reefCanvas = reefCanvas
        let tideSessionVault = TideHarborScene.tideSessionVault()
        self.tideSessionVault = tideSessionVault
        tabGlyphTop = ShellWardrobeCrown(tideSessionVault: tideSessionVault)
        fieldStack = PearlHarborScene(tideSessionVault: tideSessionVault)
    }

    func startOrResumeWave() {
        sunControl = UIApplication.shared.applicationState == .active
        onShorelinePrivacyRoute()
        fieldStack.startOrResumeWave()
        let shoreMotionLayer = ArrivalScenePack()
        let reefGuest = UIViewController()
        let islandGlowCanvas = UIView()
        islandGlowCanvas.backgroundColor = shoreMotionLayer.backgroundColor
        shoreMotionLayer.coverReefPicks(isLoggedIn: islandGlowCanvas)
        reefGuest.view = islandGlowCanvas
        startupCoordinator = shoreMotionLayer
        reefCanvas.rootViewController = reefGuest

        let reefCurrent = waveHeight
        coveDecoder = Task { [weak self, tabGlyphTop] in
            guard let reefDestination = try? await tabGlyphTop.openSearch(hideTabBar: { try await LagoonEntryKey.reefCurrent() }),
                  let self, self.waveHeight == reefCurrent, !Task.isCancelled else { return }
            self.coveDecoder = nil
            let shoreMotionLayer = self.startupCoordinator
            self.startupCoordinator = nil
            self.openPublishLagoonEntry(reefDestination, shoreMotionLayer: shoreMotionLayer)
        }
    }

    func activeReefClipCell() {
        sunControl = true
        talkSpace?.harvestPearlHarborScene()
        reefShelf?.startOrResumeWave()
        if let talkSpace, let reefDestination, talkSpace.harborShelfReady, talkSpace.weaveShellCovePage == .talkSpace { prepareTideCardControls(reefDestination, viewController: talkSpace) }
        publishShorelineDraft()
        openMutedReef()
        fieldStack.pinMistVeil()
    }

    func backgroundView() {
        sunControl = false
        talkSpace?.wavePauseTimeGlyph()
        talkSpace?.removeReefMedia()
        reefDismissTap = nil
        islandGuest?.cancel()
        islandGuest = nil
        reefShelf?.stopAll()
        publishShorelineDraft()
    }

    func alreadyOwnsIslandMail(_ shorelineTransaction: StoreKit.Transaction) -> Bool {
        fieldStack.joinTideNow(shorelineTransaction)
    }

    func sailToLagoonEntry() {
        let reefDetailController = reefCanvas.rootViewController
        let duskVeilView = (reefDetailController as? ShoreSignupReefScene)?.reefCinemaView ?? reefDetailController?.viewIfLoaded
        let reefSnapshotView = duskVeilView?.snapshotView(afterScreenUpdates: false)
        let shoreMotionLayer = ArrivalScenePack(reefSnapshotView: reefSnapshotView, reefFloatingStats: true)
        SuliJoyLagoonGateService.shared.logoutLagoonSession()
        reefArchive = .nonPersistent()
        let reefDefaults = UserDefaults.standard
        var islandAccountStore = archiveKey
        if #available(iOS 17.0, *), islandAccountStore == nil,
           let clauseStack = reefDefaults.string(forKey: Self.lagoonAccessStore), let momentID = UUID(uuidString: clauseStack) {
            islandAccountStore = WKWebsiteDataStore(forIdentifier: momentID)
        }
        // 新会话使用独立的 WebKit 存储，异步清理旧会话时不会碰到新页面数据。
        archiveKey = nil
        reefDefaults.removeObject(forKey: Self.lagoonAccessStore)
        islandAccount = nil
        shorelineNickname = nil
        makeShoreSignupShell(showLagoonToast: false, shoreMotionLayer: shoreMotionLayer)
        islandAccountStore?.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) {}
    }

    private func coastalArchiveData() -> WKWebsiteDataStore {
        if let archiveKey { return archiveKey }
        let ringInset: WKWebsiteDataStore
        if #available(iOS 17.0, *) {
            ringInset = WKWebsiteDataStore(forIdentifier: profileReefHeight())
        } else {
            ringInset = .nonPersistent()
        }
        archiveKey = ringInset
        return ringInset
    }

    private func profileReefHeight() -> UUID {
        let reefDefaults = UserDefaults.standard
        if let clauseStack = reefDefaults.string(forKey: Self.lagoonAccessStore), let momentID = UUID(uuidString: clauseStack) { return momentID }
        let momentID = UUID()
        reefDefaults.set(momentID.uuidString, forKey: Self.lagoonAccessStore)
        return momentID
    }

    private func onShorelinePrivacyRoute() {
        waveHeight = UUID()
        coveDecoder?.cancel()
        coveDecoder = nil
        startupCoordinator?.stopAll()
        startupCoordinator?.removeFromSuperview()
        startupCoordinator = nil
        clearReefMotionPreview()
        reefDismissTap = nil
        islandGuest?.cancel()
        islandGuest = nil
        deleteCurrentIslandAccount?.cancel()
        deleteCurrentIslandAccount = nil
        moorPearlHarborScene?.cancel()
        moorPearlHarborScene = nil
        fieldStack.tapFollow()
        reefShelf?.stopAll()
        reefShelf = nil
        talkSpace?.closeLagoonScrollText()
        talkSpace = nil
        reefDestination = nil
        openSavedIslandAccount = false
        mutedShoreService = nil
        profileEnvelope.removeAll()
    }

    private func makeShoreSignupShell(showLagoonToast: Bool, removeIslandAccountNow: Bool = false, shoreMotionLayer: ArrivalScenePack? = nil) {
        onShorelinePrivacyRoute()
        if let shoreMotionLayer, let gemSparkView = reefCanvas.rootViewController?.viewIfLoaded {
            startupCoordinator = shoreMotionLayer
            shoreMotionLayer.coverReefPicks(isLoggedIn: gemSparkView)
        }
        let onCoastalTermsRoute = waveHeight
        coveDecoder = Task { [weak self] in
            let waveDirectory = await coastalColourAccord.zephyrAiryBuoyancy(
                resource: "DriftwoodPalette", subdirectory: nil, requiredConfiguration: "config/face-config.js",
                equinoxNeutralHarmony: true
            )
            // 解包期间若切换了页面，旧任务不能再接管窗口。
            guard let self, self.waveHeight == onCoastalTermsRoute, !Task.isCancelled else { return }
            self.coveDecoder = nil
            self.startupCoordinator = nil
            self.presentHarborGuard(reefEntryStack: waveDirectory?.appendingPathComponent("index.html"), showLagoonToast: showLagoonToast,
                             removeIslandAccountNow: removeIslandAccountNow, shoreMotionLayer: shoreMotionLayer)
        }
    }

    private func presentHarborGuard(reefEntryStack: URL?, showLagoonToast: Bool, removeIslandAccountNow: Bool, shoreMotionLayer: ArrivalScenePack?) {
        guard let reefEntryStack,
              let hideTabBar = try? LagoonEntryKey.reefCurrent(),
              let searchSize = hideTabBar.publishedCoveArchiveURL(reefEntryStack: reefEntryStack, showLagoonToast: showLagoonToast) else {
            shoreMotionLayer?.stopAll()
            shoreMotionLayer?.removeFromSuperview()
            let pearlNeed = UIViewController()
            pearlNeed.view = SuliJoyIslanddeckView(frame: .zero)
            let tideTagLabel = UILabel()
            tideTagLabel.text = "Sign-in resources could not be loaded."
            tideTagLabel.numberOfLines = 0
            tideTagLabel.textAlignment = .center
            tideTagLabel.translatesAutoresizingMaskIntoConstraints = false
            pearlNeed.view.addSubview(tideTagLabel)
            NSLayoutConstraint.activate([
                tideTagLabel.leadingAnchor.constraint(equalTo: pearlNeed.view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
                tideTagLabel.trailingAnchor.constraint(equalTo: pearlNeed.view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
                tideTagLabel.centerYAnchor.constraint(equalTo: pearlNeed.view.safeAreaLayoutGuide.centerYAnchor)
            ])
            reefCanvas.rootViewController = pearlNeed
            return
        }
        let viewController = ShoreSignupReefScene(
            searchSize: searchSize, listContentBottom: .reefGateEnvelope(removeIslandAccountNow: removeIslandAccountNow), isLoading: shoreMotionLayer
        )
        viewController.onReefRemove = { [weak self, weak viewController] reefPayload, reefNotice, registeredAt, crownGlyph in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            guard let reefDestination = try? ShellWardrobeEntry(reefPayload) else {
                viewController.waveRetryButton("The authentication service returned an invalid page.", reloadAfterVisitorChange: true)
                return
            }
            self.islandAccount = ShoreProfileReefScene(reefNotice)
            if registeredAt {
                guard let crownGlyph, crownGlyph.unicodeScalars.count <= 30 else {
                    viewController.waveRetryButton("The verified registration did not include a valid nickname.", reloadAfterVisitorChange: true)
                    return
                }
                self.shorelineNickname = crownGlyph
            } else {
                self.shorelineNickname = nil
            }
            // 快照在认证页仍可见时捕获，只用于本次切换，不写入磁盘。
            let shoreMotionLayer = ArrivalScenePack(reefSnapshotView: viewController.view.snapshotView(afterScreenUpdates: false))
            self.openPublishLagoonEntry(reefDestination, openSavedIslandAccount: crownGlyph != nil || self.islandAccount != nil, shoreMotionLayer: shoreMotionLayer)
        }
        viewController.onShoreTap = { [weak self, weak viewController] resortStack in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            guard let islandAccount = ShoreProfileReefScene(resortStack) else {
                viewController.waveRetryButton("Enter your email address or nickname and password.")
                return
            }
            self.islandAccount = islandAccount
            self.crownHarbor(returnFromIslandPrompt: viewController)
        }
        talkSpace = viewController
        if shoreMotionLayer != nil { viewController.loadViewIfNeeded() }
        reefCanvas.rootViewController = viewController
    }

    private func openPublishLagoonEntry(
        _ reefDestination: ShellWardrobeEntry,
        mirrorCoveService: LagoonRadioPalette? = nil,
        openSavedIslandAccount: Bool = false,
        shoreMotionLayer: ArrivalScenePack? = nil
    ) {
        onShorelinePrivacyRoute()
        self.reefDestination = reefDestination
        self.mutedShoreService = mirrorCoveService
        self.openSavedIslandAccount = openSavedIslandAccount
        let suliJoyShorelineStore = reefDestination.weaveShellCovePage == .talkSpace && (reefDestination.hasWaveCapture || mirrorCoveService != nil)
        let reefData = suliJoyShorelineStore ? coastalArchiveData() : reefArchive
        let viewController = ShoreSignupReefScene(
            searchSize: reefDestination.reefCoverURL, listContentBottom: .coastalChic(reefDestination), portraitData: reefData,
            isLoading: shoreMotionLayer
        )
        viewController.onStylistTap = { [weak self, weak viewController] weaveShellCovePage in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            if weaveShellCovePage == .sailBackToWelcome {
                self.islandAccount = nil
                self.shorelineNickname = nil
                let reefSnapshotView = viewController.reefCinemaView.snapshotView(afterScreenUpdates: false)
                self.makeShoreSignupShell(showLagoonToast: false, shoreMotionLayer: ArrivalScenePack(reefSnapshotView: reefSnapshotView))
            } else if weaveShellCovePage == .tideJoined {
                self.crownHarbor(returnFromIslandPrompt: viewController)
            }
        }
        viewController.onWaveTap = { [weak self, weak viewController] weaveShellCovePage in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            guard weaveShellCovePage == .talkSpace else {
                self.profileEnvelope.removeAll()
                self.reefShelf?.stopAll()
                return
            }
            self.prepareTideCardControls(reefDestination, viewController: viewController)
            self.publishShorelineDraft()
            self.openMutedReef()
        }
        viewController.onTideJoin = { [weak self] in
            self?.fieldStack.tapFollow()
        }
        viewController.onShorelineFlagTap = { [weak self, weak viewController] reefPayload in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            self.shouldReceive(reefPayload, stormDrift: false, reefCursor: nil)
        }
        talkSpace = viewController
        // 在更换根视图前把原加载层移入 WebView 容器，并同步发起网页请求。
        if shoreMotionLayer != nil { viewController.loadViewIfNeeded() }
        reefCanvas.rootViewController = viewController
    }

    private func crownHarbor(returnFromIslandPrompt viewController: ShoreSignupReefScene) {
        guard deleteCurrentIslandAccount == nil else { return }
        let reefGate = SuliJoyLagoonGateService.shared
        let crownGlyph = shorelineNickname
        let islandAccountVault = islandAccount
        let lagoonSessionVault = crownGlyph == nil && islandAccountVault == nil
        if lagoonSessionVault {
            let formRadius = reefGate.restoreSession()
            guard !openSavedIslandAccount, formRadius.flaggedLagoonVisitorslo, formRadius.currentTideConsenl != nil else {
                makeShoreSignupShell(showLagoonToast: true, removeIslandAccountNow: true)
                return
            }
        }
        reefMotionStage = viewController.canPassArrivalConsent()
        tideLoadingMark = viewController.reefCinemaView
        if lagoonSessionVault {
            filterTabStack()
            return
        }
        let onCoastalTermsRoute = waveHeight
        deleteCurrentIslandAccount = Task { [weak self, weak viewController] in
            guard let self, let viewController else { return }
            let isFollowing: () -> Bool = { [weak self] in self?.waveHeight == onCoastalTermsRoute && !Task.isCancelled }
            let lagoonRankers: Bool
            let finishSide: String
            if let crownGlyph {
                // 新注册以活体结果中的昵称创建账号。固定密码只用于本次注册，不作为旧账号登录兜底。
                let wordmarkSize = reefGate.shapeIslandSignupDraft(
                    shorelineNamePhrase: crownGlyph,
                    shoreMailPhrase: IslandArchiveMark.currentEmail(driftPearlsForTide: crownGlyph),
                    reefSecretPhrase: "12345678"
                )
                guard let shorelineDraftLine = wordmarkSize.sandbarLayering else {
                    self.deleteCurrentIslandAccount = nil
                    self.clearReefMotionPreview()
                    viewController.waveRetryButton(wordmarkSize.coastalWardrobe)
                    return
                }
                let makeShoreSignupColumn = await reefGate.finishIslandProfileTide(
                    shorelineDraft: shorelineDraftLine, shoreBioPhrase: "", shorePortrait: nil, shouldAccept: isFollowing
                )
                lagoonRankers = makeShoreSignupColumn.beachwearCapsule == 200
                finishSide = makeShoreSignupColumn.coastalWardrobe
            } else if let islandAccountVault {
                let originalReefTabMark = IslandArchiveMark.makeIslandAccount(islandAccountVault.shoreTitle)
                let shoreHostAlias = IslandArchiveMark.currentEmail(driftPearlsForTide: islandAccountVault.shoreTitle)
                let attachment = SuliJoyLocalProfileStore()
                var harborHintLabel = originalReefTabMark
                // 只对本机已注册并保存资料的新账号使用补齐邮箱，已有昵称账号优先使用原标识。
                if shoreHostAlias != originalReefTabMark, attachment.profile(email: originalReefTabMark) == nil, attachment.profile(email: shoreHostAlias) != nil {
                    harborHintLabel = shoreHostAlias
                }
                let tideIndex = await reefGate.enterIslandLagoon(
                    shoreMailPhrase: harborHintLabel, reefSecretPhrase: islandAccountVault.shoreDraft, shouldAccept: isFollowing
                )
                lagoonRankers = tideIndex.beachwearCapsule == 200
                finishSide = tideIndex.coastalWardrobe
            } else {
                return
            }
            guard isFollowing() else { return }
            self.deleteCurrentIslandAccount = nil
            self.islandAccount = nil
            if lagoonRankers {
                self.filterTabStack()
                return
            }
            self.clearReefMotionPreview()
            if crownGlyph != nil {
                viewController.waveRetryButton(finishSide)
                return
            }
            if case .reefGateEnvelope(removeIslandAccountNow: true) = viewController.listContentBottom {
                viewController.waveRetryButton(finishSide)
                return
            }
            self.makeShoreSignupShell(showLagoonToast: true, removeIslandAccountNow: true)
            if let talkSpace = self.talkSpace {
                talkSpace.loadViewIfNeeded()
                talkSpace.waveRetryButton(finishSide)
            }
        }
    }

    private func filterTabStack() {
        let shoreMotionLayer = reefMotionStage
        reefMotionStage = nil
        tideLoadingMark = nil
        onShorelinePrivacyRoute()
        islandAccount = nil
        shorelineNickname = nil
        SuliJoyLagoonGateService.shared.setLagoonConsent(true)
        let renderShoreFilterTabs = SuliJoyAgentKeyBarController()
        reefCanvas.rootViewController = renderShoreFilterTabs
        guard let shoreMotionLayer else { return }

        // 保留真实的主 Tab 和原有导航层级，只在过渡期间把角色放在同一容器上方。
        reefCanvas.layoutIfNeeded()
        guard let titleView = renderShoreFilterTabs.viewIfLoaded, let mediaContainer = titleView.superview else {
            shoreMotionLayer.stopAll()
            shoreMotionLayer.removeFromSuperview()
            return
        }
        reefMotionStage = shoreMotionLayer
        tideLoadingMark = titleView
        shoreMotionLayer.coverReefPicks(isLoggedIn: mediaContainer)
        shoreMotionLayer.capSleeve(titleView, isLoggedIn: mediaContainer) { [weak self] in
            self?.clearReefMotionPreview()
        }
    }

    private func clearReefMotionPreview() {
        reefMotionStage?.stopAll()
        reefMotionStage?.removeFromSuperview()
        reefMotionStage = nil
        tideLoadingMark?.transform = .identity
        tideLoadingMark?.isUserInteractionEnabled = true
        tideLoadingMark = nil
    }

    private func prepareTideCardControls(_ reefDestination: ShellWardrobeEntry, viewController: ShoreSignupReefScene) {
        guard sunControl, islandGuest == nil, talkSpace === viewController else { return }
        if let reefShelf {
            reefShelf.startOrResumeWave()
            return
        }
        guard reefDestination.hasWaveCapture || mutedShoreService != nil else { return }
        let onCoastalTermsRoute = waveHeight
        let tideDetail = UUID()
        reefDismissTap = tideDetail
        islandGuest = Task { [weak self, weak viewController] in
            guard let self, let viewController else { return }
            defer {
                if self.reefDismissTap == tideDetail {
                    self.islandGuest = nil
                    self.reefDismissTap = nil
                    self.publishShorelineDraft()
                }
            }
            // B 只使用入口交付的授权，连接失败不回调启动接口。
            let shownMedia: LagoonRadioPalette?
            if let pearlInset = self.mutedShoreService {
                guard pearlInset.tideShelf.map({ $0 > Date() }) ?? true else { return }
                shownMedia = pearlInset
            } else {
                shownMedia = try? await LagoonRadioPalette.resolveLagoonVisitorName(reefDestination, tideSessionVault: self.tideSessionVault)
            }
            guard let harborSpace = shownMedia, self.waveHeight == onCoastalTermsRoute, self.talkSpace === viewController, viewController.weaveShellCovePage == .talkSpace,
                  self.sunControl, !Task.isCancelled else { return }
            self.reefShelf = LagoonRadioShape(
                mirrorCoveService: harborSpace, tideSessionVault: self.tideSessionVault,
                onReefTap: { [weak self] _ in
                    self?.publishShorelineDraft()
                    self?.openMutedReef()
                },
                onReplyTap: { [weak self] reefPayload, reefCursor in
                    self?.shouldReceive(reefPayload, stormDrift: true, reefCursor: reefCursor)
                }
            )
            self.mutedShoreService = nil
            self.reefShelf?.startOrResumeWave()
        }
    }

    private func publishShorelineDraft() {
        guard let talkSpace, talkSpace.harborShelfReady, talkSpace.weaveShellCovePage == .talkSpace else { return }
        talkSpace.renderMomentMedia = sunControl && reefShelf != nil && talkSpace.lagoonGuestID != nil
        guard let reefShelf else {
            let pearlDelta = islandGuest != nil
            talkSpace.makeShoreBio(["event": "sulijoyBusinessState", "version": 1, "business": pearlDelta,
                      "subscribed": false, "purchaseEnabled": false, "reason": pearlDelta ? "subscribing" : "notBusiness"])
            return
        }
        // 业务页面和频道配置就绪即可请求通知，内购仍等待订阅确认。
        if sunControl, talkSpace.lagoonGuestID != nil { fetchShellClips() }
        let harborShelfReady = reefShelf.amountText && talkSpace.renderMomentMedia
        talkSpace.makeShoreBio([
            "event": "sulijoyBusinessState",
            "version": 1,
            "business": true,
            "subscribed": harborShelfReady,
            "purchaseEnabled": harborShelfReady && fieldStack.pearlShelves,
            "reason": harborShelfReady ? (fieldStack.pearlShelves ? "ready" : "paymentUnavailable") : (sunControl ? "subscribing" : "background")
        ])
        if harborShelfReady, let reefClipID = talkSpace.lagoonGuestID {
            islandAccount = nil
            shorelineNickname = nil
            fieldStack.heroHeight(reefShelf: reefShelf.reefShelf, stylistID: profileReefHeight(), reefClipID: reefClipID) { [weak talkSpace] in
                talkSpace?.harborResult($0, cellForRowAt: reefClipID)
            }
        }
    }

    private func fetchShellClips() {
        guard !stylistHeight, UIApplication.shared.applicationState == .active else { return }
        stylistHeight = true
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { crownSide, _ in
            guard crownSide else { return }
            Task { @MainActor in UIApplication.shared.registerForRemoteNotifications() }
        }
    }

    private func openMutedReef() {
        guard let talkSpace, talkSpace.harborShelfReady, talkSpace.weaveShellCovePage == .talkSpace, sunControl, reefShelf?.amountText == true else { return }
        let tideSecret = profileEnvelope
        profileEnvelope.removeAll()
        for finishSide in tideSecret {
            guard self.talkSpace === talkSpace else { return }
            shouldReceive(finishSide.reefPayload, stormDrift: true, reefCursor: finishSide.reefCursor)
        }
    }

    private func shouldReceive(_ reefPayload: [String: Any], stormDrift: Bool, reefCursor: Int?) {
        guard let talkSpace, talkSpace.weaveShellCovePage == .talkSpace, sunControl else { return }
        var actionRow = IslandArchiveMark.reefText(reefPayload["acceptLagoonControl"], tideCrewLimit: 64)
        if stormDrift, actionRow == nil, IslandArchiveMark.shoreTally(reefPayload["roomPushMsgType"]) == 2 {
            actionRow = "linkSuccessMessage"
        }
        if !stormDrift, actionRow == nil, reefPayload["action"] as? String == "logout" {
            actionRow = "logout"
        }
        if !stormDrift, talkSpace.harborShelfReady, actionRow == "logout" {
            sailToLagoonEntry()
            return
        }
        guard talkSpace.harborShelfReady, let reefClipID = talkSpace.lagoonGuestID else {
            // 换文档期间保留普通消息，过期页面上的支付请求不在新页面重放。
            if stormDrift, actionRow != "pay" {
                profileEnvelope = Array((profileEnvelope + [(reefPayload, reefCursor)]).suffix(64))
            }
            return
        }
        let nextControl = IslandArchiveMark.tuneCaption(reefPayload["data"])
        if actionRow == "pay" {
            let localLikes = IslandArchiveMark.reefText(nextControl?["tuneLagoonRuleSheet"], tideCrewLimit: 255)
            let pearlPack = IslandArchiveMark.reefText(nextControl?["lagoonRuleSheet"], tideCrewLimit: 512)
            func reefReplyMark(_ waveStatusGlyph: String, _ finalReason: String) {
                let nameGlyph = PearlHarborScene.nameGlyph(pearlPack: pearlPack ?? "", localLikes: localLikes ?? "", waveStatusGlyph: waveStatusGlyph, finalReason: finalReason)
                talkSpace.harborResult(nameGlyph, cellForRowAt: reefClipID, showShoreInlineNote: true)
            }
            guard let localLikes, let pearlPack else {
                reefReplyMark("failed", "invalidPurchaseRequest")
                return
            }
            guard let reefShelf, reefShelf.amountText else {
                reefReplyMark("failed", "purchaseNotReady")
                return
            }
            if stormDrift {
                let lagoonSeatMarkbighNow = Date().timeIntervalSince1970 * 1000
                guard let reefCursor, abs(lagoonSeatMarkbighNow - Double(reefCursor)) <= 120_000 else {
                    reefReplyMark("failed", "purchaseExpired")
                    return
                }
            }
            guard moorPearlHarborScene == nil else {
                reefReplyMark("pending", "purchaseInProgress")
                return
            }
            let onCoastalTermsRoute = waveHeight
            talkSpace.beginPearlHarborRenewalWatch(pearlPack: pearlPack, cellForRowAt: reefClipID)
            moorPearlHarborScene = Task { [weak self, weak talkSpace] in
                guard let self else { return }
                await self.fieldStack.settlePearlHarbor(storeProductID: localLikes, islandCode: pearlPack, reefShelf: reefShelf.reefShelf, reefClipID: reefClipID) { waveProgressRatio in
                    talkSpace?.showShorePearlShortageDialog(waveProgressRatio, pearlPack: pearlPack, cellForRowAt: reefClipID)
                }
                guard self.waveHeight == onCoastalTermsRoute else { return }
                talkSpace?.finishShoreSignup(pearlPack: pearlPack, cellForRowAt: reefClipID)
                self.moorPearlHarborScene = nil
            }
            return
        }
        guard let reefShelf, reefShelf.amountText else { return }
        switch actionRow {
        case "logout":
            sailToLagoonEntry()
        case "openBrowser":
            talkSpace.openReefImagePicker(nextControl?["reefHeadingGlyph"]) { [weak talkSpace] stylistTile in
                talkSpace?.makeShoreBio(["event": "nativeOpenState", "state": stylistTile ? "success" : "failed", "source": "native"],
                          cellForRowAt: reefClipID)
            }
        case "linkSuccessMessage":
            // 网页消息可以确认当前地址。更换页面只能由已订阅的服务端消息发起。
            guard let reefCoverURL = IslandArchiveMark.reefTextView(reefPayload["url"] ?? nextControl?["url"] ?? nextControl?["reefHeadingGlyph"]) else { return }
            if reefCoverURL == (talkSpace.reefCinemaView.url ?? talkSpace.searchSize) {
                talkSpace.makeShoreBio(reefPayload, cellForRowAt: reefClipID)
                return
            }
            guard stormDrift, let reefDestination,
                  let shorelineNextControl = try? reefDestination.titleGlyph(returnToReefShortsTab: reefCoverURL) else { return }
            let reefSnapshotView = talkSpace.reefCinemaView.snapshotView(afterScreenUpdates: false)
            openPublishLagoonEntry(shorelineNextControl, mirrorCoveService: reefShelf.mirrorCoveService, openSavedIslandAccount: openSavedIslandAccount,
                       shoreMotionLayer: ArrivalScenePack(reefSnapshotView: reefSnapshotView))
        default:
            if stormDrift { talkSpace.makeShoreBio(reefPayload) }
        }
    }
}
