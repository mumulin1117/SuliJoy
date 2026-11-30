import StoreKit
import UIKit
import UserNotifications
import WebKit

@MainActor final class SuliJoyStartupCoordinator {
    private struct Account {
        let identifier: String
        let password: String

        init?(_ values: [String: Any]?) {
            guard let email = SuliJoyStartupJSON.text(values?["email"], limit: 254),
                  let password = values?["password"] as? String,
                  !password.isEmpty, password.utf8.count <= 1024 else { return nil }
            identifier = email
            self.password = password
        }
    }

    private let window: UIWindow
    private let session: URLSession
    private let api: SuliJoyStartupAPI
    private let purchases: SuliJoyBusinessPurchase
    private var web: SuliJoyStartupWebController?
    private var remoteStore = WKWebsiteDataStore.nonPersistent()
    private var businessStore: WKWebsiteDataStore?
    private static let businessStoreKey = "sulijoy.business.webProfile"
    private var channel: SuliJoyBusinessChannel?
    private var startupTask: Task<Void, Never>?
    private var startupLoading: SuliJoyLookLoadingView?
    private var nativeLoading: SuliJoyLookLoadingView?
    private weak var nativeLoadingTarget: UIView?
    private var channelTask: Task<Void, Never>?
    private var channelAttempt: UUID?
    private var accountTask: Task<Void, Never>?
    private var purchaseTask: Task<Void, Never>?
    private var destination: SuliJoyStartupDestination?
    private var requiresNativeAccount = false
    private var account: Account?
    private var registrationNickname: String?
    private var generation = UUID()
    private var pushRequested = false
    private var foreground = false
    private var pendingMessages: [(body: [String: Any], timestamp: Int?)] = []
    private var initialConnection: SuliJoyBusinessConnection?

    init(window: UIWindow) {
        self.window = window
        let session = SuliJoyStartupTransport.session()
        self.session = session
        api = SuliJoyStartupAPI(session: session)
        purchases = SuliJoyBusinessPurchase(session: session)
    }

    func start() {
        foreground = UIApplication.shared.applicationState == .active
        invalidateRoute()
        purchases.start()
        let loading = SuliJoyLookLoadingView()
        let loader = UIViewController()
        let canvas = UIView()
        canvas.backgroundColor = loading.backgroundColor
        loading.cover(in: canvas)
        loader.view = canvas
        startupLoading = loading
        window.rootViewController = loader

        let current = generation
        startupTask = Task { [weak self, api] in
            guard let destination = try? await api.retryOpen(identity: { try await SuliJoyStartupIdentity.current() }),
                  let self, self.generation == current, !Task.isCancelled else { return }
            self.startupTask = nil
            let loading = self.startupLoading
            self.startupLoading = nil
            self.showRemote(destination, loading: loading)
        }
    }

    func didBecomeActive() {
        foreground = true
        web?.resumePurchaseFeedback()
        channel?.start()
        if let web, let destination, web.ready, web.page == .web { prepareChannel(destination, controller: web) }
        publishBusinessState()
        drainMessages()
        purchases.recover()
    }

    func didEnterBackground() {
        foreground = false
        web?.pausePurchaseFeedback()
        web?.stopBusinessMedia()
        channelAttempt = nil
        channelTask?.cancel()
        channelTask = nil
        channel?.stop()
        publishBusinessState()
    }

    func ownsBusinessPurchase(_ transaction: StoreKit.Transaction) -> Bool {
        purchases.owns(transaction)
    }

