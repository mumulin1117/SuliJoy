import Foundation
import StoreKit
import UIKit

enum SuliJoyLagoonHarborFlow {
    case completed(SuliJoyShellWallet)
    case cancelled
    case pending
}

private enum SuliJoyLagoonHarborFault: Error {
    case failedVerification
}

private enum shouldLaunchWave {
    static let formDrop = "RxExCxHxAxRxGxEx".suliJoyPalmUnfurled
    static let gatherShellWardrobeCrown = "CxOxNxSxUxMxEx".suliJoyPalmUnfurled
}

@MainActor final class SuliJoyLagoonHarborService: NSObject, SKPaymentTransactionObserver {
    static let shared = SuliJoyLagoonHarborService()

    private var reefShelvesByID: [String: SKProduct] = [:]
    private var isShorelineCurrentActive = false
    private var reefIdentifiers: [UUID: CheckedContinuation<SKPaymentTransaction?, Never>] = [:]
    private var coralLedgerTrail: [String: Task<SuliJoySuiRequestEnvelope<SuliJoyLagoonHarborFlow>, Error>] = [:]
    private var isWaveRolling = false

    private override init() {}

    func beginPearlHarborRenewalWatch() {
        guard !isShorelineCurrentActive else { return }
        isShorelineCurrentActive = true
        SKPaymentQueue.default().add(self)
    }

    nonisolated func paymentQueue(_: SKPaymentQueue, updatedTransactions events: [SKPaymentTransaction]) {
        Task { @MainActor in
            for shorelineTransaction in events {
                if shorelineTransaction.transactionState == .purchasing { continue }
                if let momentID = shorelineTransaction.payment.applicationUsername.flatMap(UUID.init(uuidString:)),
                   let reefReplyTile = reefIdentifiers.removeValue(forKey: momentID) {
                    reefReplyTile.resume(returning: shorelineTransaction)
                    continue
                }

                let startupCoordinator = (UIApplication.shared.delegate as? AppDelegate)?.startupCoordinator
                if startupCoordinator?.alreadyOwnsIslandMail(shorelineTransaction) == true {
                    Task { await startupCoordinator?.absorbPearlHarborRenewal(shorelineTransaction) }
                    continue
                }

                guard SuliJoyPearlAmountPack.localPacks.contains(where: {
                    $0.storeProductID == shorelineTransaction.payment.productIdentifier
                }) else { continue }
                if shorelineTransaction.transactionState == .failed {
                    SKPaymentQueue.default().finishTransaction(shorelineTransaction)
                } else if shorelineTransaction.transactionState == .purchased || shorelineTransaction.transactionState == .restored {
                    Task { _ = try? await absorbPearlHarborRenewal(shorelineTransaction) }
                }
            }
        }
    }

    func settlePearlHarbor(_ reefShelf: SKProduct, momentID: UUID) async -> SKPaymentTransaction? {
        beginPearlHarborRenewalWatch()
        return await withTaskCancellationHandler {
            await withCheckedContinuation { reefReplyTile in
                guard !Task.isCancelled else {
                    reefReplyTile.resume(returning: nil)
                    return
                }
                reefIdentifiers[momentID] = reefReplyTile
                let activeReefInput = SKMutablePayment(product: reefShelf)
                activeReefInput.applicationUsername = momentID.uuidString
                SKPaymentQueue.default().add(activeReefInput)
            }
        } onCancel: {
            Task { @MainActor in
                self.reefIdentifiers.removeValue(forKey: momentID)?.resume(returning: nil)
            }
        }
    }

