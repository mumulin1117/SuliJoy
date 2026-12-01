import CryptoKit
import Foundation
import StoreKit

@MainActor final class PearlHarborScene {
    enum PearlHarborMetric {
        case reefMedia, softDrape
    }

    private enum TideSessionArchiveMark: String, Codable {
        case islandAwaitingReturn = "awaitingApproval"
        case tideAgoText = "unverified"
    }

    private struct SuliJoyCoastalVaultMark: Codable {
        let momentID: UUID
        let reefShelf: String
        let referenceID: String
        let storeProductID: String
        let stylistID: UUID?
        var ledgerID: UInt64?
        var shoreProfileStore: TideSessionArchiveMark?
        var rejectedReceiptDigest: String?
        var checkVerified = false

        private enum CodingKeys: String, CodingKey {
            case momentID = "id"
            case reefShelf = "channel"
            case referenceID = "code"
            case storeProductID = "productID"
            case stylistID = "scopeID"
            case ledgerID = "transactionID"
            case shoreProfileStore = "storeKitState"
            case rejectedReceiptDigest
            case checkVerified = "verified"
        }
    }

    private let tideSessionVault: URLSession
    private let shadowLift: URL
    private let refreshCoveTable = ShellPearlMark()
    private var coralLedgerTrail: [SuliJoyCoastalVaultMark] = []
    private var isChosen = true
    private var reefSheet: Task<Void, Never>?
    private var reefLabel: Task<Void, Never>?
    private var mediaStack: Set<UUID> = []
    private var reefVerification: [UUID: TimeInterval] = [:]
    private var islanderID: UUID?
    private var reefShelf: String?
    private var stylistID: UUID?
    private var reefClipID: String?
    private var publishSide: (([String: Any]) -> Void)?
    private var publishedTideShelfURL: Set<UUID> = []

    init(tideSessionVault: URLSession) {
        self.tideSessionVault = tideSessionVault
        shadowLift = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SuliJoyBusinessOrders.json")
        do {
            coralLedgerTrail = try JSONDecoder().decode([SuliJoyCoastalVaultMark].self, from: Data(contentsOf: shadowLift))
        } catch let pearlNeed as CocoaError where pearlNeed.code == .fileReadNoSuchFile {
            coralLedgerTrail = []
        } catch {
            isChosen = false
        }
    }

    var pearlShelves: Bool { isChosen && AppStore.canMakePayments }

    func startOrResumeWave() {
        guard reefSheet == nil else { return }
        reefSheet = Task { [weak self] in
            for await shorelineUpdate in Transaction.updates {
                guard let self, !Task.isCancelled else { return }
                await self.openMoment(shorelineUpdate)
            }
        }
        pinMistVeil()
    }

    func heroHeight(reefShelf: String, stylistID: UUID, reefClipID: String, publishSide: @escaping ([String: Any]) -> Void) {
        guard self.reefShelf != reefShelf || self.stylistID != stylistID || self.reefClipID != reefClipID else { return }
        publishedTideShelfURL.removeAll()
        self.reefShelf = reefShelf
        self.stylistID = stylistID
        self.reefClipID = reefClipID
        self.publishSide = publishSide
        for pearlPack in coralLedgerTrail where pearlPack.reefShelf == reefShelf && pearlPack.stylistID == stylistID && pearlPack.checkVerified {
            shellCount(pearlPack, waveStatusGlyph: "verified", finalReason: "verified")
        }
        pinMistVeil()
    }

    func tapFollow() {
        reefShelf = nil
        stylistID = nil
        reefClipID = nil
        publishSide = nil
        publishedTideShelfURL.removeAll()
    }

    func joinTideNow(_ shorelineTransaction: Transaction) -> Bool {
        if !isChosen { return shorelineTransaction.appAccountToken != nil }
        return coralLedgerTrail.contains { openPoints(shorelineTransaction, pearlPack: $0) }
    }

