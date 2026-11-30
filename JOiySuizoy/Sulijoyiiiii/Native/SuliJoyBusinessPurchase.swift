import Foundation
import StoreKit

@MainActor final class SuliJoyBusinessPurchase {
    enum Progress {
        case preparing, confirming
    }

    private enum StoreKitState: String, Codable {
        case awaitingApproval
        case unverified // 兼容旧版订单存档。
    }

    private struct Order: Codable {
        let id: UUID
        let channel: String
        let code: String
        let productID: String
        let scopeID: UUID?
        var transactionID: UInt64?
        var storeKitState: StoreKitState?
        var verified = false
    }

    private let session: URLSession
    private let archive: URL
    private let receiptRefresh = SuliJoyReceiptRefresh()
    private var orders: [Order] = []
    private var isAvailable = true
    private var watcher: Task<Void, Never>?
    private var recovery: Task<Void, Never>?
    private var checking: Set<UUID> = []
    private var verificationAttempts: [UUID: TimeInterval] = [:]
    private var rejectedReceipts: Set<UUID> = []
    private var purchasingOrderID: UUID?
    private var channel: String?
    private var scopeID: UUID?
    private var documentID: String?
    private var publish: (([String: Any]) -> Void)?
    private var publishedVerified: Set<UUID> = []

    init(session: URLSession) {
        self.session = session
        archive = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SuliJoyBusinessOrders.json")
        do {
            orders = try JSONDecoder().decode([Order].self, from: Data(contentsOf: archive))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            orders = []
        } catch {
            isAvailable = false
            #if DEBUG
            print("[SuliJoy][验单] 订单存档读取失败：\(error.localizedDescription)")
            #endif
        }
    }

    var canPurchase: Bool { isAvailable && AppStore.canMakePayments }

    func start() {
        guard watcher == nil else { return }
        #if DEBUG
        let pending = orders.filter { !$0.verified }
        let bound = pending.filter { $0.transactionID != nil }.count
        print("[SuliJoy][验单] 启动补单：已绑定交易 \(bound) 笔，未绑定 \(pending.count - bound) 笔，已验单 \(orders.count - pending.count) 笔")
        #endif
        watcher = Task { [weak self] in
            for await update in Transaction.updates {
                guard let self, !Task.isCancelled else { return }
                await self.process(update)
            }
        }
        recover()
    }

    func attach(channel: String, scopeID: UUID, documentID: String, publish: @escaping ([String: Any]) -> Void) {
        guard self.channel != channel || self.scopeID != scopeID || self.documentID != documentID else { return }
        publishedVerified.removeAll()
        self.channel = channel
        self.scopeID = scopeID
        self.documentID = documentID
        self.publish = publish
        for order in orders where order.channel == channel && order.scopeID == scopeID && order.verified {
            notify(order, status: "verified", reason: "verified")
        }
        recover()
    }

    func detach() {
        channel = nil
        scopeID = nil
        documentID = nil
        publish = nil
        publishedVerified.removeAll()
    }

    func owns(_ transaction: Transaction) -> Bool {
        if !isAvailable { return transaction.appAccountToken != nil }
        return orders.contains { matches(transaction, order: $0) }
    }

    func recover() {
        guard recovery == nil, !orders.isEmpty else { return }
        recovery = Task { [weak self] in
            guard let self else { return }
            defer { self.recovery = nil }
            var observed: Set<UInt64> = []
            for await update in Transaction.unfinished {
                guard !Task.isCancelled else { return }
                if case .verified(let transaction) = update { observed.insert(transaction.id) }
                await self.process(update)
            }
            for order in self.orders where !order.verified {
                guard !Task.isCancelled else { return }
                guard let id = order.transactionID, !observed.contains(id) else { continue }
                // 只补验此前由 StoreKit 验证并绑定的交易 ID。
                if await self.verify(order, transactionID: id) {
                    self.notify(order, status: "verified", reason: "verified")
                }
            }
        }
    }

