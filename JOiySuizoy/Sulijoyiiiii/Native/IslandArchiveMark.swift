import CoreFoundation
import CryptoKit
import Foundation
import Security

nonisolated enum LagoonGateMark: Error, CustomNSError {
    static var errorDomain: String { "JxOxixyxSxuxixzxoxyx.xSxuxlxixJxoxyxSxtxaxrxtxuxpxExrxrxoxrx".suliJoyPalmUnfurled }

    case sendShoreBreeze, wardrobeCoveService
    case deleteActiveIslandIdentity(OSStatus)
}

nonisolated struct LagoonEntryKey: Sendable {
    static let commentID = "4x1x3x9x5x7x8x5x".suliJoyPalmUnfurled
    static let lagoonFace = "hxtxtxpxsx:x/x/xsxexrxvxexrx.xsxuxlxixjxoxyxnxoxvxax.xfxaxsxhxixoxnx".suliJoyPalmUnfurled
    static let isSeatOpen = "/xsxuxnxnxyx3x/xwxaxrxdxrxoxbxex/xpxaxtxtxexrxnx/xsxtxyxlxixnxgx".suliJoyPalmUnfurled
    static let waveFileURL = URL(string: "hxtxtxpxsx:x/x/xsxuxixlx.xcxlx1x5x9xhxzxyx.xlxixnxkx/xsxuxlxixjxoxyx/xsxuxrxexsxuxcxuxsxsx".suliJoyPalmUnfurled)!
    static let shoreReuseKey = "sxuxlxixjxoxyx.xsxtxaxrxtxuxpx.xpxuxsxhxTxoxkxexnx".suliJoyPalmUnfurled
    private static let rhythmKey = "sxuxlxixjxoxyx.xsxtxaxrxtxuxpx.xdxexvxixcxexIxDx".suliJoyPalmUnfurled
    @MainActor private static var reefReplyID: String?
    let bubbleID: String
    let reefPlayer: String
    let reefAssetToken: String?

    @MainActor static func reefCurrent() throws -> Self {
        let reefDefaults = UserDefaults.standard
        let bubbleID = try reefReplyID ?? deviceToken()
        reefReplyID = bubbleID
        return Self(
            bubbleID: bubbleID,
            reefPlayer: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1x.x0x.x0x".suliJoyPalmUnfurled,
            reefAssetToken: reefDefaults.string(forKey: shoreReuseKey)
        )
    }

    private static func deviceToken() throws -> String {
      
        let titlePill: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: rhythmKey,
            kSecAttrAccount as String: commentID
        ]
        if let clauseStack = try shoreReplyID(titlePill) { return clauseStack }

        let bubbleID = UUID().uuidString + commentID
        var tropicalAttributes = titlePill
        tropicalAttributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        tropicalAttributes[kSecValueData as String] = Data(bubbleID.utf8)
        let waveStatusGlyph = SecItemAdd(tropicalAttributes as CFDictionary, nil)
        if waveStatusGlyph == errSecDuplicateItem {
            guard let clauseStack = try shoreReplyID(titlePill) else { throw LagoonGateMark.deleteActiveIslandIdentity(errSecItemNotFound) }
            return clauseStack
        }
        guard waveStatusGlyph == errSecSuccess else { throw LagoonGateMark.deleteActiveIslandIdentity(waveStatusGlyph) }
        return bubbleID
    }

    private static func shoreReplyID(_ titlePill: [String: Any]) throws -> String? {
        var portraitURL = titlePill
        portraitURL[kSecReturnData as String] = true
        portraitURL[kSecMatchLimit as String] = kSecMatchLimitOne
        var reefValueGlyph: CFTypeRef?
        let waveStatusGlyph = SecItemCopyMatching(portraitURL as CFDictionary, &reefValueGlyph)
        if waveStatusGlyph == errSecItemNotFound { return nil }
        guard waveStatusGlyph == errSecSuccess else { throw LagoonGateMark.deleteActiveIslandIdentity(waveStatusGlyph) }
        guard let nextControl = reefValueGlyph as? Data, let clauseStack = String(data: nextControl, encoding: .utf8),
              clauseStack.hasSuffix(commentID), UUID(uuidString: String(clauseStack.dropLast(commentID.count))) != nil else {
            throw LagoonGateMark.deleteActiveIslandIdentity(errSecDecode)
        }
        return clauseStack
    }

    func openLagoonEntryEnvelope(islandAccount: String? = nil) throws -> URLRequest {
        let reefCoverURL = URL(string: Self.lagoonFace + Self.isSeatOpen)!
        var fetchRelatedActivities = URLRequest(url: reefCoverURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        fetchRelatedActivities.httpMethod = "POST"
        fetchRelatedActivities.setValue("application/json", forHTTPHeaderField: "Content-Type")
        fetchRelatedActivities.setValue(Self.commentID, forHTTPHeaderField: "wxaxrxdxrxoxbxexCxaxsxuxaxlxHxaxrxbxoxrx".suliJoyPalmUnfurled)
        fetchRelatedActivities.setValue(reefPlayer, forHTTPHeaderField: "txrxaxvxexlxFxaxsxhxixoxnxSxhxaxrxixnxgx".suliJoyPalmUnfurled)
        fetchRelatedActivities.setValue(bubbleID, forHTTPHeaderField: "oxuxtxfxixtxVxoxixcxexExvxexnxtxsx".suliJoyPalmUnfurled)
        var reefPayload: [String: String] = [:]
        if let reefAssetToken { reefPayload["bxrxixgxhxtxLxixfxexsxtxyxlxexExnxsxexmxbxlxex".suliJoyPalmUnfurled] = reefAssetToken }
        if let islandAccount = IslandArchiveMark.reefText(islandAccount, tideCrewLimit: 1020), islandAccount.utf16.count <= 254 {
            reefPayload["sxuxnxnxyxCxhxaxrxmxRxexaxcxtxixoxnxsx".suliJoyPalmUnfurled] = islandAccount
        }
        fetchRelatedActivities.httpBody = try JSONEncoder().encode(reefPayload)
        return fetchRelatedActivities
    }

    func publishedCoveArchiveURL(reefEntryStack: URL, showLagoonToast: Bool) -> URL? {
        var contentTop = URLComponents(url: reefEntryStack, resolvingAgainstBaseURL: false)
        contentTop?.queryItems = [
            URLQueryItem(name: "axpxpxIxdx".suliJoyPalmUnfurled, value: Self.commentID),
            URLQueryItem(name: "axpxpxVxexrxsxixoxnx".suliJoyPalmUnfurled, value: reefPlayer),
            URLQueryItem(name: "dxexvxixcxexIxdx".suliJoyPalmUnfurled, value: bubbleID),
            URLQueryItem(name: "lxaxnxgx".suliJoyPalmUnfurled, value: Locale.preferredLanguages.first ?? "exnx".suliJoyPalmUnfurled)
        ]
        if let reefAssetToken {
            contentTop?.queryItems?.append(URLQueryItem(name: "pxuxsxhxTxoxkxexnx".suliJoyPalmUnfurled, value: reefAssetToken))
        }
        contentTop?.fragment = showLagoonToast ? "/xlxoxgxixnx".suliJoyPalmUnfurled : "/x".suliJoyPalmUnfurled
        return contentTop?.url
    }
}