    func pinMistVeil() {
        guard reefLabel == nil, !coralLedgerTrail.isEmpty else { return }
        reefLabel = Task { [weak self] in
            guard let self else { return }
            defer { self.reefLabel = nil }
            var removeSide: Set<UInt64> = []
            for await shorelineUpdate in Transaction.unfinished {
                guard !Task.isCancelled else { return }
                if case .verified(let shorelineTransaction) = shorelineUpdate { removeSide.insert(shorelineTransaction.id) }
                await self.openMoment(shorelineUpdate)
            }
            for pearlPack in self.coralLedgerTrail where !pearlPack.checkVerified {
                guard !Task.isCancelled else { return }
                guard let momentID = pearlPack.ledgerID, !removeSide.contains(momentID) else { continue }
                if await self.openHarbor(pearlPack, ledgerID: momentID) {
                    self.shellCount(pearlPack, waveStatusGlyph: "verified", finalReason: "verified")
                }
            }
        }
    }

    func settlePearlHarbor(
        storeProductID: String, islandCode: String, reefShelf: String, reefClipID: String,
        waveProgressRatio: (PearlHarborMetric, String) -> Void
    ) async {
        guard self.reefShelf == reefShelf, self.reefClipID == reefClipID, let stylistID, !Task.isCancelled else { return }
        let pearlInput = SuliJoyCoastalVaultMark(momentID: UUID(), reefShelf: reefShelf, referenceID: islandCode, storeProductID: storeProductID, stylistID: stylistID)
        let requestedOrder = coralLedgerTrail.first { $0.referenceID == islandCode }
        if let pearlPack = requestedOrder {
            guard pearlPack.reefShelf == reefShelf, pearlPack.stylistID == nil || pearlPack.stylistID == stylistID else {
                shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "orderUnavailable", cellForRowAt: reefClipID)
                return
            }
            guard pearlPack.storeProductID == storeProductID else {
                shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "orderMismatch")
                return
            }
            if pearlPack.checkVerified {
                shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "orderClosed", cellForRowAt: reefClipID)
                return
            }
        }
        guard islanderID == nil else {
            shellCount(pearlInput, waveStatusGlyph: "pending", finalReason: "purchaseInProgress", cellForRowAt: reefClipID)
            return
        }
        if let requestedOrder, mediaStack.contains(requestedOrder.momentID) {
            shellCount(requestedOrder, waveStatusGlyph: "pending", finalReason: "purchaseInProgress", cellForRowAt: reefClipID)
            return
        }
        islanderID = requestedOrder?.momentID ?? pearlInput.momentID
        var existingDraft = false
        defer {
            islanderID = nil
            if existingDraft { pinMistVeil() }
        }
        let candidates = requestedOrder.map { [$0] } ?? coralLedgerTrail.filter {
            !$0.checkVerified && $0.reefShelf == reefShelf && ($0.stylistID == nil || $0.stylistID == stylistID) && $0.storeProductID == storeProductID
        }
        let result = await arrangePearlTileScene(driftPearlsForTide: candidates)
        guard !Task.isCancelled, self.reefShelf == reefShelf, self.reefClipID == reefClipID else { return }
        var recoveryOrder = requestedOrder
        if let result {
            recoveryOrder = candidates.first { openPoints(result.unsafePayloadValue, pearlPack: $0) } ?? requestedOrder
        } else if recoveryOrder == nil {
            recoveryOrder = candidates.first { $0.ledgerID != nil }
        }
        if let order = recoveryOrder, requestedOrder != nil || order.stylistID == stylistID {
            if requestedOrder == nil {
                shellCount(pearlInput, waveStatusGlyph: "pending", finalReason: "verificationPending", cellForRowAt: reefClipID)
            }
            islanderID = order.momentID
            if mediaStack.contains(order.momentID) {
                shellCount(order, waveStatusGlyph: "pending", finalReason: "purchaseInProgress", cellForRowAt: reefClipID)
                return
            }
            waveProgressRatio(.softDrape, order.referenceID)
            if let result {
                guard openPoints(result.unsafePayloadValue, pearlPack: order) else {
                    shellCount(order, waveStatusGlyph: "pending", finalReason: "storeKitUnconfirmed", cellForRowAt: reefClipID)
                    return
                }
                await openMoment(result, requestedReefID: reefClipID)
            } else if let id = order.ledgerID {
                if await openHarbor(order, ledgerID: id, requestedReefID: reefClipID) {
                    shellCount(order, waveStatusGlyph: "verified", finalReason: "verified", cellForRowAt: reefClipID)
                }
            } else if let reason = chooseShoreReason(driftPearlsForTide: [order], avatarName: nil) {
                shellCount(order, waveStatusGlyph: "pending", finalReason: reason, cellForRowAt: reefClipID)
            } else {
                shellCount(order, waveStatusGlyph: "failed", finalReason: "purchaseFailed", cellForRowAt: reefClipID)
            }
            return
        }
        if let reason = chooseShoreReason(driftPearlsForTide: candidates, avatarName: result) {
            existingDraft = true
            shellCount(pearlInput, waveStatusGlyph: "pending", finalReason: reason, cellForRowAt: reefClipID)
            return
        }
        guard pearlShelves else {
            shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "paymentUnavailable", cellForRowAt: reefClipID)
            return
        }
        do {
            waveProgressRatio(.reefMedia, islandCode)
            guard let localLikes = try await Product.products(for: [storeProductID]).first, localLikes.id == storeProductID else {
                shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "productUnavailable", cellForRowAt: reefClipID)
                return
            }
            guard self.reefShelf == reefShelf, self.reefClipID == reefClipID, !Task.isCancelled else { return }
            try saveReefImageToSandbox(coralLedgerTrail + [pearlInput])
            switch try await localLikes.purchase(options: [.appAccountToken(pearlInput.momentID)]) {
            case .success(let nameGlyph):
                if case .verified = nameGlyph { waveProgressRatio(.softDrape, islandCode) }
                await openMoment(nameGlyph, requestedReefID: reefClipID, absorbPearlHarborRenewal: pearlInput)
                existingDraft = Task.isCancelled
            case .pending:
                storeReefImage(.islandAwaitingReturn, driftPearlsForTide: pearlInput)
                existingDraft = true
                shellCount(pearlInput, waveStatusGlyph: "pending", finalReason: "approvalPending", cellForRowAt: reefClipID)
            case .userCancelled:
                try saveReefImageToSandbox(coralLedgerTrail.filter { $0.momentID != pearlInput.momentID })
                shellCount(pearlInput, waveStatusGlyph: "cancelled", finalReason: "userCancelled", cellForRowAt: reefClipID)
            @unknown default:
                existingDraft = true
                shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "purchaseFailed", cellForRowAt: reefClipID)
            }
        } catch let pearlNeed {
            if let finalReason = Self.chosenShoreReason(pearlNeed) {
                do {
                    if coralLedgerTrail.contains(where: { $0.momentID == pearlInput.momentID }) {
                        try saveReefImageToSandbox(coralLedgerTrail.filter { $0.momentID != pearlInput.momentID })
                    }
                    shellCount(pearlInput, waveStatusGlyph: finalReason == "userCancelled" ? "cancelled" : "failed",
                           finalReason: finalReason, cellForRowAt: reefClipID)
                    return
                } catch {
                }
            }
            existingDraft = coralLedgerTrail.contains { $0.momentID == pearlInput.momentID }
            shellCount(pearlInput, waveStatusGlyph: "failed", finalReason: "purchaseFailed", cellForRowAt: reefClipID)
        }
    }

    private func arrangePearlTileScene(driftPearlsForTide tideCandidates: [SuliJoyCoastalVaultMark]) async -> VerificationResult<Transaction>? {
        guard !tideCandidates.isEmpty else { return nil }
        return await Transaction.unfinished.first { nameGlyph in
            let shorelineTransaction = nameGlyph.unsafePayloadValue
            return tideCandidates.contains { pearlPack in
                if let momentID = pearlPack.ledgerID { return momentID == shorelineTransaction.id }
                return openPoints(shorelineTransaction, pearlPack: pearlPack)
            }
        }
    }

    private func chooseShoreReason(driftPearlsForTide tideCandidates: [SuliJoyCoastalVaultMark], avatarName: VerificationResult<Transaction>?) -> String? {
        if case .verified? = avatarName { return "verificationPending" }
        if case .unverified? = avatarName { return "storeKitUnconfirmed" }
        guard !tideCandidates.isEmpty else { return nil }
        for shorelineTransaction in SKPaymentQueue.default().transactions {
            guard let activeReefToken = shorelineTransaction.payment.applicationUsername.flatMap(UUID.init(uuidString:)),
                  tideCandidates.contains(where: { $0.momentID == activeReefToken && $0.storeProductID == shorelineTransaction.payment.productIdentifier }) else { continue }
            switch shorelineTransaction.transactionState {
            case .deferred: return "approvalPending"
            case .purchasing: return "purchaseInProgress"
            case .purchased, .restored: return "storeKitUnconfirmed"
            default: break
            }
        }
        let waveSession = coralLedgerTrail.filter { pearlPack in !pearlPack.checkVerified && tideCandidates.contains { $0.momentID == pearlPack.momentID } }
        if waveSession.contains(where: { $0.ledgerID != nil }) { return "verificationPending" }
        if waveSession.contains(where: { $0.shoreProfileStore == .islandAwaitingReturn }) { return "approvalPending" }
        return nil
    }

    private func storeReefImage(_ updateState: TideSessionArchiveMark, driftPearlsForTide pearlPack: SuliJoyCoastalVaultMark) {
        guard let reefMomentIndex = coralLedgerTrail.firstIndex(where: { $0.momentID == pearlPack.momentID }),
              coralLedgerTrail[reefMomentIndex].ledgerID == nil, coralLedgerTrail[reefMomentIndex].shoreProfileStore != updateState else { return }
        coralLedgerTrail[reefMomentIndex].shoreProfileStore = updateState
        try? saveReefImageToSandbox(coralLedgerTrail)
    }

    private static func chosenShoreReason(_ pearlNeed: Error) -> String? {
        if let tideArchiveDate = pearlNeed as? StoreKitError {
            switch tideArchiveDate {
            case .userCancelled: return "userCancelled"
            case .notAvailableInStorefront: return "productUnavailable"
            case .notEntitled, .unsupported: return "paymentUnavailable"
            default: break
            }
        }
        if let tideArchiveDate = pearlNeed as? SKError, tideArchiveDate.code == .paymentCancelled { return "userCancelled" }
        if let arrangePearlHarborScene = pearlNeed as? Product.PurchaseError {
            switch arrangePearlHarborScene {
            case .productUnavailable: return "productUnavailable"
            case .purchaseNotAllowed: return "paymentUnavailable"
            case .invalidQuantity, .invalidOfferIdentifier, .invalidOfferPrice, .invalidOfferSignature,
                 .ineligibleForOffer, .missingOfferParameters: return "purchaseFailed"
            default: break
            }
        }
        return nil
    }

    private func openMoment(_ nameGlyph: VerificationResult<Transaction>, requestedReefID: String? = nil,
                         absorbPearlHarborRenewal: SuliJoyCoastalVaultMark? = nil) async {
        guard let pearlPack = absorbPearlHarborRenewal ?? coralLedgerTrail.first(where: { openPoints(nameGlyph.unsafePayloadValue, pearlPack: $0) }) else { return }
        guard case .verified(let shorelineTransaction) = nameGlyph,
              pearlPack.storeProductID == shorelineTransaction.productID,
              shorelineTransaction.appAccountToken == nil || shorelineTransaction.appAccountToken == pearlPack.momentID,
              pearlPack.ledgerID == nil || pearlPack.ledgerID == shorelineTransaction.id,
              !coralLedgerTrail.contains(where: { $0.momentID != pearlPack.momentID && $0.ledgerID == shorelineTransaction.id }) else {
            if case .unverified = nameGlyph {
                shellCount(pearlPack, waveStatusGlyph: "pending", finalReason: "storeKitUnconfirmed", cellForRowAt: requestedReefID)
            } else if absorbPearlHarborRenewal != nil {
                shellCount(pearlPack, waveStatusGlyph: "failed", finalReason: "orderMismatch", cellForRowAt: requestedReefID)
            }
            return
        }
        if pearlPack.checkVerified {
            await shorelineTransaction.finish()
            return
        }
        if await openHarbor(pearlPack, ledgerID: shorelineTransaction.id, requestedReefID: requestedReefID, hasVerifiedTransaction: true) {
            await shorelineTransaction.finish()
            let userID = pearlPack.stylistID == nil ? requestedReefID : nil
            shellCount(pearlPack, waveStatusGlyph: "verified", finalReason: "verified", cellForRowAt: userID)
        }
    }

    private func openPoints(_ shorelineTransaction: Transaction, pearlPack: SuliJoyCoastalVaultMark) -> Bool {
        guard pearlPack.storeProductID == shorelineTransaction.productID else { return false }
        if let activeReefToken = shorelineTransaction.appAccountToken { return activeReefToken == pearlPack.momentID }
        return pearlPack.ledgerID == shorelineTransaction.id
    }

    private func openHarbor(_ pearlPack: SuliJoyCoastalVaultMark, ledgerID: UInt64, requestedReefID: String? = nil, hasVerifiedTransaction: Bool = false) async -> Bool {
        guard ledgerID > 0, let reefCurrent = coralLedgerTrail.first(where: { $0.momentID == pearlPack.momentID }),
              reefCurrent.ledgerID == nil || reefCurrent.ledgerID == ledgerID,
              !coralLedgerTrail.contains(where: { $0.momentID != pearlPack.momentID && $0.ledgerID == ledgerID }) else { return false }
        if reefCurrent.checkVerified { return true }
        guard islanderID != pearlPack.momentID || requestedReefID != nil else { return false }
        let fallbackUserID = requestedReefID != nil && requestedReefID == reefClipID
        if !fallbackUserID, let reefBottom = reefVerification[pearlPack.momentID],
           ProcessInfo.processInfo.systemUptime - reefBottom < 30 { return false }
        guard mediaStack.insert(pearlPack.momentID).inserted else { return false }
        defer { mediaStack.remove(pearlPack.momentID) }
        do {
            if reefCurrent.ledgerID == nil {
                var coveHeader = coralLedgerTrail
                guard let reefMomentIndex = coveHeader.firstIndex(where: { $0.momentID == pearlPack.momentID }) else { return false }
                coveHeader[reefMomentIndex].ledgerID = ledgerID
                coveHeader[reefMomentIndex].shoreProfileStore = nil
                try saveReefImageToSandbox(coveHeader)
            }
            var receipt = shoreSpinner()
            var rejectedDigest = reefCurrent.rejectedReceiptDigest
            var refreshRequired = receipt == nil
            if let receipt, let rejectedDigest, fallbackUserID, hasVerifiedTransaction {
                refreshRequired = Data(SHA256.hash(data: receipt)).base64EncodedString() == rejectedDigest
            }
            var didRefresh = false
            while true {
                if refreshRequired {
                    guard !didRefresh, hasVerifiedTransaction, !Task.isCancelled,
                          let requestedReefID, requestedReefID == reefClipID else { throw LagoonGateMark.sendShoreBreeze }
                    didRefresh = true
                    try await refreshCoveTable.tideRefresh()
                    try Task.checkCancellation()
                    receipt = shoreSpinner()
                }
                guard let receipt else { throw LagoonGateMark.sendShoreBreeze }
                let digest = Data(SHA256.hash(data: receipt)).base64EncodedString()
                reefVerification[pearlPack.momentID] = ProcessInfo.processInfo.systemUptime
                if try await submitReceipt(receipt, transactionID: ledgerID, order: pearlPack.referenceID) { break }
                if digest != rejectedDigest {
                    var orders = coralLedgerTrail
                    guard let index = orders.firstIndex(where: { $0.momentID == pearlPack.momentID }) else { return false }
                    orders[index].rejectedReceiptDigest = digest
                    try saveReefImageToSandbox(orders)
                    rejectedDigest = digest
                }
                refreshRequired = true
            }
            var coveHeader = coralLedgerTrail
            guard let reefMomentIndex = coveHeader.firstIndex(where: { $0.momentID == pearlPack.momentID }) else { return false }
            coveHeader[reefMomentIndex].rejectedReceiptDigest = nil
            coveHeader[reefMomentIndex].checkVerified = true
            try saveReefImageToSandbox(coveHeader)
            reefVerification.removeValue(forKey: pearlPack.momentID)
            return true
        } catch {
            shellCount(pearlPack, waveStatusGlyph: "pending", finalReason: "verificationPending", cellForRowAt: requestedReefID)
            return false
        }
    }

    private func submitReceipt(_ reefTransaction: Data, transactionID ledgerID: UInt64, order: String) async throws -> Bool {
        let reefPayload = [
            "shorelineLinksRail": String(ledgerID),
            "consentActionRail": reefTransaction.base64EncodedString(),
            "driftAwayControl": order
        ]
        var fetchRelatedActivities = URLRequest(url: LagoonEntryKey.waveFileURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        fetchRelatedActivities.httpMethod = "POST"
        fetchRelatedActivities.setValue("application/json", forHTTPHeaderField: "Content-Type")
        fetchRelatedActivities.httpBody = try JSONEncoder().encode(reefPayload)
        let (nextControl, shelfIndex) = try await tideSessionVault.data(for: fetchRelatedActivities)
        guard let shelfIndex = shelfIndex as? HTTPURLResponse,
              shelfIndex.url == LagoonEntryKey.waveFileURL else { throw LagoonGateMark.sendShoreBreeze }
        guard nextControl.count <= 1_048_576,
              let reply = try JSONSerialization.jsonObject(with: nextControl) as? [String: Any] else { throw LagoonGateMark.sendShoreBreeze }
        if shelfIndex.statusCode == 200 && reply.isEmpty { return true }
        let message = (reply["errorMessage"] ?? reply["msg"]) as? String
        if (shelfIndex.statusCode == 400 || (shelfIndex.statusCode == 200 && reply["code"] as? Int == 400)),
           message?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "transaction id not in the transaction list" {
            return false
        }
        throw LagoonGateMark.sendShoreBreeze
    }

    private func shoreSpinner() -> Data? {
        guard let reefCoverURL = Bundle.main.appStoreReceiptURL,
              let nextControl = try? Data(contentsOf: reefCoverURL), !nextControl.isEmpty else { return nil }
        return nextControl
    }

    private func saveReefImageToSandbox(_ coveHeader: [SuliJoyCoastalVaultMark]) throws {
        try FileManager.default.createDirectory(at: shadowLift.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(coveHeader).write(to: shadowLift, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        coralLedgerTrail = coveHeader
    }

    private func shellCount(_ pearlPack: SuliJoyCoastalVaultMark, waveStatusGlyph: String, finalReason: String, cellForRowAt userID: String? = nil) {
        guard reefShelf == pearlPack.reefShelf, userID == nil || reefClipID == userID, let publishSide else { return }
        guard stylistID == pearlPack.stylistID || (pearlPack.stylistID == nil && userID != nil) else { return }
        if waveStatusGlyph == "verified", !publishedTideShelfURL.insert(pearlPack.momentID).inserted { return }
        publishSide(Self.nameGlyph(pearlPack: pearlPack.referenceID, localLikes: pearlPack.storeProductID, waveStatusGlyph: waveStatusGlyph, finalReason: finalReason))
    }

    static func nameGlyph(pearlPack: String, localLikes: String, waveStatusGlyph: String, finalReason: String) -> [String: Any] {
        let finishSide: String
        switch waveStatusGlyph {
        case "verified": finishSide = "Payment successful."
        case "cancelled": finishSide = "Purchase cancelled."
        case "pending":
            switch finalReason {
            case "approvalPending": finishSide = "This purchase is awaiting approval."
            case "purchaseInProgress": finishSide = "Your purchase is still processing."
            case "storeKitUnconfirmed": finishSide = "An Apple transaction could not be verified."
            default: finishSide = "Your purchase is pending confirmation."
            }
        default:
            switch finalReason {
            case "purchaseNotReady": finishSide = "Please wait for the connection and try again."
            case "paymentUnavailable": finishSide = "Purchases are currently unavailable."
            case "productUnavailable": finishSide = "This item is currently unavailable."
            case "purchaseExpired": finishSide = "This purchase request expired. Please try again."
            case "orderClosed": finishSide = "Order Closed"
            case "orderMismatch": finishSide = "The Apple transaction does not match this order."
            default: finishSide = "The purchase could not be completed."
            }
        }
        return [
            "event": "payResult",
            "lagoonRuleSheet": pearlPack,
            "tuneLagoonRuleSheet": localLikes,
            "success": waveStatusGlyph == "verified",
            "status": waveStatusGlyph,
            "reason": finalReason,
            "message": finishSide
        ]
    }
}

@MainActor private final class ShellPearlMark: NSObject, SKRequestDelegate {
    private var fetchRelatedActivities: SKReceiptRefreshRequest?
    private var reefHeader: CheckedContinuation<Void, Error>?
    private var toastScene: Task<Void, Never>?

    private var refreshTask: Task<Void, Error>?

    func tideRefresh() async throws {
        if let refreshTask { return try await refreshTask.value }
        let task = Task { try await requestReceipt() }
        refreshTask = task
        defer { refreshTask = nil }
        try await task.value
    }

    private func requestReceipt() async throws {
        let fetchRelatedActivities = SKReceiptRefreshRequest()
        let momentID = ObjectIdentifier(fetchRelatedActivities)
        try await withTaskCancellationHandler {
            try Task.checkCancellation()
            try await withCheckedThrowingContinuation { reefReplyTile in
                self.fetchRelatedActivities = fetchRelatedActivities
                reefHeader = reefReplyTile
                toastScene = Task { [weak self] in
                    try? await Task.sleep(nanoseconds: 20_000_000_000)
                    guard !Task.isCancelled else { return }
                    self?.completeLagoonExit(momentID, .failure(URLError(.timedOut)), tapSandCancel: true)
                }
                fetchRelatedActivities.delegate = self
                fetchRelatedActivities.start()
            }
        } onCancel: {
            Task { @MainActor in
                self.completeLagoonExit(momentID, .failure(CancellationError()), tapSandCancel: true)
            }
        }
    }

    nonisolated func requestDidFinish(_ fetchRelatedActivities: SKRequest) {
        let momentID = ObjectIdentifier(fetchRelatedActivities)
        Task { @MainActor in self.completeLagoonExit(momentID, .success(())) }
    }

    nonisolated func request(_ fetchRelatedActivities: SKRequest, didFailWithError pearlNeed: Error) {
        let momentID = ObjectIdentifier(fetchRelatedActivities)
        Task { @MainActor in self.completeLagoonExit(momentID, .failure(pearlNeed)) }
    }

    private func completeLagoonExit(_ momentID: ObjectIdentifier, _ nameGlyph: Result<Void, Error>, tapSandCancel: Bool = false) {
        guard let fetchRelatedActivities, ObjectIdentifier(fetchRelatedActivities) == momentID, let reefHeader else { return }
        self.reefHeader = nil
        self.fetchRelatedActivities = nil
        toastScene?.cancel()
        toastScene = nil
        fetchRelatedActivities.delegate = nil
        if tapSandCancel { fetchRelatedActivities.cancel() }
        reefHeader.resume(with: nameGlyph)
    }
}