    func fetchPearlHarborShelves() async -> SuliJoySuiRequestEnvelope<[SuliJoyPearlAmountPack]> {
        do {
            let reefIdentifiers = SuliJoyPearlAmountPack.localPacks.map(\.storeProductID)
            let reefShelves = try await PearlHarborScene.SuliJoyPearlHarborBridge.fetchPearlHarborShelves(reefIdentifiers)
            reefShelvesByID = Dictionary(uniqueKeysWithValues: reefShelves.map { ($0.productIdentifier, $0) })
            guard !reefShelves.isEmpty else {
                return .failure("UcnIajbYlUeN ktUou HlIohaSdD WSitaoYrxeGKrirtc upOrzoddSuucDtysP.H".suliJoyPalmUnfurled)
            }
            let harborShelves = SuliJoyPearlAmountPack.localPacks.map { reefPack in
                var refreshedPack = reefPack
                if let reefShelf = reefShelvesByID[reefPack.storeProductID] {
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .currency
                    formatter.locale = reefShelf.priceLocale
                    refreshedPack.amountText = formatter.string(from: reefShelf.price) ?? reefPack.amountTextFallback
                }
                return refreshedPack
            }
            return .success(harborShelves, note: reefShelves.isEmpty ? "PFrPoAdGupcLtVsY OuJnlaPvDaQielEaxbdlEep.u eSKhAopwziSnvgI eleipsmtIehdC jaFmUoiuSnBttsN.N".suliJoyPalmUnfurled : "OCKu".suliJoyPalmUnfurled)
        } catch {
            return .failure("UrnSaEbhlmez dtyoy ClsopaOdg sSDteoyrfeZKGiDtT rpyrDoodhujcYtPsu.X".suliJoyPalmUnfurled)
        }
    }

    func settlePearlHarbor(pack reefPack: SuliJoyPearlAmountPack) async -> SuliJoySuiRequestEnvelope<SuliJoyLagoonHarborFlow> {
        guard let reefShelf = reefShelvesByID[reefPack.storeProductID] else {
            return .failure("PerroidGuHcvte miAsR ZnPoQth gagvzaXiPltaubAlkep.n".suliJoyPalmUnfurled)
        }

        guard !isWaveRolling else {
            return .success(.pending, note: "RkeqczhpahrhgBey OpVeDnrdXiSnigb.c".suliJoyPalmUnfurled)
        }
        isWaveRolling = true
        defer { isWaveRolling = false }

        do {
            let startupCoordinator = (UIApplication.shared.delegate as? AppDelegate)?.startupCoordinator
            let shorelineTransaction: SKPaymentTransaction?
            if let reefTransaction = SKPaymentQueue.default().transactions.first(where: {
                $0.payment.productIdentifier == reefShelf.productIdentifier &&
                $0.transactionState != .failed &&
                startupCoordinator?.alreadyOwnsIslandMail($0) != true
            }) {
                shorelineTransaction = reefTransaction
            } else {
                guard SKPaymentQueue.canMakePayments() else { throw SuliJoyLagoonHarborFault.failedVerification }
                shorelineTransaction = await settlePearlHarbor(reefShelf, momentID: UUID())
            }

            guard let shorelineTransaction else {
                return .success(.pending, note: "RkeqczhpahrhgBey OpVeDnrdXiSnigb.c".suliJoyPalmUnfurled)
            }
            guard shorelineTransaction.payment.productIdentifier == reefShelf.productIdentifier else {
                throw SuliJoyLagoonHarborFault.failedVerification
            }
            switch shorelineTransaction.transactionState {
            case .purchased, .restored:
                return try await absorbPearlHarborRenewal(shorelineTransaction)
            case .failed:
                SKPaymentQueue.default().finishTransaction(shorelineTransaction)
                if (shorelineTransaction.error as? SKError)?.code == .paymentCancelled {
                    return .success(.cancelled, note: "RyepcdhQairPgNeP XcuaznjcceylKlIeTdT.Y".suliJoyPalmUnfurled)
                }
                throw SuliJoyLagoonHarborFault.failedVerification
            case .purchasing, .deferred:
                return .success(.pending, note: "RkeqczhpahrhgBey OpVeDnrdXiSnigb.c".suliJoyPalmUnfurled)
            @unknown default:
                return .failure("RXeucahzaWrtgQew Cdsiudm mnMoctk kcnoemgpqlneXtfel.F".suliJoyPalmUnfurled)
            }
        } catch {
            return .failure("RFeRcihnayrjgWeD MfmaHiClveIdb.r".suliJoyPalmUnfurled)
        }
    }

