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
    private var reefLabel: Task<Void, Never>?
    private var mediaStack: Set<UUID> = []
    private var reefVerification: [UUID: TimeInterval] = [:]
    private var isShorelineCurrentActive = false
    private var reefIdentifiers: Set<UUID> = []
    private var shorelineRenewalTask: Task<Void, Never>?
    private var islanderID: UUID?
    private var reefShelf: String?
    private var stylistID: UUID?
    private var reefClipID: String?
    private var publishSide: (([String: Any]) -> Void)?
    private var publishedTideShelfURL: Set<UUID> = []

    init(tideSessionVault: URLSession) {
        self.tideSessionVault = tideSessionVault
        shadowLift = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SxuxlxixJxoxyxBxuxsxixnxexsxsxOxrxdxexrxsx.xjxsxoxnx".suliJoyPalmUnfurled)
        do {
            coralLedgerTrail = try JSONDecoder().decode([SuliJoyCoastalVaultMark].self, from: Data(contentsOf: shadowLift))
        } catch let pearlNeed as CocoaError where pearlNeed.code == .fileReadNoSuchFile {
            coralLedgerTrail = []
        } catch {
            isChosen = false
        }
    }

    var pearlShelves: Bool { isChosen && SKPaymentQueue.canMakePayments() }

    func startOrResumeWave() {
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
            shellCount(pearlPack, waveStatusGlyph: "vxexrxixfxixexdx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixexdx".suliJoyPalmUnfurled)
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

    func joinTideNow(_ shorelineTransaction: SKPaymentTransaction) -> Bool {
        if !isChosen { return shorelineTransaction.payment.applicationUsername != nil }
        let momentID = shorelineTransaction.payment.applicationUsername.flatMap(UUID.init(uuidString:))
        let transactionID = shorelineTransaction.transactionIdentifier.flatMap(UInt64.init)
        return coralLedgerTrail.contains { pearlPack in
            pearlPack.momentID == momentID || (transactionID != nil && pearlPack.ledgerID == transactionID)
        }
    }

    func absorbPearlHarborRenewal(_ shorelineTransaction: SKPaymentTransaction) async {
        await openMoment(shorelineTransaction)
    }

    func activeReefClipCell() {
        isShorelineCurrentActive = true
        pinMistVeil()
        beginPearlHarborRenewalWatch()
    }

    func backgroundView() {
        isShorelineCurrentActive = false
        shorelineRenewalTask?.cancel()
        shorelineRenewalTask = nil
    }

    private func pinMistVeil(reefIdentifiers: Set<UUID>? = nil) {
        guard reefLabel == nil, !coralLedgerTrail.isEmpty else { return }
        reefLabel = Task { [weak self] in
            guard let self else { return }
            defer { self.reefLabel = nil }
            var removeSide: Set<UInt64> = []
            for shorelineTransaction in SKPaymentQueue.default().transactions {
                guard !Task.isCancelled else { return }
                guard let pearlPack = self.coralLedgerTrail.first(where: {
                    self.openPoints(shorelineTransaction, pearlPack: $0)
                }) else { continue }
                if let reefIdentifiers, !reefIdentifiers.contains(pearlPack.momentID) { continue }
                if shorelineTransaction.transactionState == .purchased || shorelineTransaction.transactionState == .restored,
                   let transactionID = shorelineTransaction.transactionIdentifier.flatMap(UInt64.init) {
                    removeSide.insert(transactionID)
                }
                await self.openMoment(shorelineTransaction)
            }
            for pearlPack in self.coralLedgerTrail where !pearlPack.checkVerified {
                guard !Task.isCancelled else { return }
                if let reefIdentifiers, !reefIdentifiers.contains(pearlPack.momentID) { continue }
                guard let momentID = pearlPack.ledgerID, !removeSide.contains(momentID) else { continue }
                if await self.openHarbor(pearlPack, ledgerID: momentID) {
                    self.shellCount(pearlPack, waveStatusGlyph: "vxexrxixfxixexdx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixexdx".suliJoyPalmUnfurled)
                }
            }
        }
    }

    private func beginPearlHarborRenewalWatch() {
        guard isShorelineCurrentActive, shorelineRenewalTask == nil, !reefIdentifiers.isEmpty else { return }
        shorelineRenewalTask = Task { [weak self] in
            for waveSeconds: UInt64 in [30, 60, 120] {
                try? await Task.sleep(nanoseconds: waveSeconds * 1_000_000_000)
                guard let self, !Task.isCancelled else { return }
                await self.reefLabel?.value
                guard !Task.isCancelled else { return }
                if self.reefIdentifiers.isEmpty { break }
                self.pinMistVeil(reefIdentifiers: self.reefIdentifiers)
                await self.reefLabel?.value
                guard !Task.isCancelled else { return }
                if self.reefIdentifiers.isEmpty { break }
            }
            self?.reefIdentifiers.removeAll()
            self?.shorelineRenewalTask = nil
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
                shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "oxrxdxexrxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                return
            }
            guard pearlPack.storeProductID == storeProductID else {
                shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "oxrxdxexrxMxixsxmxaxtxcxhx".suliJoyPalmUnfurled)
                return
            }
            if pearlPack.checkVerified {
                shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "oxrxdxexrxCxlxoxsxexdx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                return
            }
        }
        guard islanderID == nil else {
            shellCount(pearlInput, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
            return
        }
        if let requestedOrder, mediaStack.contains(requestedOrder.momentID) {
            shellCount(requestedOrder, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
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
        let result = arrangePearlTileScene(driftPearlsForTide: candidates)
        guard !Task.isCancelled, self.reefShelf == reefShelf, self.reefClipID == reefClipID else { return }
        var recoveryOrder = requestedOrder
        if let result {
            recoveryOrder = candidates.first { openPoints(result, pearlPack: $0) } ?? requestedOrder
        } else if recoveryOrder == nil {
            recoveryOrder = candidates.first { $0.ledgerID != nil }
        }
        if let order = recoveryOrder, requestedOrder != nil || order.stylistID == stylistID {
            if requestedOrder == nil {
                shellCount(pearlInput, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
            }
            islanderID = order.momentID
            if mediaStack.contains(order.momentID) {
                shellCount(order, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                return
            }
            if let result {
                guard openPoints(result, pearlPack: order) else {
                    shellCount(order, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "sxtxoxrxexKxixtxUxnxcxoxnxfxixrxmxexdx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                    return
                }
                if result.transactionState == .purchased || result.transactionState == .restored {
                    waveProgressRatio(.softDrape, order.referenceID)
                }
                await openMoment(result, requestedReefID: reefClipID)
            } else if let id = order.ledgerID {
                waveProgressRatio(.softDrape, order.referenceID)
                if await openHarbor(order, ledgerID: id, requestedReefID: reefClipID) {
                    shellCount(order, waveStatusGlyph: "vxexrxixfxixexdx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixexdx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                }
            } else if let reason = chooseShoreReason(driftPearlsForTide: [order], avatarName: nil) {
                shellCount(order, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: reason, cellForRowAt: reefClipID)
            } else {
                shellCount(order, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexFxaxixlxexdx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
            }
            return
        }
        if let reason = chooseShoreReason(driftPearlsForTide: candidates, avatarName: result) {
            existingDraft = true
            shellCount(pearlInput, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: reason, cellForRowAt: reefClipID)
            return
        }
        guard pearlShelves else {
            shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "pxaxyxmxexnxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
            return
        }
        do {
            waveProgressRatio(.reefMedia, islandCode)
            let reefShelves = try await SuliJoyPearlHarborBridge.fetchPearlHarborShelves([storeProductID])
            guard let localLikes = reefShelves.first(where: { $0.productIdentifier == storeProductID }) else {
                shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "pxrxoxdxuxcxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
                return
            }
            guard self.reefShelf == reefShelf, self.reefClipID == reefClipID, !Task.isCancelled else { return }
            try saveReefImageToSandbox(coralLedgerTrail + [pearlInput])
            guard let shorelineTransaction = await SuliJoyLagoonHarborService.shared.settlePearlHarbor(localLikes, momentID: pearlInput.momentID) else {
                existingDraft = true
                return
            }
            if shorelineTransaction.transactionState == .purchased || shorelineTransaction.transactionState == .restored {
                waveProgressRatio(.softDrape, islandCode)
            }
            await openMoment(shorelineTransaction, requestedReefID: reefClipID, absorbPearlHarborRenewal: pearlInput)
            existingDraft = Task.isCancelled
        } catch let pearlNeed {
            if let finalReason = Self.chosenShoreReason(pearlNeed) {
                do {
                    if coralLedgerTrail.contains(where: { $0.momentID == pearlInput.momentID }) {
                        try saveReefImageToSandbox(coralLedgerTrail.filter { $0.momentID != pearlInput.momentID })
                    }
                    shellCount(pearlInput, waveStatusGlyph: finalReason == "uxsxexrxCxaxnxcxexlxlxexdx".suliJoyPalmUnfurled ? "cxaxnxcxexlxlxexdx".suliJoyPalmUnfurled : "fxaxixlxexdx".suliJoyPalmUnfurled,
                           finalReason: finalReason, cellForRowAt: reefClipID)
                    return
                } catch {
                }
            }
            existingDraft = coralLedgerTrail.contains { $0.momentID == pearlInput.momentID }
            shellCount(pearlInput, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexFxaxixlxexdx".suliJoyPalmUnfurled, cellForRowAt: reefClipID)
        }
    }

    private func arrangePearlTileScene(driftPearlsForTide tideCandidates: [SuliJoyCoastalVaultMark]) -> SKPaymentTransaction? {
        guard !tideCandidates.isEmpty else { return nil }
        return SKPaymentQueue.default().transactions.first { shorelineTransaction in
            guard shorelineTransaction.transactionState != .failed else { return false }
            return tideCandidates.contains { openPoints(shorelineTransaction, pearlPack: $0) }
        }
    }

    private func chooseShoreReason(driftPearlsForTide tideCandidates: [SuliJoyCoastalVaultMark], avatarName: SKPaymentTransaction?) -> String? {
        if let avatarName {
            switch avatarName.transactionState {
            case .deferred: return "axpxpxrxoxvxaxlxPxexnxdxixnxgx".suliJoyPalmUnfurled
            case .purchasing: return "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled
            case .purchased, .restored: return "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled
            default: break
            }
        }
        let waveSession = coralLedgerTrail.filter { pearlPack in !pearlPack.checkVerified && tideCandidates.contains { $0.momentID == pearlPack.momentID } }
        if waveSession.contains(where: { $0.ledgerID != nil }) { return "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled }
        if waveSession.contains(where: { $0.shoreProfileStore == .islandAwaitingReturn }) { return "axpxpxrxoxvxaxlxPxexnxdxixnxgx".suliJoyPalmUnfurled }
        return nil
    }

    private func storeReefImage(_ updateState: TideSessionArchiveMark, driftPearlsForTide pearlPack: SuliJoyCoastalVaultMark) {
        guard let reefMomentIndex = coralLedgerTrail.firstIndex(where: { $0.momentID == pearlPack.momentID }),
              coralLedgerTrail[reefMomentIndex].ledgerID == nil, coralLedgerTrail[reefMomentIndex].shoreProfileStore != updateState else { return }
        coralLedgerTrail[reefMomentIndex].shoreProfileStore = updateState
        try? saveReefImageToSandbox(coralLedgerTrail)
    }

    private static func chosenShoreReason(_ pearlNeed: Error) -> String? {
        guard let tideArchiveDate = pearlNeed as? SKError else { return nil }
        switch tideArchiveDate.code {
        case .paymentCancelled: return "uxsxexrxCxaxnxcxexlxlxexdx".suliJoyPalmUnfurled
        case .storeProductNotAvailable: return "pxrxoxdxuxcxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled
        case .paymentNotAllowed, .clientInvalid: return "pxaxyxmxexnxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled
        case .paymentInvalid: return "pxuxrxcxhxaxsxexFxaxixlxexdx".suliJoyPalmUnfurled
        default: return nil
        }
    }

    private func openMoment(_ shorelineTransaction: SKPaymentTransaction, requestedReefID: String? = nil,
                    absorbPearlHarborRenewal: SuliJoyCoastalVaultMark? = nil) async {
        guard let pearlPack = absorbPearlHarborRenewal ?? coralLedgerTrail.first(where: {
            openPoints(shorelineTransaction, pearlPack: $0)
        }) else { return }
        guard openPoints(shorelineTransaction, pearlPack: pearlPack) else {
            if absorbPearlHarborRenewal != nil {
                shellCount(pearlPack, waveStatusGlyph: "fxaxixlxexdx".suliJoyPalmUnfurled, finalReason: "oxrxdxexrxMxixsxmxaxtxcxhx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
            }
            return
        }

        switch shorelineTransaction.transactionState {
        case .purchasing:
            if requestedReefID != nil {
                shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
            }
        case .deferred:
            guard !pearlPack.checkVerified else { return }
            storeReefImage(.islandAwaitingReturn, driftPearlsForTide: pearlPack)
            shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "axpxpxrxoxvxaxlxPxexnxdxixnxgx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
        case .failed:
            guard !pearlPack.checkVerified, pearlPack.ledgerID == nil,
                  SKPaymentQueue.default().transactions.contains(where: { $0 === shorelineTransaction }) else { return }
            do {
                try saveReefImageToSandbox(coralLedgerTrail.filter { $0.momentID != pearlPack.momentID })
                SKPaymentQueue.default().finishTransaction(shorelineTransaction)
                let finalReason = shorelineTransaction.error.flatMap(Self.chosenShoreReason) ?? "pxuxrxcxhxaxsxexFxaxixlxexdx".suliJoyPalmUnfurled
                shellCount(pearlPack, waveStatusGlyph: finalReason == "uxsxexrxCxaxnxcxexlxlxexdx".suliJoyPalmUnfurled ? "cxaxnxcxexlxlxexdx".suliJoyPalmUnfurled : "fxaxixlxexdx".suliJoyPalmUnfurled,
                           finalReason: finalReason, cellForRowAt: requestedReefID)
            } catch {
                shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
            }
        case .purchased, .restored:
            guard let ledgerID = shorelineTransaction.transactionIdentifier.flatMap(UInt64.init), ledgerID > 0 else {
                shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "sxtxoxrxexKxixtxUxnxcxoxnxfxixrxmxexdx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
                return
            }
            if !pearlPack.checkVerified {
                guard await openHarbor(pearlPack, ledgerID: ledgerID, requestedReefID: requestedReefID) else { return }
            }
            if SKPaymentQueue.default().transactions.contains(where: { $0 === shorelineTransaction }) {
                SKPaymentQueue.default().finishTransaction(shorelineTransaction)
            }
            if !pearlPack.checkVerified {
                let userID = pearlPack.stylistID == nil ? requestedReefID : nil
                shellCount(pearlPack, waveStatusGlyph: "vxexrxixfxixexdx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixexdx".suliJoyPalmUnfurled, cellForRowAt: userID)
            }
        @unknown default:
            shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "sxtxoxrxexKxixtxUxnxcxoxnxfxixrxmxexdx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
        }
    }

    private func openPoints(_ shorelineTransaction: SKPaymentTransaction, pearlPack: SuliJoyCoastalVaultMark) -> Bool {
        guard pearlPack.storeProductID == shorelineTransaction.payment.productIdentifier else { return false }
        let transactionID = shorelineTransaction.transactionIdentifier.flatMap(UInt64.init)
        if let ledgerID = pearlPack.ledgerID, let transactionID, ledgerID != transactionID { return false }
        if let activeReefToken = shorelineTransaction.payment.applicationUsername {
            return UUID(uuidString: activeReefToken) == pearlPack.momentID
        }
        guard let transactionID else { return false }
        return pearlPack.ledgerID == transactionID
    }

    private func openHarbor(_ pearlPack: SuliJoyCoastalVaultMark, ledgerID: UInt64, requestedReefID: String? = nil) async -> Bool {
        guard ledgerID > 0, let reefCurrent = coralLedgerTrail.first(where: { $0.momentID == pearlPack.momentID }),
              reefCurrent.ledgerID == nil || reefCurrent.ledgerID == ledgerID,
              !coralLedgerTrail.contains(where: { $0.momentID != pearlPack.momentID && $0.ledgerID == ledgerID }) else { return false }
        if reefCurrent.checkVerified { return true }
        guard islanderID != pearlPack.momentID || requestedReefID != nil else { return false }
        let isCurrentIslander = requestedReefID != nil && requestedReefID == reefClipID
        if !isCurrentIslander, let reefBottom = reefVerification[pearlPack.momentID],
           ProcessInfo.processInfo.systemUptime - reefBottom < 30 { return false }
        guard mediaStack.insert(pearlPack.momentID).inserted else { return false }
        defer { mediaStack.remove(pearlPack.momentID) }
        reefIdentifiers.remove(pearlPack.momentID)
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
            if let receipt, let rejectedDigest {
                refreshRequired = Data(SHA256.hash(data: receipt)).base64EncodedString() == rejectedDigest
            }
            var didRefresh = false
            while true {
                if refreshRequired {
                    reefIdentifiers.insert(pearlPack.momentID)
                    beginPearlHarborRenewalWatch()
                    guard !didRefresh, !Task.isCancelled, isCurrentIslander, requestedReefID == reefClipID else {
                        throw LagoonGateMark.sendShoreBreeze
                    }
                    didRefresh = true
                    try await refreshCoveTable.tideRefresh()
                    try Task.checkCancellation()
                    receipt = shoreSpinner()
                }
                guard let receipt else { throw LagoonGateMark.sendShoreBreeze }
                let digest = Data(SHA256.hash(data: receipt)).base64EncodedString()
                reefIdentifiers.remove(pearlPack.momentID)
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
        } catch let pearlNeed as URLError {
            switch pearlNeed.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost,
                 .dnsLookupFailed, .resourceUnavailable:
                reefIdentifiers.insert(pearlPack.momentID)
                beginPearlHarborRenewalWatch()
            default:
                break
            }
            let note = pearlNeed.code == .resourceUnavailable
                ? "Yxoxuxrx xoxrxdxexrx xixsx xsxaxvxexdx.x xPxaxyxmxexnxtx xvxexrxixfxixcxaxtxixoxnx xixsx xtxexmxpxoxrxaxrxixlxyx xuxnxaxvxaxixlxaxbxlxex.x xPxlxexaxsxex xtxrxyx xaxgxaxixnx xlxaxtxexrx.x".suliJoyPalmUnfurled
                : nil
            shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID, note: note)
            return false
        } catch {
            shellCount(pearlPack, waveStatusGlyph: "pxexnxdxixnxgx".suliJoyPalmUnfurled, finalReason: "vxexrxixfxixcxaxtxixoxnxPxexnxdxixnxgx".suliJoyPalmUnfurled, cellForRowAt: requestedReefID)
            return false
        }
    }

    private func submitReceipt(_ reefTransaction: Data, transactionID ledgerID: UInt64, order: String) async throws -> Bool {
        let reefPayload = [
            "sxhxoxrxexlxixnxexLxixnxkxsxRxaxixlx".suliJoyPalmUnfurled: String(ledgerID),
            "cxoxnxsxexnxtxAxcxtxixoxnxRxaxixlx".suliJoyPalmUnfurled: reefTransaction.base64EncodedString(),
            "dxrxixfxtxAxwxaxyxCxoxnxtxrxoxlx".suliJoyPalmUnfurled: order
        ]
        var fetchRelatedActivities = URLRequest(url: LagoonEntryKey.waveFileURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        fetchRelatedActivities.httpMethod = "POST"
        fetchRelatedActivities.setValue("application/json", forHTTPHeaderField: "Content-Type")
        fetchRelatedActivities.httpBody = try JSONEncoder().encode(reefPayload)
        let (nextControl, shelfIndex) = try await tideSessionVault.data(for: fetchRelatedActivities)
        guard let shelfIndex = shelfIndex as? HTTPURLResponse,
              shelfIndex.url == LagoonEntryKey.waveFileURL else { throw LagoonGateMark.sendShoreBreeze }
        if shelfIndex.statusCode == 400 { return false }
        if shelfIndex.statusCode == 503 { throw URLError(.resourceUnavailable) }
        guard nextControl.count <= 1_048_576,
              let reply = try JSONSerialization.jsonObject(with: nextControl) as? [String: Any] else { throw LagoonGateMark.sendShoreBreeze }
        if shelfIndex.statusCode == 200 && reply.isEmpty { return true }
        let message = (reply["exrxrxoxrxMxexsxsxaxgxex".suliJoyPalmUnfurled] ?? reply["mxsxgx".suliJoyPalmUnfurled]) as? String
        if shelfIndex.statusCode == 200, reply["cxoxdxex".suliJoyPalmUnfurled] as? Int == 400,
           message?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "txrxaxnxsxaxcxtxixoxnx xixdx xnxoxtx xixnx xtxhxex xtxrxaxnxsxaxcxtxixoxnx xlxixsxtx".suliJoyPalmUnfurled {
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

    private func shellCount(_ pearlPack: SuliJoyCoastalVaultMark, waveStatusGlyph: String, finalReason: String, cellForRowAt userID: String? = nil,
                            note: String? = nil) {
        guard reefShelf == pearlPack.reefShelf, userID == nil || reefClipID == userID, let publishSide else { return }
        guard stylistID == pearlPack.stylistID || (pearlPack.stylistID == nil && userID != nil) else { return }
        if waveStatusGlyph == "vxexrxixfxixexdx".suliJoyPalmUnfurled, !publishedTideShelfURL.insert(pearlPack.momentID).inserted { return }
        var harborResult = Self.nameGlyph(pearlPack: pearlPack.referenceID, localLikes: pearlPack.storeProductID, waveStatusGlyph: waveStatusGlyph, finalReason: finalReason)
        if let note { harborResult["mxexsxsxaxgxex".suliJoyPalmUnfurled] = note }
        publishSide(harborResult)
    }

    static func nameGlyph(pearlPack: String, localLikes: String, waveStatusGlyph: String, finalReason: String) -> [String: Any] {
        let finishSide: String
        switch waveStatusGlyph {
        case "vxexrxixfxixexdx".suliJoyPalmUnfurled: finishSide = "Pxaxyxmxexnxtx xsxuxcxcxexsxsxfxuxlx.x".suliJoyPalmUnfurled
        case "cxaxnxcxexlxlxexdx".suliJoyPalmUnfurled: finishSide = "Pxuxrxcxhxaxsxex xcxaxnxcxexlxlxexdx.x".suliJoyPalmUnfurled
        case "pxexnxdxixnxgx".suliJoyPalmUnfurled:
            switch finalReason {
            case "axpxpxrxoxvxaxlxPxexnxdxixnxgx".suliJoyPalmUnfurled: finishSide = "Txhxixsx xpxuxrxcxhxaxsxex xixsx xaxwxaxixtxixnxgx xaxpxpxrxoxvxaxlx.x".suliJoyPalmUnfurled
            case "pxuxrxcxhxaxsxexIxnxPxrxoxgxrxexsxsx".suliJoyPalmUnfurled: finishSide = "Yxoxuxrx xpxuxrxcxhxaxsxex xixsx xsxtxixlxlx xpxrxoxcxexsxsxixnxgx.x".suliJoyPalmUnfurled
            case "sxtxoxrxexKxixtxUxnxcxoxnxfxixrxmxexdx".suliJoyPalmUnfurled: finishSide = "Axnx xAxpxpxlxex xtxrxaxnxsxaxcxtxixoxnx xcxoxuxlxdx xnxoxtx xbxex xvxexrxixfxixexdx.x".suliJoyPalmUnfurled
            default: finishSide = "Yxoxuxrx xpxuxrxcxhxaxsxex xixsx xpxexnxdxixnxgx xcxoxnxfxixrxmxaxtxixoxnx.x".suliJoyPalmUnfurled
            }
        default:
            switch finalReason {
            case "pxuxrxcxhxaxsxexNxoxtxRxexaxdxyx".suliJoyPalmUnfurled: finishSide = "Pxlxexaxsxex xwxaxixtx xfxoxrx xtxhxex xcxoxnxnxexcxtxixoxnx xaxnxdx xtxrxyx xaxgxaxixnx.x".suliJoyPalmUnfurled
            case "pxaxyxmxexnxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled: finishSide = "Pxuxrxcxhxaxsxexsx xaxrxex xcxuxrxrxexnxtxlxyx xuxnxaxvxaxixlxaxbxlxex.x".suliJoyPalmUnfurled
            case "pxrxoxdxuxcxtxUxnxaxvxaxixlxaxbxlxex".suliJoyPalmUnfurled: finishSide = "Txhxixsx xixtxexmx xixsx xcxuxrxrxexnxtxlxyx xuxnxaxvxaxixlxaxbxlxex.x".suliJoyPalmUnfurled
            case "pxuxrxcxhxaxsxexExxxpxixrxexdx".suliJoyPalmUnfurled: finishSide = "Txhxixsx xpxuxrxcxhxaxsxex xrxexqxuxexsxtx xexxxpxixrxexdx.x xPxlxexaxsxex xtxrxyx xaxgxaxixnx.x".suliJoyPalmUnfurled
            case "oxrxdxexrxCxlxoxsxexdx".suliJoyPalmUnfurled: finishSide = "Oxrxdxexrx xCxlxoxsxexdx".suliJoyPalmUnfurled
            case "oxrxdxexrxMxixsxmxaxtxcxhx".suliJoyPalmUnfurled: finishSide = "Txhxex xAxpxpxlxex xtxrxaxnxsxaxcxtxixoxnx xdxoxexsx xnxoxtx xmxaxtxcxhx xtxhxixsx xoxrxdxexrx.x".suliJoyPalmUnfurled
            default: finishSide = "Txhxex xpxuxrxcxhxaxsxex xcxoxuxlxdx xnxoxtx xbxex xcxoxmxpxlxextxexdx.x".suliJoyPalmUnfurled
            }
        }
        return [
            "exvxexnxtx".suliJoyPalmUnfurled: "pxaxyxRxexsxuxlxtx".suliJoyPalmUnfurled,
            "lxaxgxoxoxnxRxuxlxexSxhxexextx".suliJoyPalmUnfurled: pearlPack,
            "txuxnxexLxaxgxoxoxnxRxuxlxexSxhxexextx".suliJoyPalmUnfurled: localLikes,
            "sxuxcxcxexsxsx".suliJoyPalmUnfurled: waveStatusGlyph == "vxexrxixfxixexdx".suliJoyPalmUnfurled,
            "sxtxaxtxuxsx".suliJoyPalmUnfurled: waveStatusGlyph,
            "rxexaxsxoxnx".suliJoyPalmUnfurled: finalReason,
            "mxexsxsxaxgxex".suliJoyPalmUnfurled: finishSide
        ]
    }
}

extension PearlHarborScene {
    @MainActor final class SuliJoyPearlHarborBridge: NSObject, SKProductsRequestDelegate {
        private let fetchRelatedActivities: SKProductsRequest
        private var reefHeader: CheckedContinuation<[SKProduct], Error>?
        private var toastScene: Task<Void, Never>?

        private init(_ reefIdentifiers: [String]) {
            fetchRelatedActivities = SKProductsRequest(productIdentifiers: Set(reefIdentifiers))
        }

        static func fetchPearlHarborShelves(_ reefIdentifiers: [String]) async throws -> [SKProduct] {
            guard !reefIdentifiers.isEmpty else { return [] }
            return try await SuliJoyPearlHarborBridge(reefIdentifiers).fetchPearlHarborShelves()
        }

        private func fetchPearlHarborShelves() async throws -> [SKProduct] {
            defer { fetchRelatedActivities.delegate = nil }
            return try await withTaskCancellationHandler {
                try Task.checkCancellation()
                return try await withCheckedThrowingContinuation { reefReplyTile in
                    reefHeader = reefReplyTile
                    toastScene = Task { [weak self] in
                        try? await Task.sleep(nanoseconds: 20_000_000_000)
                        guard !Task.isCancelled else { return }
                        self?.completeLagoonExit(.failure(URLError(.timedOut)), tapSandCancel: true)
                    }
                    fetchRelatedActivities.delegate = self
                    fetchRelatedActivities.start()
                }
            } onCancel: {
                Task { @MainActor in
                    self.completeLagoonExit(.failure(CancellationError()), tapSandCancel: true)
                }
            }
        }

        nonisolated func productsRequest(_: SKProductsRequest, didReceive nameGlyph: SKProductsResponse) {
            let reefShelves = nameGlyph.products
            Task { @MainActor in self.completeLagoonExit(.success(reefShelves)) }
        }

        nonisolated func request(_: SKRequest, didFailWithError pearlNeed: Error) {
            Task { @MainActor in self.completeLagoonExit(.failure(pearlNeed)) }
        }

        private func completeLagoonExit(_ nameGlyph: Result<[SKProduct], Error>, tapSandCancel: Bool = false) {
            guard let reefHeader else { return }
            self.reefHeader = nil
            toastScene?.cancel()
            toastScene = nil
            if tapSandCancel { fetchRelatedActivities.cancel() }
            reefHeader.resume(with: nameGlyph)
        }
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