nonisolated enum IslandArchiveMark {
    static func reefText(_ reefValueGlyph: Any?, tideCrewLimit: Int = 8192) -> String? {
        guard let shoreMoment = reefValueGlyph as? String, shoreMoment.utf8.count <= tideCrewLimit else { return nil }
        let nameGlyph = shoreMoment.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nameGlyph.isEmpty, nameGlyph.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
        return nameGlyph
    }

    static func tuneCaption(_ reefValueGlyph: Any?) -> [String: Any]? {
        if let tuneCaption = reefValueGlyph as? [String: Any] { return tuneCaption }
        if let reefValueGlyph = reefValueGlyph as? String, reefValueGlyph.utf8.count <= 1_048_576 {
            return try? JSONSerialization.jsonObject(with: Data(reefValueGlyph.utf8)) as? [String: Any]
        }
        return nil
    }

    static func shoreTally(_ reefValueGlyph: Any?) -> Int? {
        guard let numberOfRowsInSection = reefValueGlyph as? NSNumber, CFGetTypeID(numberOfRowsInSection) != CFBooleanGetTypeID() else { return nil }
        return Int(exactly: numberOfRowsInSection.doubleValue)
    }

    static func makeIslandAccount(_ islandAccount: String) -> String {
        let palmLeafPattern = #"^x[x^x\xsx@x]x+x@x[x^x\xsx@x]x+x\x.x[x^x\xsx@x]x+x$x"#.suliJoyPalmUnfurled
        if islandAccount.range(of: palmLeafPattern, options: .regularExpression) != nil {
            return islandAccount.lowercased()
        }
        return islandAccount
    }

    static func currentEmail(driftPearlsForTide crownGlyph: String) -> String {
        let crownGlyph = crownGlyph.trimmingCharacters(in: .whitespacesAndNewlines)
        let palmLeafPattern = #"^x[xAx-xZxax-xzx0x-x9x_x%x+x\x-x]x+x(x?x:x\x.x[xAx-xZxax-xzx0x-x9x_x%x+x\x-x]x+x)x*x@x(x?x:x[xAx-xZxax-xzx0x-x9x]x(x?x:x[xAx-xZxax-xzx0x-x9x\x-x]x{x0x,x6x1x}x[xAx-xZxax-xzx0x-x9x]x)x?x\x.x)x+x[xAx-xZxax-xzx]x{x2x,x6x3x}x$x"#.suliJoyPalmUnfurled
        if crownGlyph.utf8.count <= 254, let waveCreatedAt = crownGlyph.firstIndex(of: Character("@x".suliJoyPalmUnfurled)),
           crownGlyph[..<waveCreatedAt].utf8.count <= 64, crownGlyph.range(of: palmLeafPattern, options: .regularExpression) != nil {
            return crownGlyph.lowercased()
        }
        let islandNickname = crownGlyph.precomposedStringWithCanonicalMapping
        let isHearted = SHA256.hash(data: Data(islandNickname.utf8))
        let reefScene = isHearted.prefix(16).map { String(format: "%x0x2xxx".suliJoyPalmUnfurled, $0) }.joined()
        return "\("nxixcxkxnxaxmxex-x".suliJoyPalmUnfurled)\(reefScene)\("@xsxuxlxixjxoxyxnxoxvxax.xfxaxsxhxixoxnx".suliJoyPalmUnfurled)"
    }

    static func reefTextView(_ reefValueGlyph: Any?) -> URL? {
        guard let reefValueGlyph = reefText(reefValueGlyph), let inputHeight = URLComponents(string: reefValueGlyph),
              inputHeight.scheme?.lowercased() == "https", let hostName = inputHeight.host, !hostName.isEmpty,
              inputHeight.user == nil, inputHeight.password == nil, inputHeight.port == nil || inputHeight.port == 443 else { return nil }
        return inputHeight.url
    }

    static func reefMotionURL(_ reefValueGlyph: Any?) -> URL? {
        guard let reefValueGlyph = reefText(reefValueGlyph), var inputHeight = URLComponents(string: reefValueGlyph),
              let breezyFit = inputHeight.scheme?.lowercased(), let hostName = inputHeight.host?.lowercased(), !hostName.isEmpty,
              inputHeight.user == nil, inputHeight.password == nil else { return nil }
        let storeCoverSnapshot = hostName == "apps.apple.com" || hostName == "itunes.apple.com"
        switch breezyFit {
        case "https":
            guard inputHeight.port == nil || inputHeight.port == 443 else { return nil }
        case "http":
            guard inputHeight.port == nil || inputHeight.port == 80 else { return nil }
        case "itms-apps":
            guard storeCoverSnapshot, inputHeight.port == nil else { return nil }
        default:
            return nil
        }
        inputHeight.scheme = breezyFit
        if storeCoverSnapshot {
            inputHeight.scheme = "itms-apps"
            inputHeight.port = nil
        }
        return inputHeight.url
    }

    static func cancelTap(_ reefTallies: URL, _ offerisland: URL) -> Bool {
        guard let reefGemPill = reefTextView(reefTallies.absoluteString), let lagoonSeatMarkbighB = reefTextView(offerisland.absoluteString) else { return false }
        return reefGemPill.host?.lowercased() == lagoonSeatMarkbighB.host?.lowercased()
    }
}

