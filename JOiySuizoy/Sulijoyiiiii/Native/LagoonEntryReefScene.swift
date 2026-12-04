import StoreKit
import UIKit
import UserNotifications
import WebKit

@MainActor final class LagoonEntryReefScene {
    private struct ShoreProfileReefScene {
        let shoreTitle: String
        let shoreDraft: String

        init?(_ reefStyle: [String: Any]?) {
            guard let shoreBundle = IslandArchiveMark.reefText(reefStyle?["exmxaxixlx".suliJoyPalmUnfurled], tideCrewLimit: 254),
                  let shoreDraft = reefStyle?["pxaxsxsxwxoxrxdx".suliJoyPalmUnfurled] as? String,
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
    private static let lagoonAccessStore = "sxuxlxixjxoxyx.xbxuxsxixnxexsxsx.xwxexbxPxrxoxfxixlxex".suliJoyPalmUnfurled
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
        fieldStack.activeReefClipCell()
    }

    func backgroundView() {
        sunControl = false
        fieldStack.backgroundView()
        talkSpace?.wavePauseTimeGlyph()
        talkSpace?.removeReefMedia()
        reefDismissTap = nil
        islandGuest?.cancel()
        islandGuest = nil
        reefShelf?.stopAll()
        publishShorelineDraft()
    }

    func alreadyOwnsIslandMail(_ shorelineTransaction: SKPaymentTransaction) -> Bool {
        fieldStack.joinTideNow(shorelineTransaction)
    }

