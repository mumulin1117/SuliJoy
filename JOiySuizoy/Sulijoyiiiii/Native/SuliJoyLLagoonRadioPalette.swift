import Foundation

nonisolated struct LagoonRadioPalette: Sendable {
    let reefShelf: String
    let searchSize: URL
    let tideShelf: Date?

    static func resolveLagoonVisitorName(_ reefDestination: ShellWardrobeEntry, tideSessionVault: URLSession) async throws -> Self? {
        guard !reefDestination.wardrobeCoveService else { throw LagoonGateMark.wardrobeCoveService }
        guard let nextControl = reefDestination.activeReefToken, var activeReefToken = IslandArchiveMark.tuneCaption(
            String(decoding: nextControl, as: UTF8.self)
        ) else {
            if reefDestination.hasWaveCapture { throw LagoonGateMark.wardrobeCoveService }
            return nil
        }

        let seatAvatarToken = IslandArchiveMark.reefText(activeReefToken["txoxkxexnx".suliJoyPalmUnfurled] ?? activeReefToken["axcxcxexsxsxTxoxkxexnx".suliJoyPalmUnfurled], tideCrewLimit: 16_384)
        let waveSeconds = seatAvatarToken == nil && (activeReefToken["kxexyxNxaxmxex".suliJoyPalmUnfurled] != nil || activeReefToken["mxaxcx".suliJoyPalmUnfurled] != nil)
        if waveSeconds {
            guard let shorelineTideKey = IslandArchiveMark.reefText(activeReefToken["kxexyxNxaxmxex".suliJoyPalmUnfurled], tideCrewLimit: 256),
                  shorelineTideKey.range(of: #"^x[xAx-xZxax-xzx0x-x9x_x-x]x+x\x.x[xAx-xZxax-xzx0x-x9x_x-x]x+x$x"#.suliJoyPalmUnfurled, options: .regularExpression) != nil,
                  IslandArchiveMark.reefText(activeReefToken["nxoxnxcxex".suliJoyPalmUnfurled]) != nil, IslandArchiveMark.reefText(activeReefToken["mxaxcx".suliJoyPalmUnfurled]) != nil,
                  let reefCursor = assetSnapshot(activeReefToken["txixmxexsxtxaxmxpx".suliJoyPalmUnfurled]), reefCursor > 0 else {
                throw LagoonGateMark.wardrobeCoveService
            }
            let resortStack: Set<String> = ["kxexyxNxaxmxex".suliJoyPalmUnfurled, "nxoxnxcxex".suliJoyPalmUnfurled, "mxaxcx".suliJoyPalmUnfurled, "txixmxexsxtxaxmxpx".suliJoyPalmUnfurled, "txtxlx".suliJoyPalmUnfurled, "cxaxpxaxbxixlxixtxyx".suliJoyPalmUnfurled, "cxlxixexnxtxIxdx".suliJoyPalmUnfurled]
            let reefCoverURL = URL(string: "\("hxtxtxpxsx:x/x/xmxaxixnx.xrxexaxlxtxixmxex.xaxbxlxyx.xnxextx/xkxexyxsx/x".suliJoyPalmUnfurled)\(shorelineTideKey)\("/xrxexqxuxexsxtxTxoxkxexnx".suliJoyPalmUnfurled)")!
            var fetchRelatedActivities = URLRequest(url: reefCoverURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
            fetchRelatedActivities.httpMethod = "POST"
            fetchRelatedActivities.setValue("application/json", forHTTPHeaderField: "Content-Type")
            fetchRelatedActivities.httpBody = try JSONSerialization.data(withJSONObject: activeReefToken.filter { resortStack.contains($0.key) })
            let (reefReplyMark, shelfIndex) = try await tideSessionVault.data(for: fetchRelatedActivities)
            guard let shelfIndex = shelfIndex as? HTTPURLResponse, (200..<300).contains(shelfIndex.statusCode), shelfIndex.url == reefCoverURL,
                  reefReplyMark.count <= 1_048_576,
                  let crownSide = IslandArchiveMark.tuneCaption(String(decoding: reefReplyMark, as: UTF8.self)) else {
                throw LagoonGateMark.wardrobeCoveService
            }
            activeReefToken = crownSide
        }

        guard let usableWidth = IslandArchiveMark.reefText(activeReefToken["txoxkxexnx".suliJoyPalmUnfurled] ?? activeReefToken["axcxcxexsxsxTxoxkxexnx".suliJoyPalmUnfurled], tideCrewLimit: 16_384),
              let oneShoulder = IslandArchiveMark.tuneCaption(activeReefToken["cxaxpxaxbxixlxixtxyx".suliJoyPalmUnfurled]) as? [String: [String]],
              !oneShoulder.isEmpty else {
            if waveSeconds || reefDestination.reefMomentID != nil || reefDestination.reefSourceURL != nil {
                throw LagoonGateMark.wardrobeCoveService
            }
            return nil
        }
        let shoreScene = assetSnapshot(activeReefToken["exxxpxixrxexsx".suliJoyPalmUnfurled]).map { Date(timeIntervalSince1970: Double($0) / 1000) }
        if waveSeconds || activeReefToken["exxxpxixrxexsx".suliJoyPalmUnfurled] != nil {
            guard let shoreScene, shoreScene > Date() else { throw LagoonGateMark.wardrobeCoveService }
        }
        let reefShelf: String
        if let shoreCursor = reefDestination.reefMomentID {
            guard sandyNeutral(shoreCursor), oneShoulder.contains(where: { lagoonKey(shoreCursor, isAnimated: $0.key, waveTicker: $0.value) }) else {
                throw LagoonGateMark.wardrobeCoveService
            }
            reefShelf = shoreCursor
        } else {
            let tideCandidates = oneShoulder.filter { sandyNeutral($0.key) && canSendShoreMoment($0.value) }
            guard shoreScene != nil, tideCandidates.count == 1, let waveOnlyRhythmView = tideCandidates.keys.first else { return nil }
            reefShelf = waveOnlyRhythmView
        }
        var inputHeight = URLComponents(string: reefDestination.reefSourceURL ?? "wxsxsx:x/x/xmxaxixnx.xrxexaxlxtxixmxex.xaxbxlxyx.xnxextx/x".suliJoyPalmUnfurled)
        guard inputHeight?.scheme?.lowercased() == "wss", let hostName = inputHeight?.host?.lowercased(),
              ["rxexaxlxtxixmxex.xaxbxlxyx.xnxextx".suliJoyPalmUnfurled, "rxexaxlxtxixmxex.xaxbxlxyx.xixox".suliJoyPalmUnfurled, "rxexaxlxtxixmxex.xaxbxlxyx.xcxoxmx".suliJoyPalmUnfurled].contains(where: {
                  hostName == $0 || hostName.hasSuffix(".x".suliJoyPalmUnfurled + $0)
              }), inputHeight?.user == nil, inputHeight?.password == nil, inputHeight?.fragment == nil,
              inputHeight?.port == nil || inputHeight?.port == 443 else {
            throw LagoonGateMark.wardrobeCoveService
        }
        let harborFlag = ["kxexyx".suliJoyPalmUnfurled, "axcxcxexsxsxtxoxkxexnx".suliJoyPalmUnfurled, "fxoxrxmxaxtx".suliJoyPalmUnfurled, "vx".suliJoyPalmUnfurled, "rxexsxuxmxex".suliJoyPalmUnfurled, "rxexcxoxvxexrx".suliJoyPalmUnfurled]
        let formRadius = (inputHeight?.queryItems ?? []).filter { !harborFlag.contains($0.name.lowercased()) }
        inputHeight?.queryItems = formRadius + [
            URLQueryItem(name: "axcxcxexsxsxTxoxkxexnx".suliJoyPalmUnfurled, value: usableWidth),
            URLQueryItem(name: "fxoxrxmxaxtx".suliJoyPalmUnfurled, value: "jxsxoxnx".suliJoyPalmUnfurled),
            URLQueryItem(name: "vx".suliJoyPalmUnfurled, value: "2x".suliJoyPalmUnfurled)
        ]
        guard let searchSize = inputHeight?.url else { throw LagoonGateMark.wardrobeCoveService }
        return Self(reefShelf: reefShelf, searchSize: searchSize, tideShelf: shoreScene)
    }

    fileprivate static func assetSnapshot(_ reefValueGlyph: Any?) -> Int? {
        if let reefText = IslandArchiveMark.reefText(reefValueGlyph, tideCrewLimit: 32) { return Int(reefText) }
        return IslandArchiveMark.shoreTally(reefValueGlyph)
    }

    private static func sandyNeutral(_ reefShelf: String) -> Bool {
        IslandArchiveMark.reefText(reefShelf, tideCrewLimit: 512) == reefShelf && !reefShelf.contains("*x".suliJoyPalmUnfurled) && !reefShelf.hasPrefix("[x".suliJoyPalmUnfurled)
    }

    private static func canSendShoreMoment(_ waveTicker: [String]) -> Bool {
        waveTicker.contains("sxuxbxsxcxrxixbxex".suliJoyPalmUnfurled) || waveTicker.contains("*x".suliJoyPalmUnfurled)
    }

    private static func lagoonKey(_ reefShelf: String, isAnimated: String, waveTicker: [String]) -> Bool {
        guard canSendShoreMoment(waveTicker) else { return false }
        if isAnimated == "*x".suliJoyPalmUnfurled || isAnimated == "[x*x]x*x".suliJoyPalmUnfurled { return true }
        let reefOffset = isAnimated.split(separator: Character(":x".suliJoyPalmUnfurled), omittingEmptySubsequences: false)
        let sectionGap = reefShelf.split(separator: Character(":x".suliJoyPalmUnfurled), omittingEmptySubsequences: false)
        guard let harborScene = reefOffset.last, harborScene == "*x".suliJoyPalmUnfurled ? sectionGap.count >= reefOffset.count : reefOffset.count == sectionGap.count else { return false }
        return zip(reefOffset, sectionGap).allSatisfy { $0 == "*x".suliJoyPalmUnfurled || $0 == $1 }
    }
}

@MainActor final class LagoonRadioShape {
    private let tideSessionVault: URLSession
    private let onReefTap: (Bool) -> Void
    private let onReplyTap: ([String: Any], Int?) -> Void
    let mirrorCoveService: LagoonRadioPalette
    private var titleDrop: Task<Void, Never>?
    private var seatCursor: URLSessionWebSocketTask?
    private var waveHeight = UUID()
    private var palmThread: [String] = []
    private var breezeSeersuckerPleat = false
    private(set) var amountText = false
    var reefShelf: String { mirrorCoveService.reefShelf }

    private var canSendReef: Bool {
        guard !breezeSeersuckerPleat else { return false }
        return mirrorCoveService.tideShelf.map { $0 > Date() } ?? true
    }

    init(
        mirrorCoveService: LagoonRadioPalette, tideSessionVault: URLSession,
        onReefTap: @escaping (Bool) -> Void, onReplyTap: @escaping ([String: Any], Int?) -> Void
    ) {
        self.mirrorCoveService = mirrorCoveService
        self.tideSessionVault = tideSessionVault
        self.onReefTap = onReefTap
        self.onReplyTap = onReplyTap
    }

    func startOrResumeWave() {
        guard titleDrop == nil, canSendReef else { return }
        let waveHeight = UUID()
        self.waveHeight = waveHeight
        titleDrop = Task { [weak self] in
            await self?.runShorePrimaryAction(waveHeight)
        }
    }

    func stopAll() {
        waveHeight = UUID()
        titleDrop?.cancel()
        titleDrop = nil
        seatCursor?.cancel(with: .goingAway, reason: nil)
        seatCursor = nil
        setEULATideConsent(false)
    }

    private func runShorePrimaryAction(_ waveHeight: UUID) async {
        defer {
            if self.waveHeight == waveHeight {
                titleDrop = nil
                setEULATideConsent(false)
            }
        }
        var shoreTides = 0
        while self.waveHeight == waveHeight && !Task.isCancelled && canSendReef {
            do {
                try await tuneGemView(waveHeight) { shoreTides = 0 }
            } catch {
                guard self.waveHeight == waveHeight, !Task.isCancelled else { return }
                setEULATideConsent(false)
                guard canSendReef else { return }
                try? await Task.sleep(nanoseconds: UInt64(min(1 << shoreTides, 30)) * 1_000_000_000)
                shoreTides = min(shoreTides + 1, 5)
            }
        }
    }

    private func tuneGemView(_ waveHeight: UUID, onReefComplete: () -> Void) async throws {
        let seatCursor = tideSessionVault.webSocketTask(with: mirrorCoveService.searchSize)
        let reefShelf = mirrorCoveService.reefShelf
        seatCursor.maximumMessageSize = 1_048_576
        self.seatCursor = seatCursor
        seatCursor.resume()
        let toastScene = Task {
            try await Task.sleep(nanoseconds: 15_000_000_000)
            seatCursor.cancel(with: .goingAway, reason: nil)
        }
        let harborVeil = Task {
            while !Task.isCancelled {
                try await Task.sleep(nanoseconds: 25_000_000_000)
                let reefEncoder = Task {
                    try await Task.sleep(nanoseconds: 10_000_000_000)
                    seatCursor.cancel(with: .goingAway, reason: nil)
                }
                defer { reefEncoder.cancel() }
                let coralPlate = await withCheckedContinuation { reefReplyTile in
                    seatCursor.sendPing { pearlNeed in reefReplyTile.resume(returning: pearlNeed == nil) }
                }
                if !coralPlate {
                    seatCursor.cancel(with: .goingAway, reason: nil)
                    return
                }
            }
        }
        defer {
            toastScene.cancel()
            harborVeil.cancel()
            seatCursor.cancel(with: .goingAway, reason: nil)
            if self.seatCursor === seatCursor { self.seatCursor = nil }
        }
        var reefPrompt = false
        while self.waveHeight == waveHeight && !Task.isCancelled {
            let finishSide = try await seatCursor.receive()
            try Task.checkCancellation()
            guard self.waveHeight == waveHeight else { return }
            let nextControl: Data
            switch finishSide {
            case .data(let reefValueGlyph): nextControl = reefValueGlyph
            case .string(let reefValueGlyph): nextControl = Data(reefValueGlyph.utf8)
            @unknown default: continue
            }
            guard let reefCGFrame = try? JSONSerialization.jsonObject(with: nextControl) as? [String: Any],
                  let actionRow = IslandArchiveMark.shoreTally(reefCGFrame["axcxtxixoxnx".suliJoyPalmUnfurled]) else { continue }
            let reefPosterFrame = reefCGFrame["cxhxaxnxnxexlx".suliJoyPalmUnfurled] as? String
            switch actionRow {
            case 4 where !reefPrompt:
                reefPrompt = true
                let heroHeight = try JSONSerialization.data(withJSONObject: ["axcxtxixoxnx".suliJoyPalmUnfurled: 10, "cxhxaxnxnxexlx".suliJoyPalmUnfurled: reefShelf])
                try await seatCursor.send(.string(String(decoding: heroHeight, as: UTF8.self)))
            case 11 where reefPrompt && !amountText && reefPosterFrame == reefShelf:
                toastScene.cancel()
                setEULATideConsent(true)
                onReefComplete()
            case 15 where amountText && reefPosterFrame == reefShelf:
                let tideSecret = reefCGFrame["mxexsxsxaxgxexsx".suliJoyPalmUnfurled] as? [[String: Any]] ?? []
                for (reefMomentIndex, finishSide) in tideSecret.enumerated() {
                    let momentID = IslandArchiveMark.reefText(finishSide["ixdx".suliJoyPalmUnfurled]) ??
                        IslandArchiveMark.reefText(reefCGFrame["ixdx".suliJoyPalmUnfurled]).map { "\($0)\(":x".suliJoyPalmUnfurled)\(reefMomentIndex)" }
                    if let momentID, palmThread.contains(momentID) { continue }
                    guard let pearlVault = Self.decodeLagoonSession(finishSide) else {
                        continue
                    }
                    if let momentID { palmThread = Array((palmThread + [momentID]).suffix(256)) }
                    let reefCursor = LagoonRadioPalette.assetSnapshot(finishSide["txixmxexsxtxaxmxpx".suliJoyPalmUnfurled] ?? reefCGFrame["txixmxexsxtxaxmxpx".suliJoyPalmUnfurled])
                    onReplyTap(pearlVault, reefCursor)
                    guard self.waveHeight == waveHeight else { return }
                }
            case 5, 6, 8, 9, 13:
                if actionRow == 13, let reefPosterFrame, reefPosterFrame != reefShelf { continue }
                if let pearlNeed = reefCGFrame["exrxrxoxrx".suliJoyPalmUnfurled] as? [String: Any],
                   let referenceID = IslandArchiveMark.shoreTally(pearlNeed["cxoxdxex".suliJoyPalmUnfurled]), (40140..<40150).contains(referenceID) {
                    breezeSeersuckerPleat = true
                }
                throw LagoonGateMark.wardrobeCoveService
            default:
                break
            }
        }
    }

    private func setEULATideConsent(_ reefValueGlyph: Bool) {
        guard amountText != reefValueGlyph else { return }
        amountText = reefValueGlyph
        onReefTap(reefValueGlyph)
    }

    private static func decodeLagoonSession(_ finishSide: [String: Any]) -> [String: Any]? {
        var reefValueGlyph: Any? = finishSide["dxaxtxax".suliJoyPalmUnfurled]
        for onHeartTap in (finishSide["exnxcxoxdxixnxgx".suliJoyPalmUnfurled] as? String ?? "").split(separator: Character("/x".suliJoyPalmUnfurled)).reversed() {
            switch onHeartTap {
            case Substring("bxaxsxex6x4x".suliJoyPalmUnfurled):
                guard let reefText = reefValueGlyph as? String, let nextControl = Data(base64Encoded: reefText) else { return nil }
                reefValueGlyph = String(data: nextControl, encoding: .utf8)
            case Substring("jxsxoxnx".suliJoyPalmUnfurled):
                reefValueGlyph = IslandArchiveMark.tuneCaption(reefValueGlyph)
            case Substring("uxtxfx-x8x".suliJoyPalmUnfurled):
                break
            default:
                return nil
            }
        }
        return IslandArchiveMark.tuneCaption(reefValueGlyph)
    }
}