    func showLoginAfterLogout() {
        let outgoingController = window.rootViewController
        let outgoingView = (outgoingController as? SuliJoyStartupWebController)?.webView ?? outgoingController?.viewIfLoaded
        let snapshot = outgoingView?.snapshotView(afterScreenUpdates: false)
        let loading = SuliJoyLookLoadingView(snapshot: snapshot, floating: true)
        SuliJoyLagoonGateService.shared.logoutLagoonSession()
        remoteStore = .nonPersistent()
        let defaults = UserDefaults.standard
        var storeToClear = businessStore
        if #available(iOS 17.0, *), storeToClear == nil,
           let stored = defaults.string(forKey: Self.businessStoreKey), let id = UUID(uuidString: stored) {
            storeToClear = WKWebsiteDataStore(forIdentifier: id)
        }
        // 新会话使用独立的 WebKit 存储，异步清理旧会话时不会碰到新页面数据。
        businessStore = nil
        defaults.removeObject(forKey: Self.businessStoreKey)
        account = nil
        registrationNickname = nil
        showAuth(showLogin: false, loading: loading)
        storeToClear?.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast) {}
    }

    private func businessDataStore() -> WKWebsiteDataStore {
        if let businessStore { return businessStore }
        let store: WKWebsiteDataStore
        if #available(iOS 17.0, *) {
            store = WKWebsiteDataStore(forIdentifier: businessProfileID())
        } else {
            store = .nonPersistent()
        }
        businessStore = store
        return store
    }

    private func businessProfileID() -> UUID {
        let defaults = UserDefaults.standard
        if let stored = defaults.string(forKey: Self.businessStoreKey), let id = UUID(uuidString: stored) { return id }
        let id = UUID()
        defaults.set(id.uuidString, forKey: Self.businessStoreKey)
        return id
    }

    private func invalidateRoute() {
        generation = UUID()
        startupTask?.cancel()
        startupTask = nil
        startupLoading?.stop()
        startupLoading?.removeFromSuperview()
        startupLoading = nil
        clearNativeLoading()
        channelAttempt = nil
        channelTask?.cancel()
        channelTask = nil
        accountTask?.cancel()
        accountTask = nil
        purchaseTask?.cancel()
        purchaseTask = nil
        purchases.detach()
        channel?.stop()
        channel = nil
        web?.close()
        web = nil
        destination = nil
        requiresNativeAccount = false
        initialConnection = nil
        pendingMessages.removeAll()
    }

    private func showAuth(showLogin: Bool, fillAccount: Bool = false, loading: SuliJoyLookLoadingView? = nil) {
        invalidateRoute()
        if let loading, let previousView = window.rootViewController?.viewIfLoaded {
            startupLoading = loading
            loading.cover(in: previousView)
        }
        let route = generation
        startupTask = Task { [weak self] in
            let directory = await coastalColourAccord.zephyrAiryBuoyancy(
                resource: "DriftwoodPalette", subdirectory: nil, requiredConfiguration: "config/face-config.js",
                equinoxNeutralHarmony: true
            )
            // 解包期间若切换了页面，旧任务不能再接管窗口。
            guard let self, self.generation == route, !Task.isCancelled else { return }
            self.startupTask = nil
            self.startupLoading = nil
            self.presentAuth(entry: directory?.appendingPathComponent("index.html"), showLogin: showLogin,
                             fillAccount: fillAccount, loading: loading)
        }
    }

    private func presentAuth(entry: URL?, showLogin: Bool, fillAccount: Bool, loading: SuliJoyLookLoadingView?) {
        guard let entry,
              let identity = try? SuliJoyStartupIdentity.current(),
              let address = identity.loginURL(entry: entry, showLogin: showLogin) else {
            loading?.stop()
            loading?.removeFromSuperview()
            let error = UIViewController()
            error.view = SuliJoyIslanddeckView(frame: .zero)
            let label = UILabel()
            label.text = "Sign-in resources could not be loaded."
            label.numberOfLines = 0
            label.textAlignment = .center
            label.translatesAutoresizingMaskIntoConstraints = false
            error.view.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: error.view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
                label.trailingAnchor.constraint(equalTo: error.view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
                label.centerYAnchor.constraint(equalTo: error.view.safeAreaLayoutGuide.centerYAnchor)
            ])
            window.rootViewController = error
            return
        }
        let controller = SuliJoyStartupWebController(
            address: address, content: .auth(fillAccount: fillAccount), arrivalLoading: loading
        )
        controller.onHandoff = { [weak self, weak controller] body, credential, registered, nickname in
            guard let self, let controller, self.web === controller else { return }
            guard let destination = try? SuliJoyStartupDestination(body) else {
                controller.allowRetry("The authentication service returned an invalid page.", reloadAuth: true)
                return
            }
            self.account = Account(credential)
            if registered {
                guard let nickname, nickname.unicodeScalars.count <= 30 else {
                    controller.allowRetry("The verified registration did not include a valid nickname.", reloadAuth: true)
                    return
                }
                self.registrationNickname = nickname
            } else {
                self.registrationNickname = nil
            }
            // 快照在认证页仍可见时捕获，只用于本次切换，不写入磁盘。
            let loading = SuliJoyLookLoadingView(snapshot: controller.view.snapshotView(afterScreenUpdates: false))
            self.showRemote(destination, requiresNativeAccount: nickname != nil || self.account != nil, loading: loading)
        }
        controller.onAccount = { [weak self, weak controller] fields in
            guard let self, let controller, self.web === controller else { return }
            guard let account = Account(fields) else {
                controller.allowRetry("Enter your email address or nickname and password.")
                return
            }
            self.account = account
            self.enterNative(from: controller)
        }
        web = controller
        if loading != nil { controller.loadViewIfNeeded() }
        window.rootViewController = controller
    }

    private func showRemote(
        _ destination: SuliJoyStartupDestination,
        connection: SuliJoyBusinessConnection? = nil,
        requiresNativeAccount: Bool = false,
        loading: SuliJoyLookLoadingView? = nil
    ) {
        invalidateRoute()
        self.destination = destination
        self.initialConnection = connection
        self.requiresNativeAccount = requiresNativeAccount
        let usesBusinessStore = destination.page == .web && (destination.hasConnectionConfiguration || connection != nil)
        let dataStore = usesBusinessStore ? businessDataStore() : remoteStore
        let controller = SuliJoyStartupWebController(
            address: destination.url, content: .remote(destination), websiteDataStore: dataStore,
            arrivalLoading: loading
        )
        controller.onConfirmation = { [weak self, weak controller] page in
            guard let self, let controller, self.web === controller else { return }
            if page == .welcome {
                self.account = nil
                self.registrationNickname = nil
                let snapshot = controller.webView.snapshotView(afterScreenUpdates: false)
                self.showAuth(showLogin: false, loading: SuliJoyLookLoadingView(snapshot: snapshot))
            } else if page == .community {
                self.enterNative(from: controller)
            }
        }
        controller.onReady = { [weak self, weak controller] page in
            guard let self, let controller, self.web === controller else { return }
            guard page == .web else {
                self.pendingMessages.removeAll()
                self.channel?.stop()
                return
            }
            self.prepareChannel(destination, controller: controller)
            self.publishBusinessState()
            self.drainMessages()
        }
        controller.onUnavailable = { [weak self] in
            self?.purchases.detach()
        }
        controller.onBusinessMessage = { [weak self, weak controller] body in
            guard let self, let controller, self.web === controller else { return }
            self.receiveBusiness(body, viaSocket: false, timestamp: nil)
        }
        web = controller
        // 在更换根视图前把原加载层移入 WebView 容器，并同步发起网页请求。
        if loading != nil { controller.loadViewIfNeeded() }
        window.rootViewController = controller
    }

    private func enterNative(from controller: SuliJoyStartupWebController) {
        guard accountTask == nil else { return }
        let gate = SuliJoyLagoonGateService.shared
        let nickname = registrationNickname
        let submittedAccount = account
        let needsRestoredSession = nickname == nil && submittedAccount == nil
        if needsRestoredSession {
            let existing = gate.restoreSession()
            guard !requiresNativeAccount, existing.flaggedLagoonVisitorslo, existing.currentTideConsenl != nil else {
                showAuth(showLogin: true, fillAccount: true)
                return
            }
        }
        nativeLoading = controller.coverForNativeArrival()
        nativeLoadingTarget = controller.webView
        if needsRestoredSession {
            showNativeTab()
            return
        }
        let route = generation
        accountTask = Task { [weak self, weak controller] in
            guard let self, let controller else { return }
            let valid: () -> Bool = { [weak self] in self?.generation == route && !Task.isCancelled }
            let authenticated: Bool
            let message: String
            if let nickname {
                // 新注册以活体结果中的昵称创建账号。固定密码只用于本次注册，不作为旧账号登录兜底。
                let registration = gate.shapeIslandSignupDraft(
                    shorelineNamePhrase: nickname,
                    shoreMailPhrase: SuliJoyStartupJSON.registrationEmail(for: nickname),
                    reefSecretPhrase: "12345678"
                )
                guard let draft = registration.sandbarLayering else {
                    self.accountTask = nil
                    self.clearNativeLoading()
                    controller.allowRetry(registration.coastalWardrobe)
                    return
                }
                let signup = await gate.finishIslandProfileTide(
                    shorelineDraft: draft, shoreBioPhrase: "", shorePortrait: nil, shouldAccept: valid
                )
                authenticated = signup.beachwearCapsule == 200
                message = signup.coastalWardrobe
            } else if let submittedAccount {
                let original = SuliJoyStartupJSON.accountIdentifier(submittedAccount.identifier)
                let alias = SuliJoyStartupJSON.registrationEmail(for: submittedAccount.identifier)
                let profiles = SuliJoyLocalProfileStore()
                var loginIdentifier = original
                // 只对本机已注册并保存资料的新账号使用补齐邮箱，已有昵称账号优先使用原标识。
                if alias != original, profiles.profile(email: original) == nil, profiles.profile(email: alias) != nil {
                    loginIdentifier = alias
                }
                let login = await gate.enterIslandLagoon(
                    shoreMailPhrase: loginIdentifier, reefSecretPhrase: submittedAccount.password, shouldAccept: valid
                )
                authenticated = login.beachwearCapsule == 200
                message = login.coastalWardrobe
            } else {
                return
            }
            guard valid() else { return }
            self.accountTask = nil
            self.account = nil
            if authenticated {
                self.showNativeTab()
                return
            }
            self.clearNativeLoading()
            if nickname != nil {
                controller.allowRetry(message)
                return
            }
            if case .auth(fillAccount: true) = controller.content {
                controller.allowRetry(message)
                return
            }
            self.showAuth(showLogin: true, fillAccount: true)
            if let web = self.web {
                web.loadViewIfNeeded()
                web.allowRetry(message)
            }
        }
    }

    private func showNativeTab() {
        let loading = nativeLoading
        nativeLoading = nil
        nativeLoadingTarget = nil
        invalidateRoute()
        account = nil
        registrationNickname = nil
        SuliJoyLagoonGateService.shared.setLagoonConsent(true)
        let tabs = SuliJoyAgentKeyBarController()
        window.rootViewController = tabs
        guard let loading else { return }

        // 保留真实的主 Tab 和原有导航层级，只在过渡期间把角色放在同一容器上方。
        window.layoutIfNeeded()
        guard let tabView = tabs.viewIfLoaded, let container = tabView.superview else {
            loading.stop()
            loading.removeFromSuperview()
            return
        }
        nativeLoading = loading
        nativeLoadingTarget = tabView
        loading.cover(in: container)
        loading.reveal(tabView, in: container) { [weak self] in
            self?.clearNativeLoading()
        }
    }

    private func clearNativeLoading() {
        nativeLoading?.stop()
        nativeLoading?.removeFromSuperview()
        nativeLoading = nil
        nativeLoadingTarget?.transform = .identity
        nativeLoadingTarget?.isUserInteractionEnabled = true
        nativeLoadingTarget = nil
    }

    private func prepareChannel(_ destination: SuliJoyStartupDestination, controller: SuliJoyStartupWebController) {
        guard foreground, channelTask == nil, web === controller else { return }
        if let channel {
            channel.start()
            return
        }
        guard destination.hasConnectionConfiguration || initialConnection != nil else { return }
        let route = generation
        let attempt = UUID()
        channelAttempt = attempt
        channelTask = Task { [weak self, weak controller] in
            guard let self, let controller else { return }
            defer {
                if self.channelAttempt == attempt {
                    self.channelTask = nil
                    self.channelAttempt = nil
                    self.publishBusinessState()
                }
            }
            // B 只使用入口交付的授权，连接失败不回调启动接口。
            let resolved: SuliJoyBusinessConnection?
            if let initial = self.initialConnection {
                guard initial.expires.map({ $0 > Date() }) ?? true else { return }
                resolved = initial
            } else {
                resolved = try? await SuliJoyBusinessConnection.resolve(destination, session: self.session)
            }
            guard let config = resolved, self.generation == route, self.web === controller, controller.page == .web,
                  self.foreground, !Task.isCancelled else { return }
            self.channel = SuliJoyBusinessChannel(
                connection: config, session: self.session,
                onState: { [weak self] _ in
                    self?.publishBusinessState()
                    self?.drainMessages()
                },
                onMessage: { [weak self] body, timestamp in
                    self?.receiveBusiness(body, viaSocket: true, timestamp: timestamp)
                }
            )
            self.initialConnection = nil
            self.channel?.start()
        }
    }

    private func publishBusinessState() {
        guard let web, web.ready, web.page == .web else { return }
        web.businessMediaAuthorized = foreground && channel != nil && web.businessDocumentID != nil
        guard let channel else {
            let resolving = channelTask != nil
            web.post(["event": "sulijoyBusinessState", "version": 1, "business": resolving,
                      "subscribed": false, "purchaseEnabled": false, "reason": resolving ? "subscribing" : "notBusiness"])
            return
        }
        // 业务页面和频道配置就绪即可请求通知，内购仍等待订阅确认。
        if foreground, web.businessDocumentID != nil { requestPush() }
        let ready = channel.subscribed && web.businessMediaAuthorized
        web.post([
            "event": "sulijoyBusinessState",
            "version": 1,
            "business": true,
            "subscribed": ready,
            "purchaseEnabled": ready && purchases.canPurchase,
            "reason": ready ? (purchases.canPurchase ? "ready" : "paymentUnavailable") : (foreground ? "subscribing" : "background")
        ])
        if ready, let documentID = web.businessDocumentID {
            account = nil
            registrationNickname = nil
            purchases.attach(channel: channel.channel, scopeID: businessProfileID(), documentID: documentID) { [weak web] in
                web?.deliverPurchaseResult($0, forDocument: documentID)
            }
        }
    }

    private func requestPush() {
        guard !pushRequested, UIApplication.shared.applicationState == .active else { return }
        pushRequested = true
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            guard granted else { return }
            Task { @MainActor in UIApplication.shared.registerForRemoteNotifications() }
        }
    }

    private func drainMessages() {
        guard let web, web.ready, web.page == .web, foreground, channel?.subscribed == true else { return }
        let messages = pendingMessages
        pendingMessages.removeAll()
        for message in messages {
            guard self.web === web else { return }
            receiveBusiness(message.body, viaSocket: true, timestamp: message.timestamp)
        }
    }

    private func receiveBusiness(_ body: [String: Any], viaSocket: Bool, timestamp: Int?) {
        guard let web, web.page == .web, foreground else { return }
        var action = SuliJoyStartupJSON.text(body["acceptLagoonControl"], limit: 64)
        if viaSocket, action == nil, SuliJoyStartupJSON.integer(body["roomPushMsgType"]) == 2 {
            action = "linkSuccessMessage"
        }
        if !viaSocket, action == nil, body["action"] as? String == "logout" {
            action = "logout"
        }
        if !viaSocket, web.ready, action == "logout" {
            showLoginAfterLogout()
            return
        }
        guard web.ready, let documentID = web.businessDocumentID else {
            // 换文档期间保留普通消息，过期页面上的支付请求不在新页面重放。
            if viaSocket, action != "pay" {
                pendingMessages = Array((pendingMessages + [(body, timestamp)]).suffix(64))
            }
            return
        }
        let data = SuliJoyStartupJSON.object(body["data"])
        if action == "pay" {
            let product = SuliJoyStartupJSON.text(data?["tuneLagoonRuleSheet"], limit: 255)
            let order = SuliJoyStartupJSON.text(data?["lagoonRuleSheet"], limit: 512)
            func reply(_ status: String, _ reason: String) {
                let result = SuliJoyBusinessPurchase.result(order: order ?? "", product: product ?? "", status: status, reason: reason)
                web.deliverPurchaseResult(result, forDocument: documentID, showFailure: true)
            }
            guard let product, let order else {
                reply("failed", "invalidPurchaseRequest")
                return
            }
            guard let channel, channel.subscribed else {
                reply("failed", "purchaseNotReady")
                return
            }
            if viaSocket {
                let now = Date().timeIntervalSince1970 * 1000
                guard let timestamp, abs(now - Double(timestamp)) <= 120_000 else {
                    reply("failed", "purchaseExpired")
                    return
                }
            }
            guard purchaseTask == nil else {
                reply("pending", "purchaseInProgress")
                return
            }
            let route = generation
            web.beginPurchaseFeedback(order: order, forDocument: documentID)
            purchaseTask = Task { [weak self, weak web] in
                guard let self else { return }
                await self.purchases.purchase(productID: product, orderCode: order, channel: channel.channel, documentID: documentID) { progress in
                    web?.showPurchaseProgress(progress, order: order, forDocument: documentID)
                }
                guard self.generation == route else { return }
                web?.finishPurchaseFeedback(order: order, forDocument: documentID)
                self.purchaseTask = nil
            }
            return
        }
        guard let channel, channel.subscribed else { return }
        switch action {
        case "logout":
            showLoginAfterLogout()
        case "openBrowser":
            web.openBusinessLink(data?["reefHeadingGlyph"]) { [weak web] opened in
                web?.post(["event": "nativeOpenState", "state": opened ? "success" : "failed", "source": "native"],
                          forDocument: documentID)
            }
        case "linkSuccessMessage":
            // 网页消息可以确认当前地址。更换页面只能由已订阅的服务端消息发起。
            guard let url = SuliJoyStartupJSON.https(body["url"] ?? data?["url"] ?? data?["reefHeadingGlyph"]) else { return }
            if url == (web.webView.url ?? web.address) {
                web.post(body, forDocument: documentID)
                return
            }
            guard viaSocket, let destination,
                  let next = try? destination.redirected(to: url) else { return }
            let snapshot = web.webView.snapshotView(afterScreenUpdates: false)
            showRemote(next, connection: channel.connection, requiresNativeAccount: requiresNativeAccount,
                       loading: SuliJoyLookLoadingView(snapshot: snapshot))
        default:
            if viaSocket { web.post(body) }
        }
    }
}