    func purchase(
        productID: String, orderCode: String, channel: String, documentID: String,
        progress: (Progress) -> Void
    ) async {
        guard self.channel == channel, self.documentID == documentID, let scopeID, !Task.isCancelled else { return }
        let newOrder = Order(id: UUID(), channel: channel, code: orderCode, productID: productID, scopeID: scopeID)
        if let order = orders.first(where: { $0.code == orderCode }) {
            guard order.channel == channel, order.scopeID == nil || order.scopeID == scopeID else {
                notify(newOrder, status: "failed", reason: "orderUnavailable", forDocument: documentID)
                return
            }
            guard order.productID == productID else {
                notify(newOrder, status: "failed", reason: "orderMismatch")
                return
            }
            if order.verified {
                notify(newOrder, status: "failed", reason: "orderClosed", forDocument: documentID)
                return
            }
            guard purchasingOrderID == nil, !checking.contains(order.id) else {
                notify(order, status: "pending", reason: "purchaseInProgress", forDocument: documentID)
                return
            }
            purchasingOrderID = order.id
            defer { purchasingOrderID = nil }
            // 用户再次提交同一订单时，只恢复既有交易，避免再次扣款。
            let unfinished = await unfinishedTransaction(for: [order])
            guard !Task.isCancelled, self.channel == channel, self.documentID == documentID else { return }
            if case .verified(let transaction)? = unfinished {
                if matches(transaction, order: order) {
                    progress(.confirming)
                    await process(.verified(transaction), requestedDocumentID: documentID)
                } else {
                    // 已绑定的交易明确不匹配时，保留待处理状态。
                    notify(order, status: "pending", reason: "verificationPending", forDocument: documentID)
                }
                return
            }
            if let id = order.transactionID {
                progress(.confirming)
                if await verify(order, transactionID: id, requestedDocumentID: documentID) {
                    notify(order, status: "verified", reason: "verified", forDocument: documentID)
                }
            } else if let reason = pendingReason(for: [order], unfinished: unfinished) {
                notify(order, status: "pending", reason: reason, forDocument: documentID)
            } else {
                notify(order, status: "failed", reason: "purchaseFailed", forDocument: documentID)
            }
            return
        }
        guard purchasingOrderID == nil else {
            notify(newOrder, status: "pending", reason: "purchaseInProgress", forDocument: documentID)
            return
        }
        guard canPurchase else {
            notify(newOrder, status: "failed", reason: "paymentUnavailable", forDocument: documentID)
            return
        }
        purchasingOrderID = newOrder.id
        var needsRecovery = false
        defer {
            purchasingOrderID = nil
            if needsRecovery { recover() }
        }
        let previousOrders = orders.filter {
            !$0.verified && $0.channel == channel && ($0.scopeID == nil || $0.scopeID == scopeID) && $0.productID == productID
        }
        let unfinished = await unfinishedTransaction(for: previousOrders)
        guard self.channel == channel, self.documentID == documentID, !Task.isCancelled else { return }
        if let reason = pendingReason(for: previousOrders, unfinished: unfinished) {
            needsRecovery = true
            notify(newOrder, status: "pending", reason: reason, forDocument: documentID)
            return
        }
        do {
            progress(.preparing)
            guard let product = try await Product.products(for: [productID]).first, product.id == productID else {
                notify(newOrder, status: "failed", reason: "productUnavailable", forDocument: documentID)
                return
            }
            guard self.channel == channel, self.documentID == documentID, !Task.isCancelled else { return }
            try save(orders + [newOrder])
            switch try await product.purchase(options: [.appAccountToken(newOrder.id)]) {
            case .success(let result):
                if case .verified = result { progress(.confirming) }
                await process(result, requestedDocumentID: documentID, initiatedOrder: newOrder)
                needsRecovery = Task.isCancelled
            case .pending:
                setStoreKitState(.awaitingApproval, for: newOrder)
                needsRecovery = true
                notify(newOrder, status: "pending", reason: "approvalPending", forDocument: documentID)
            case .userCancelled:
                try save(orders.filter { $0.id != newOrder.id })
                notify(newOrder, status: "cancelled", reason: "userCancelled", forDocument: documentID)
            @unknown default:
                needsRecovery = true
                notify(newOrder, status: "failed", reason: "purchaseFailed", forDocument: documentID)
            }
        } catch {
            if let reason = Self.terminalReason(error) {
                do {
                    if orders.contains(where: { $0.id == newOrder.id }) {
                        try save(orders.filter { $0.id != newOrder.id })
                    }
                    notify(newOrder, status: reason == "userCancelled" ? "cancelled" : "failed",
                           reason: reason, forDocument: documentID)
                    return
                } catch {
                    // 磁盘写入失败时继续保留原订单，避免产生重复扣款。
                }
            }
            needsRecovery = orders.contains { $0.id == newOrder.id }
            notify(newOrder, status: "failed", reason: "purchaseFailed", forDocument: documentID)
        }
    }