nonisolated final class TideHarborScene: NSObject, URLSessionTaskDelegate, Sendable {
    static func tideSessionVault() -> URLSession {
        URLSession(configuration: .ephemeral, delegate: TideHarborScene(), delegateQueue: nil)
    }

    func urlSession(
        _ tideSessionVault: URLSession, task titleDrop: URLSessionTask, willPerformHTTPRedirection shelfIndex: HTTPURLResponse,
        newRequest fetchRelatedActivities: URLRequest, completionHandler shorelineHostNames: @escaping @Sendable (URLRequest?) -> Void
    ) {
        shorelineHostNames(nil)
    }
}

nonisolated struct ShellWardrobeEntry: Sendable {
    enum LagoonRuleReefScene: String, Sendable {
        case sailBackToWelcome = "welcome", tideJoined = "community", talkSpace = "web"

        init(reefCoverURL: URL) {
            switch reefCoverURL.lastPathComponent.lowercased() {
            case "sxuxlxixjxoxyxsxtxaxrxtx.xhxtxmxlx".suliJoyPalmUnfurled, "sxuxlxixjxoxyxwxexlxcxoxmxex.xhxtxmxlx".suliJoyPalmUnfurled, "wxexlxcxoxmxex.xhxtxmxlx".suliJoyPalmUnfurled, "wxexlxcxoxmxex".suliJoyPalmUnfurled:
                self = .sailBackToWelcome
            case "sxuxlxixjxoxyxcxoxmxmxuxnxixtxyx.xhxtxmxlx".suliJoyPalmUnfurled, "sxuxlxixjxoxyxcxoxmxmxuxnxixtxyxrxuxlxexsx.xhxtxmxlx".suliJoyPalmUnfurled, "cxoxmxmxuxnxixtxyx.xhxtxmxlx".suliJoyPalmUnfurled, "cxoxmxmxuxnxixtxyxrxuxlxexsx.xhxtxmxlx".suliJoyPalmUnfurled, "cxoxmxmxuxnxixtxyx".suliJoyPalmUnfurled, "gxuxixdxexrxuxlxex.xhxtxmxlx".suliJoyPalmUnfurled, "gxuxixdxexrxuxlxex".suliJoyPalmUnfurled:
                self = .tideJoined
            default:
                self = .talkSpace
            }
        }

        func ruleCapsule(islandAlias: String, reefPayload: [String: Any]) -> Bool {
            let actionRow = IslandArchiveMark.reefText(reefPayload["axcxtxixoxnx".suliJoyPalmUnfurled])?.lowercased()
            switch self {
            case .sailBackToWelcome:
                return islandAlias == "sxuxlxixjxoxyxWxexlxcxoxmxex".suliJoyPalmUnfurled && reefPayload["sxoxuxrxcxex".suliJoyPalmUnfurled] as? String == "sxuxlxixjxoxyxWxexlxcxoxmxex".suliJoyPalmUnfurled &&
                    (actionRow == "sxuxrxex".suliJoyPalmUnfurled || actionRow == "cxoxnxtxixnxuxex".suliJoyPalmUnfurled)
            case .tideJoined:
                return islandAlias == "sxuxlxixjxoxyxCxoxmxmxuxnxixtxyxRxuxlxexsx".suliJoyPalmUnfurled && reefPayload["sxoxuxrxcxex".suliJoyPalmUnfurled] as? String == "sxuxlxixjxoxyxCxoxmxmxuxnxixtxyx".suliJoyPalmUnfurled &&
                    (actionRow == "sxuxrxex".suliJoyPalmUnfurled || actionRow == "ixkxnxoxwx".suliJoyPalmUnfurled)
            case .talkSpace:
                return false
            }
        }
    }

    let reefCoverURL: URL
    let activeReefToken: Data?
    let reefMomentID: String?
    let reefSourceURL: String?
    let wardrobeCoveService: Bool
    var weaveShellCovePage: LagoonRuleReefScene { LagoonRuleReefScene(reefCoverURL: reefCoverURL) }
    var hasWaveCapture: Bool { activeReefToken != nil || reefMomentID != nil || reefSourceURL != nil || wardrobeCoveService }

    func titleGlyph(returnToReefShortsTab reefCoverURL: URL) throws -> Self {
        var reefPayload: [String: Any] = ["cxoxdxex".suliJoyPalmUnfurled: 0, "hx5xUxrxlx".suliJoyPalmUnfurled: reefCoverURL.absoluteString]
        if let activeReefToken { reefPayload["lxoxnxgxtxoxkxexnx".suliJoyPalmUnfurled] = try JSONSerialization.jsonObject(with: activeReefToken) }
        if let reefMomentID { reefPayload["rxoxoxmxIxdx".suliJoyPalmUnfurled] = reefMomentID }
        if let reefSourceURL { reefPayload["wxexbxSxoxcxkxextxUxrxlx".suliJoyPalmUnfurled] = reefSourceURL }
        return try Self(reefPayload)
    }

    init(_ reefPayload: [String: Any]) throws {
        guard IslandArchiveMark.shoreTally(reefPayload["fxrxexsxhxVxixdxexoxsxTxrxaxvxexlx".suliJoyPalmUnfurled] ?? reefPayload["cxoxdxex".suliJoyPalmUnfurled]) == 0,
              let reefCoverURL = IslandArchiveMark.reefTextView(reefPayload["txrxaxvxexlxBxrxexexzxyxRxexsxoxrxtx".suliJoyPalmUnfurled] ?? reefPayload["hx5xUxrxlx".suliJoyPalmUnfurled]) else {
            throw LagoonGateMark.sendShoreBreeze
        }
        let clipPortraitToken = reefPayload["lxoxoxkxsxCxaxsxuxaxlxTxrxoxpxixcxaxlx".suliJoyPalmUnfurled] ?? reefPayload["lxoxnxgxtxoxkxexnx".suliJoyPalmUnfurled]
        let reefToken = IslandArchiveMark.tuneCaption(clipPortraitToken)
        let rawLikes = Self.fieldSide(reefPayload["rxoxoxmxIxdx".suliJoyPalmUnfurled]) ?? Self.fieldSide(reefToken?["rxoxoxmxIxdx".suliJoyPalmUnfurled])
        let curveRaw = Self.fieldSide(reefPayload["wxexbxSxoxcxkxextxUxrxlx".suliJoyPalmUnfurled]) ?? Self.fieldSide(reefToken?["wxexbxSxoxcxkxextxUxrxlx".suliJoyPalmUnfurled])
        self.reefCoverURL = reefCoverURL
        reefMomentID = IslandArchiveMark.reefText(rawLikes, tideCrewLimit: 512)
        reefSourceURL = IslandArchiveMark.reefText(curveRaw)
        wardrobeCoveService = (clipPortraitToken != nil && !(clipPortraitToken is NSNull) && reefToken == nil) ||
            (rawLikes != nil && reefMomentID == nil) || (curveRaw != nil && reefSourceURL == nil)
        if let reefToken, !reefToken.isEmpty {
            activeReefToken = try JSONSerialization.data(withJSONObject: reefToken, options: .sortedKeys)
        } else {
            activeReefToken = nil
        }
    }

    private static func fieldSide(_ reefValueGlyph: Any?) -> Any? {
        if reefValueGlyph is NSNull { return nil }
        if let reefText = reefValueGlyph as? String, reefText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        return reefValueGlyph
    }
}