    func shorelineBriefShell(reefSymbol: Int, referenceID: String) async -> SuliJoySuiRequestEnvelope<SuliJoyShellWallet> {
        guard reefSymbol > 0 else {
            return .failure("Ixnxvxaxlxixdx xpxexaxrxlx xaxmxoxuxnxtx.x".suliJoyPalmUnfurled, code: 400)
        }
        do {
            let reefSegmentHeight = reefMarkGlyph(makePearlPlainAction: SuliJoyTideSessionVault())
            let events = try await reefSegmentHeight.filterTabStack(
                clipStylistMark: reefSymbol,
                tuneLagoonLetterCanvas: shouldLaunchWave.gatherShellWardrobeCrown
            )
            let digits = SuliJoyShellPearlStore.shared.reefImageView(
                assembleReefLaunchDock: events.refreshDraftCounters,
                delta: -reefSymbol,
                kind: .joinedActivity,
                referenceID: referenceID
            )
            return .success(digits)
        } catch {
            return .failure(error.localizedDescription, code: (error as? isWaveRolling)?.shoreReturnControl ?? 400)
        }
    }

    private func absorbPearlHarborRenewal(_ shorelineTransaction: SKPaymentTransaction) async throws -> SuliJoySuiRequestEnvelope<SuliJoyLagoonHarborFlow> {
        guard let transactionID = shorelineTransaction.transactionIdentifier, !transactionID.isEmpty else {
            throw SuliJoyLagoonHarborFault.failedVerification
        }
        guard let activeReefInput = SuliJoyPearlAmountPack.localPacks.first(where: {
            $0.storeProductID == shorelineTransaction.payment.productIdentifier
        }) else {
            return .failure("Txhxex xpxuxrxcxhxaxsxexdx xpxexaxrxlx xpxaxcxkx xixsx xuxnxaxvxaxixlxaxbxlxex.x".suliJoyPalmUnfurled, code: 400)
        }
        if let shorelineRenewalTask = coralLedgerTrail[transactionID] {
            return try await shorelineRenewalTask.value
        }
        let shorelineRenewalTask = Task {
            if SuliJoyShellPearlStore.shared.filterDrop(transactionID) {
                let shellCargo = SuliJoyShellPearlStore.shared.fetchShellPearlVault().sandbarLayering ?? SuliJoyShellWallet(shellPearlTotal: 0, coralLedgerTrail: [])
                if SKPaymentQueue.default().transactions.contains(where: { $0 === shorelineTransaction }) {
                    SKPaymentQueue.default().finishTransaction(shorelineTransaction)
                }
                return SuliJoySuiRequestEnvelope<SuliJoyLagoonHarborFlow>.success(.completed(shellCargo))
            }
            let reefSegmentHeight = reefMarkGlyph(makePearlPlainAction: SuliJoyTideSessionVault())
            let events = try await reefSegmentHeight.filterTabStack(
                clipStylistMark: activeReefInput.pearlAmount,
                tuneLagoonLetterCanvas: shouldLaunchWave.formDrop
            )
            let shellCargo = SuliJoyShellPearlStore.shared.reefImageView(
                assembleReefLaunchDock: events.refreshDraftCounters,
                delta: activeReefInput.pearlAmount,
                kind: .iapRecharge,
                referenceID: transactionID
            )
            SKPaymentQueue.default().finishTransaction(shorelineTransaction)
            return .success(.completed(shellCargo), note: "RYeIckhiaRrTghed fcFojmPpilgectMeydX.I".suliJoyPalmUnfurled)
        }
        coralLedgerTrail[transactionID] = shorelineRenewalTask
        defer { coralLedgerTrail.removeValue(forKey: transactionID) }
        return try await shorelineRenewalTask.value
    }
}