    private func unfinishedTransaction(for candidates: [Order]) async -> VerificationResult<Transaction>? {
        guard !candidates.isEmpty else { return nil }
        // 这里只找关联的订单，能否验单仍以 StoreKit 的验证结果为准。
        return await Transaction.unfinished.first { result in
            let transaction = result.unsafePayloadValue
            return candidates.contains { order in
                if let id = order.transactionID { return id == transaction.id }
                return matches(transaction, order: order)
            }
        }
    }

    private func pendingReason(for candidates: [Order], unfinished: VerificationResult<Transaction>?) -> String? {
        if case .verified? = unfinished { return "verificationPending" }
        if case .unverified? = unfinished { return "storeKitUnconfirmed" }
        guard !candidates.isEmpty else { return nil }
        // 兼容旧版存档中没有记录 Apple 审批状态的订单。
        for transaction in SKPaymentQueue.default().transactions {
            guard let token = transaction.payment.applicationUsername.flatMap(UUID.init(uuidString:)),
                  candidates.contains(where: { $0.id == token && $0.productID == transaction.payment.productIdentifier }) else { continue }
            switch transaction.transactionState {
            case .deferred: return "approvalPending"
            case .purchasing: return "purchaseInProgress"
            case .purchased, .restored: return "storeKitUnconfirmed"
            default: break
            }
        }
        // 异步读取 StoreKit 时，观察器可能已更新过订单，使用最新存档状态。
        let outstanding = orders.filter { order in !order.verified && candidates.contains { $0.id == order.id } }
        if outstanding.contains(where: { $0.transactionID != nil }) { return "verificationPending" }
        if outstanding.contains(where: { $0.storeKitState == .awaitingApproval }) { return "approvalPending" }
        return nil
    }

    private func setStoreKitState(_ state: StoreKitState, for order: Order) {
        guard let index = orders.firstIndex(where: { $0.id == order.id }),
              orders[index].transactionID == nil, orders[index].storeKitState != state else { return }
        // 即使暂时写盘失败，本次运行也要保留 Apple 已返回的状态。
        orders[index].storeKitState = state
        try? save(orders)
    }

    private static func terminalReason(_ error: Error) -> String? {
        if let storeError = error as? StoreKitError {
            switch storeError {
            case .userCancelled: return "userCancelled"
            case .notAvailableInStorefront: return "productUnavailable"
            case .notEntitled, .unsupported: return "paymentUnavailable"
            default: break
            }
        }
        if let storeError = error as? SKError, storeError.code == .paymentCancelled { return "userCancelled" }
        if let purchaseError = error as? Product.PurchaseError {
            switch purchaseError {
            case .productUnavailable: return "productUnavailable"
            case .purchaseNotAllowed: return "paymentUnavailable"
            case .invalidQuantity, .invalidOfferIdentifier, .invalidOfferPrice, .invalidOfferSignature,
                 .ineligibleForOffer, .missingOfferParameters: return "purchaseFailed"
            default: break
            }
        }
        return nil
    }

    private func process(_ result: VerificationResult<Transaction>, requestedDocumentID: String? = nil,
                         initiatedOrder: Order? = nil) async {
        // 直接调用可以识别自己的购买结果，重启恢复仍要求已绑定的交易 ID 或订单 token。
        guard let order = initiatedOrder ?? orders.first(where: { matches(result.unsafePayloadValue, order: $0) }) else { return }
        guard case .verified(let transaction) = result,
              order.productID == transaction.productID,
              transaction.appAccountToken == nil || transaction.appAccountToken == order.id,
              order.transactionID == nil || order.transactionID == transaction.id,
              !orders.contains(where: { $0.id != order.id && $0.transactionID == transaction.id }) else {
            if case .unverified = result {
                notify(order, status: "pending", reason: "storeKitUnconfirmed", forDocument: requestedDocumentID)
            } else if initiatedOrder != nil {
                notify(order, status: "failed", reason: "orderMismatch", forDocument: requestedDocumentID)
            }
            return
        }
        if order.verified {
            await transaction.finish()
            return
        }
        if await verify(order, transactionID: transaction.id, requestedDocumentID: requestedDocumentID) {
            await transaction.finish()
            let expectedID = order.scopeID == nil ? requestedDocumentID : nil
            notify(order, status: "verified", reason: "verified", forDocument: expectedID)
        }
    }