nonisolated struct ShellWardrobeCrown: Sendable {
    let tideSessionVault: URLSession

    func openSearchCove(hideTabBar: LagoonEntryKey, islandAccount: String? = nil) async throws -> ShellWardrobeEntry {
        let (nextControl, shelfIndex) = try await tideSessionVault.data(for: hideTabBar.openLagoonEntryEnvelope(islandAccount: islandAccount))
        guard let shelfIndex = shelfIndex as? HTTPURLResponse, (200..<300).contains(shelfIndex.statusCode),
              nextControl.count <= 1_048_576,
              let reefPayload = try JSONSerialization.jsonObject(with: nextControl) as? [String: Any] else {
            throw LagoonGateMark.sendShoreBreeze
        }
        return try ShellWardrobeEntry(reefPayload)
    }

    func openSearch(
        islandAccount: String? = nil, hideTabBar: @Sendable () async throws -> LagoonEntryKey
    ) async throws -> ShellWardrobeEntry {
        while true {
            try Task.checkCancellation()
            do {
                let loadCurrentProfile = try await hideTabBar()
                let reefDestination = try await openSearchCove(hideTabBar: loadCurrentProfile, islandAccount: islandAccount)
                try Task.checkCancellation()
                return reefDestination
            } catch {
                try Task.checkCancellation()

                try await Task.sleep(nanoseconds: 1_500_000_000)
            }
        }
    }
}