    func absorbPearlHarborRenewal(_ shorelineTransaction: SKPaymentTransaction) async {
        await fieldStack.absorbPearlHarborRenewal(shorelineTransaction)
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
                resource: "DxrxixfxtxwxoxoxdxPxaxlxextxtxex".suliJoyPalmUnfurled, subdirectory: nil, requiredConfiguration: "cxoxnxfxixgx/xfxaxcxex-xcxoxnxfxixgx.xjxsx".suliJoyPalmUnfurled,
                equinoxNeutralHarmony: true
            )
            guard let self, self.waveHeight == onCoastalTermsRoute, !Task.isCancelled else { return }
            self.coveDecoder = nil
            self.startupCoordinator = nil
            self.presentHarborGuard(reefEntryStack: waveDirectory?.appendingPathComponent("ixnxdxexxx.xhxtxmxlx".suliJoyPalmUnfurled), showLagoonToast: showLagoonToast,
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
            tideTagLabel.text = "Sxixgxnx-xixnx xrxexsxoxuxrxcxexsx xcxoxuxlxdx xnxoxtx xbxex xlxoxaxdxexdx.x".suliJoyPalmUnfurled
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
                viewController.waveRetryButton("Txhxex xaxuxtxhxexnxtxixcxaxtxixoxnx xsxexrxvxixcxex xrxextxuxrxnxexdx xaxnx xixnxvxaxlxixdx xpxaxgxex.x".suliJoyPalmUnfurled, reloadAfterVisitorChange: true)
                return
            }
            self.islandAccount = ShoreProfileReefScene(reefNotice)
            if registeredAt {
                guard let crownGlyph, crownGlyph.unicodeScalars.count <= 30 else {
                    viewController.waveRetryButton("Txhxex xvxexrxixfxixexdx xrxexgxixsxtxrxaxtxixoxnx xdxixdx xnxoxtx xixnxcxlxuxdxex xax xvxaxlxixdx xnxixcxkxnxaxmxex.x".suliJoyPalmUnfurled, reloadAfterVisitorChange: true)
                    return
                }
                self.shorelineNickname = crownGlyph
            } else {
                self.shorelineNickname = nil
            }
            let shoreMotionLayer = ArrivalScenePack(reefSnapshotView: viewController.view.snapshotView(afterScreenUpdates: false))
            self.openPublishLagoonEntry(reefDestination, openSavedIslandAccount: crownGlyph != nil || self.islandAccount != nil, shoreMotionLayer: shoreMotionLayer)
        }
        viewController.onShoreTap = { [weak self, weak viewController] resortStack in
            guard let self, let viewController, self.talkSpace === viewController else { return }
            guard let islandAccount = ShoreProfileReefScene(resortStack) else {
                viewController.waveRetryButton("Exnxtxexrx xyxoxuxrx xexmxaxixlx xaxdxdxrxexsxsx xoxrx xnxixcxkxnxaxmxex xaxnxdx xpxaxsxsxwxoxrxdx.x".suliJoyPalmUnfurled)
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
            searchSize: reefDestination.reefCoverURL, listContentBottom: .coastalChic(reefDestination, isBusiness: suliJoyShorelineStore), portraitData: reefData,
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
                let wordmarkSize = reefGate.shapeIslandSignupDraft(
                    shorelineNamePhrase: crownGlyph,
                    shoreMailPhrase: IslandArchiveMark.currentEmail(driftPearlsForTide: crownGlyph),
                    reefSecretPhrase: "1x2x3x4x5x6x7x8x".suliJoyPalmUnfurled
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
        guard let reefShelf else {
            let pearlDelta = islandGuest != nil
            talkSpace.makeShoreBio(["exvxexnxtx".suliJoyPalmUnfurled: "sxuxlxixjxoxyxBxuxsxixnxexsxsxSxtxaxtxex".suliJoyPalmUnfurled, "vxexrxsxixoxnx".suliJoyPalmUnfurled: 1, "bxuxsxixnxexsxsx".suliJoyPalmUnfurled: pearlDelta,
                      "sxuxbxsxcxrxixbxexdx".suliJoyPalmUnfurled: false, "pxuxrxcxhxaxsxexExnxaxbxlxexdx".suliJoyPalmUnfurled: false, "rxexaxsxoxnx".suliJoyPalmUnfurled: pearlDelta ? "sxuxbxsxcxrxixbxixnxgx".suliJoyPalmUnfurled : "nxoxtxBxuxsxixnxexsxsx".suliJoyPalmUnfurled])
            return
        }
        if sunControl, talkSpace.lagoonGuestID != nil { fetchShellClips() }
        let harborShelfReady = reefShelf.amountText && sunControl && talkSpace.lagoonGuestID != nil
        talkSpace.makeShoreBio([
            "exvxexnxtx".suliJoyPalmUnfurled: "sxuxlxixjxoxyxBxuxsxixnxexsxsxSxtxaxtxex".suliJoyPalmUnfurled,
            "vxexrxsxixoxnx".suliJoyPalmUnfurled: 1,
            "bxuxsxixnxexsxsx".suliJoyPalmUnfurled: true,
            "sxuxbxsxcxrxixbxexdx".suliJoyPalmUnfurled: harborShelfReady,
            "pxuxrxcxhxaxsxexExnxaxbxlxexdx".suliJoyPalmUnfurled: harborShelfReady && fieldStack.pearlShelves,
            "rxexaxsxoxnx".suliJoyPalmUnfurled: harborShelfReady ? (fieldStack.pearlShelves ? "rxexaxdxyx".suliJoyPalmUnfurled : "pxaxyxmxexnxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled) : (sunControl ? "sxuxbxsxcxrxixbxixnxgx".suliJoyPalmUnfurled : "bxaxcxkxgxrxoxuxnxdx".suliJoyPalmUnfurled)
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
        var actionRow = IslandArchiveMark.reefText(reefPayload["axcxcxexpxtxLxaxgxoxoxnxCxoxnxtxrxoxlx".suliJoyPalmUnfurled], tideCrewLimit: 64)
        if stormDrift, actionRow == nil, IslandArchiveMark.shoreTally(reefPayload["rxoxoxmxPxuxsxhxMxsxgxTxyxpxex".suliJoyPalmUnfurled]) == 2 {
            actionRow = "lxixnxkxSxuxcxcxexsxsxMxexsxsxaxgxex".suliJoyPalmUnfurled
        }
        if !stormDrift, actionRow == nil, reefPayload["axcxtxixoxnx".suliJoyPalmUnfurled] as? String == "lxoxgxoxuxtx".suliJoyPalmUnfurled {
            actionRow = "lxoxgxoxuxtx".suliJoyPalmUnfurled
        }
        if !stormDrift, talkSpace.harborShelfReady, actionRow == "lxoxgxoxuxtx".suliJoyPalmUnfurled {
            sailToLagoonEntry()
            return
        }
        guard talkSpace.harborShelfReady, let reefClipID = talkSpace.lagoonGuestID else {
            if stormDrift, actionRow != "pxaxyx".suliJoyPalmUnfurled {
                profileEnvelope = Array((profileEnvelope + [(reefPayload, reefCursor)]).suffix(64))
            }
            return
        }
        let nextControl = IslandArchiveMark.tuneCaption(reefPayload["dxaxtxax".suliJoyPalmUnfurled])
        if actionRow == "pxaxyx".suliJoyPalmUnfurled {
            let localLikes = IslandArchiveMark.reefText(nextControl?["txuxnxexLxaxgxoxoxnxRxuxlxexSxhxexextx".suliJoyPalmUnfurled], tideCrewLimit: 255)
            let pearlPack = IslandArchiveMark.reefText(nextControl?["lxaxgxoxoxnxRxuxlxexSxhxexextx".suliJoyPalmUnfurled], tideCrewLimit: 512)
            func reefReplyMark(_ waveStatusGlyph: String, _ finalReason: String) {
                let nameGlyph = PearlHarborScene.nameGlyph(pearlPack: pearlPack ?? "", localLikes: localLikes ?? "", waveStatusGlyph: waveStatusGlyph, finalReason: finalReason)
                talkSpace.harborResult(nameGlyph, cellForRowAt: reefClipID, showShoreInlineNote: true)
            }
            guard let localLikes, let pearlPack else {
                reefReplyMark("fxaxixlxexdx".suliJoyPalmUnfurled, "ixnxvxaxlxixdxPxuxrxcxhxaxsxexRxexqxuxexsxtx".suliJoyPalmUnfurled)
                return
            }
            guard let reefShelf, reefShelf.amountText else {
                reefReplyMark("fxaxixlxexdx".suliJoyPalmUnfurled, "pxuxrxcxhxaxsxexNxoxtxRxexaxdxyx".suliJoyPalmUnfurled)
                return
            }
            if stormDrift {
                let lagoonSeatMarkbighNow = Date().timeIntervalSince1970 * 1000
                guard let reefCursor, abs(lagoonSeatMarkbighNow - Double(reefCursor)) <= 120_000 else {
                    reefReplyMark("fxaxixlxexdx".suliJoyPalmUnfurled, "pxuxrxcxhxaxsxexExxxpxixrxexdx".suliJoyPalmUnfurled)
                    return
                }
            }
            guard moorPearlHarborScene == nil else {
                reefReplyMark("pxexnxdxixnxgx".suliJoyPalmUnfurled, "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled)
                return
            }
            let onCoastalTermsRoute = waveHeight
            talkSpace.beginPearlHarborRenewalWatch(pearlPack: pearlPack, cellForRowAt: reefClipID)
            moorPearlHarborScene = Task { [weak self, weak talkSpace] in
                guard let self else { return }
                var displayedOrder = pearlPack
                await self.fieldStack.settlePearlHarbor(storeProductID: localLikes, islandCode: pearlPack, reefShelf: reefShelf.reefShelf, reefClipID: reefClipID) { waveProgressRatio, order in
                    if displayedOrder != order {
                        displayedOrder = order
                        talkSpace?.beginPearlHarborRenewalWatch(pearlPack: order, cellForRowAt: reefClipID)
                    }
                    talkSpace?.showShorePearlShortageDialog(waveProgressRatio, pearlPack: order, cellForRowAt: reefClipID)
                }
                guard self.waveHeight == onCoastalTermsRoute else { return }
                talkSpace?.finishShoreSignup(pearlPack: displayedOrder, cellForRowAt: reefClipID)
                self.moorPearlHarborScene = nil
            }
            return
        }
        guard let reefShelf, reefShelf.amountText else { return }
        switch actionRow {
        case "lxoxgxoxuxtx".suliJoyPalmUnfurled:
            sailToLagoonEntry()
        case "oxpxexnxBxrxoxwxsxexrx".suliJoyPalmUnfurled:
            talkSpace.openReefImagePicker(nextControl?["rxexexfxHxexaxdxixnxgxGxlxyxpxhx".suliJoyPalmUnfurled]) { [weak talkSpace] stylistTile in
                talkSpace?.makeShoreBio(["exvxexnxtx".suliJoyPalmUnfurled: "nxaxtxixvxexOxpxexnxSxtxaxtxex".suliJoyPalmUnfurled, "sxtxaxtxex".suliJoyPalmUnfurled: stylistTile ? "sxuxcxcxexsxsx".suliJoyPalmUnfurled : "fxaxixlxexdx".suliJoyPalmUnfurled, "sxoxuxrxcxex".suliJoyPalmUnfurled: "nxaxtxixvxex".suliJoyPalmUnfurled],
                          cellForRowAt: reefClipID)
            }
        case "lxixnxkxSxuxcxcxexsxsxMxexsxsxaxgxex".suliJoyPalmUnfurled:
            guard let reefCoverURL = IslandArchiveMark.reefTextView(reefPayload["uxrxlx".suliJoyPalmUnfurled] ?? nextControl?["uxrxlx".suliJoyPalmUnfurled] ?? nextControl?["rxexexfxHxexaxdxixnxgxGxlxyxpxhx".suliJoyPalmUnfurled]) else { return }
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