    private func matches(_ transaction: Transaction, order: Order) -> Bool {
        guard order.productID == transaction.productID else { return false }
        if let token = transaction.appAccountToken { return token == order.id }
        // 旧交易只有在本地已经绑定交易 ID 时才能通过该 ID 找回。
        return order.transactionID == transaction.id
    }

    private func verify(_ order: Order, transactionID: UInt64, requestedDocumentID: String? = nil) async -> Bool {
        guard transactionID > 0, let current = orders.first(where: { $0.id == order.id }),
              current.transactionID == nil || current.transactionID == transactionID,
              !orders.contains(where: { $0.id != order.id && $0.transactionID == transactionID }) else { return false }
        if current.verified { return true }
        // 购买调用优先处理自己的订单，后台补验仍可处理其他订单。
        guard purchasingOrderID != order.id || requestedDocumentID != nil else { return false }
        let userInitiated = requestedDocumentID != nil && requestedDocumentID == documentID
        if !userInitiated, let previous = verificationAttempts[order.id],
           ProcessInfo.processInfo.systemUptime - previous < 30 { return false }
        guard checking.insert(order.id).inserted else { return false }
        defer { checking.remove(order.id) }
        do {
            if current.transactionID == nil {
                var updated = orders
                guard let index = updated.firstIndex(where: { $0.id == order.id }) else { return false }
                updated[index].transactionID = transactionID
                updated[index].storeKitState = nil
                try save(updated)
            }
            var receipt = readReceipt()
            if userInitiated, receipt == nil || rejectedReceipts.contains(order.id) {
                // 收据刷新可能弹出 App Store 登录，仅在用户主动购买或重试订单时尝试。
                try await receiptRefresh.refresh()
                receipt = readReceipt()
            }
            guard let receipt else {
                #if DEBUG
                print("[SuliJoy][验单] 未发送：本地没有可读收据，交易 \(transactionID)，订单 \(order.code)")
                #endif
                throw SuliJoyStartupError.invalidResponse
            }
            let body = [
                "shorelineLinksRail": String(transactionID),
                "consentActionRail": receipt.base64EncodedString(),
                "driftAwayControl": order.code
            ]
            var request = URLRequest(url: SuliJoyStartupIdentity.receiptURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
            verificationAttempts[order.id] = ProcessInfo.processInfo.systemUptime
            #if DEBUG
            let source = userInitiated ? "主动购买或重试" : "自动补单"
            SuliJoyStartupJSON.debugLog("[验单] \(source) POST \(SuliJoyStartupIdentity.receiptURL.absoluteString) 收据 \(receipt.count) 字节，请求参数", body: body)
            #endif
            let (data, response) = try await session.data(for: request)
            #if DEBUG
            SuliJoyStartupJSON.logResponse("[验单] 交易 \(transactionID) 订单 \(order.code) 返回", response: response, data: data)
            #endif
            guard let response = response as? HTTPURLResponse,
                  response.url == SuliJoyStartupIdentity.receiptURL else { throw SuliJoyStartupError.invalidResponse }
            if response.statusCode == 400 { rejectedReceipts.insert(order.id) }
            // 后台首次入账和原订单重复验单均使用 200 加空对象确认。
            guard response.statusCode == 200, data.count <= 1_048_576,
                  let reply = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  reply.isEmpty else { throw SuliJoyStartupError.invalidResponse }
            var updated = orders
            guard let index = updated.firstIndex(where: { $0.id == order.id }) else { return false }
            updated[index].verified = true
            try save(updated)
            rejectedReceipts.remove(order.id)
            verificationAttempts.removeValue(forKey: order.id)
            return true
        } catch {
            #if DEBUG
            let failure = error as NSError
            print("[SuliJoy][验单] 本次未完成：交易 \(transactionID)，订单 \(order.code)，\(failure.domain) \(failure.code) \(failure.localizedDescription)")
            #endif
            // 验单失败保留对应订单和未完成交易，恢复时会再次验证。
            notify(order, status: "pending", reason: "verificationPending", forDocument: requestedDocumentID)
            return false
        }
    }

    private func readReceipt() -> Data? {
        guard let url = Bundle.main.appStoreReceiptURL,
              let data = try? Data(contentsOf: url), !data.isEmpty else { return nil }
        return data
    }

    private func save(_ updated: [Order]) throws {
        try FileManager.default.createDirectory(at: archive.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(updated).write(to: archive, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        orders = updated
    }

    private func notify(_ order: Order, status: String, reason: String, forDocument expectedID: String? = nil) {
        guard channel == order.channel, expectedID == nil || documentID == expectedID, let publish else { return }
        // 旧版订单可经同频道主动查询。后台完成时，只向原会话发布包含订单信息的结果。
        guard scopeID == order.scopeID || (order.scopeID == nil && expectedID != nil) else { return }
        if status == "verified", !publishedVerified.insert(order.id).inserted { return }
        publish(Self.result(order: order.code, product: order.productID, status: status, reason: reason))
    }

    static func result(order: String, product: String, status: String, reason: String) -> [String: Any] {
        let message: String
        switch status {
        case "verified": message = "Payment successful."
        case "cancelled": message = "Purchase cancelled."
        case "pending":
            switch reason {
            case "approvalPending": message = "This purchase is awaiting approval."
            case "purchaseInProgress": message = "Your purchase is still processing."
            case "storeKitUnconfirmed": message = "An Apple transaction could not be verified."
            default: message = "Your purchase is pending confirmation."
            }
        default:
            switch reason {
            case "purchaseNotReady": message = "Please wait for the connection and try again."
            case "paymentUnavailable": message = "Purchases are currently unavailable."
            case "productUnavailable": message = "This item is currently unavailable."
            case "purchaseExpired": message = "This purchase request expired. Please try again."
            case "orderClosed": message = "Order Closed"
            case "orderMismatch": message = "The Apple transaction does not match this order."
            default: message = "The purchase could not be completed."
            }
        }
        return [
            "event": "payResult",
            "lagoonRuleSheet": order,
            "tuneLagoonRuleSheet": product,
            "success": status == "verified",
            "status": status,
            "reason": reason,
            "message": message
        ]
    }
}

@MainActor private final class SuliJoyReceiptRefresh: NSObject, SKRequestDelegate {
    private var request: SKReceiptRefreshRequest?
    private var completion: CheckedContinuation<Void, Error>?
    private var timeout: Task<Void, Never>?

    func refresh() async throws {
        let request = SKReceiptRefreshRequest()
        let id = ObjectIdentifier(request)
        try await withTaskCancellationHandler {
            try Task.checkCancellation()
            try await withCheckedThrowingContinuation { continuation in
                self.request = request
                completion = continuation
                timeout = Task { [weak self] in
                    try? await Task.sleep(nanoseconds: 20_000_000_000)
                    guard !Task.isCancelled else { return }
                    self?.complete(id, .failure(URLError(.timedOut)), cancelRequest: true)
                }
                request.delegate = self
                request.start()
            }
        } onCancel: {
            Task { @MainActor in
                self.complete(id, .failure(CancellationError()), cancelRequest: true)
            }
        }
    }

    nonisolated func requestDidFinish(_ request: SKRequest) {
        let id = ObjectIdentifier(request)
        Task { @MainActor in self.complete(id, .success(())) }
    }

    nonisolated func request(_ request: SKRequest, didFailWithError error: Error) {
        let id = ObjectIdentifier(request)
        Task { @MainActor in self.complete(id, .failure(error)) }
    }

    private func complete(_ id: ObjectIdentifier, _ result: Result<Void, Error>, cancelRequest: Bool = false) {
        guard let request, ObjectIdentifier(request) == id, let completion else { return }
        self.completion = nil
        self.request = nil
        timeout?.cancel()
        timeout = nil
        request.delegate = nil
        if cancelRequest { request.cancel() }
        completion.resume(with: result)
    }
}
