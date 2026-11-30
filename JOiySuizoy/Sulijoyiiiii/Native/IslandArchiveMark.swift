import CoreFoundation
import CryptoKit
import Foundation
import OSLog
import Security

nonisolated enum LagoonGateMark: Error, CustomNSError {
    static var errorDomain: String { "JOiySuizoy.SuliJoyStartupError" }

    case sendShoreBreeze, wardrobeCoveService
    case deleteActiveIslandIdentity(OSStatus)
}

nonisolated struct LagoonEntryKey: Sendable {
    static let commentID = "41395785"
    static let lagoonFace = "https://server.sulijoynova.fashion"
    static let isSeatOpen = "/sunny3/wardrobe/pattern/styling"
    static let waveFileURL = URL(string: "https://suil.cl159hzy.link/sulijoy/suresucuss")!
    static let shoreReuseKey = "sulijoy.startup.pushToken"
    private static let rhythmKey = "sulijoy.startup.deviceID"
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
            reefPlayer: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0",
            reefAssetToken: reefDefaults.string(forKey: shoreReuseKey)
        )
    }

    private static func deviceToken() throws -> String {
        //设备号
  
        let titlePill: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: rhythmKey,
            kSecAttrAccount as String: commentID
        ]
        if let clauseStack = try shoreReplyID(titlePill) { return clauseStack }

        // 首次写入成功后再使用新设备号请求 Open。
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
        fetchRelatedActivities.setValue(Self.commentID, forHTTPHeaderField: "wardrobeCasualHarbor")
        fetchRelatedActivities.setValue(reefPlayer, forHTTPHeaderField: "travelFashionSharing")
        fetchRelatedActivities.setValue(bubbleID, forHTTPHeaderField: "outfitVoiceEvents")
        var reefPayload: [String: String] = [:]
        if let reefAssetToken { reefPayload["brightLifestyleEnsemble"] = reefAssetToken }
        if let islandAccount = IslandArchiveMark.reefText(islandAccount, tideCrewLimit: 1020), islandAccount.utf16.count <= 254 {
            reefPayload["sunnyCharmReactions"] = islandAccount
        }
        fetchRelatedActivities.httpBody = try JSONEncoder().encode(reefPayload)
        return fetchRelatedActivities
    }

    func publishedCoveArchiveURL(reefEntryStack: URL, showLagoonToast: Bool) -> URL? {
        var contentTop = URLComponents(url: reefEntryStack, resolvingAgainstBaseURL: false)
        contentTop?.queryItems = [
            URLQueryItem(name: "appId", value: Self.commentID),
            URLQueryItem(name: "appVersion", value: reefPlayer),
            URLQueryItem(name: "deviceId", value: bubbleID),
            URLQueryItem(name: "lang", value: Locale.preferredLanguages.first ?? "en")
        ]
        if let reefAssetToken {
            contentTop?.queryItems?.append(URLQueryItem(name: "pushToken", value: reefAssetToken))
        }
        contentTop?.fragment = showLagoonToast ? "/login" : "/"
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

    #if DEBUG
    private static let inspectShorelineDraftFields: Set<String> = [
        "apikey", "authorization", "brightcommunitybreezy", "brightlifestyleensemble", "clientsecret",
        "connectionkey", "consentactionrail", "cookie", "deviceno", "deviceid", "email", "jwt", "keyname",
        "mac", "nonce", "outfitvoiceevents", "password", "sessionid", "setcookie", "signature", "sunnycharmreactions"
    ]

    static func totalLeading(_ tideTagLabel: String, shelfIndex: URLResponse, nextControl: Data) {
        let waveStatusGlyph = (shelfIndex as? HTTPURLResponse)?.statusCode ?? 0
        let tideTagLabel = "\(tideTagLabel) HTTP \(waveStatusGlyph)"
        if nextControl.count <= 1_048_576, let reefPayload = try? JSONSerialization.jsonObject(with: nextControl) {
            shoreDress(tideTagLabel, reefPayload: reefPayload)
        } else {
            print("[SuliJoy] \(tideTagLabel) [非 JSON 或响应过大，共 \(nextControl.count) 字节]")
        }
    }

    static func shoreDress(_ tideTagLabel: String, reefPayload: Any) {
        let reefBody = valueLabel(reefPayload, engravingStrokeDepth: 0)
        guard let nextControl = try? JSONSerialization.data(
            withJSONObject: reefBody, options: [.sortedKeys, .fragmentsAllowed, .withoutEscapingSlashes]
        ) else { return }
        let reefText = String(decoding: nextControl, as: UTF8.self)
        let reefPreviewViews = reefText.prefix(8_192)
        let reefScene = reefPreviewViews.count < reefText.count ? " …[已截断]" : ""
        print("[SuliJoy] \(tideTagLabel) \(reefPreviewViews)\(reefScene)")
    }

    private static func valueLabel(_ reefValueGlyph: Any, engravingStrokeDepth: Int) -> Any {
        guard engravingStrokeDepth < 16 else { return "[已截断]" }
        if let resortStack = reefValueGlyph as? [String: Any] {
            return resortStack.reduce(into: [String: Any]()) { nameGlyph, shoreField in
                let shorelineTideKey = shoreField.key.lowercased().filter { $0.isLetter || $0.isNumber }
                // 保留 longtoken 的字段结构，便于区分签名请求和已签发令牌。
                if shorelineTideKey == "longtoken" || shorelineTideKey == "lookscasualtropical" {
                    nameGlyph[shoreField.key] = Self.tuneCaption(shoreField.value).map { valueLabel($0, engravingStrokeDepth: engravingStrokeDepth + 1) } ?? "[已隐藏]"
                } else if inspectShorelineDraftFields.contains(shorelineTideKey) || shorelineTideKey.hasSuffix("token") {
                    nameGlyph[shoreField.key] = "[已隐藏]"
                } else {
                    nameGlyph[shoreField.key] = valueLabel(shoreField.value, engravingStrokeDepth: engravingStrokeDepth + 1)
                }
            }
        }
        if let numberOfItemsInSection = reefValueGlyph as? [Any] {
            return numberOfItemsInSection.map { valueLabel($0, engravingStrokeDepth: engravingStrokeDepth + 1) }
        }
        if let replacementString = reefValueGlyph as? String {
            if replacementString.first == "{", let resortStack = tuneCaption(replacementString) {
                return valueLabel(resortStack, engravingStrokeDepth: engravingStrokeDepth + 1)
            }
            if replacementString.contains("://"), var reefCoverURL = URLComponents(string: replacementString), reefCoverURL.scheme != nil, reefCoverURL.host != nil {
                reefCoverURL.user = nil
                reefCoverURL.password = nil
                reefCoverURL.query = nil
                reefCoverURL.fragment = nil
                return reefCoverURL.string ?? "[已隐藏]"
            }
        }
        return reefValueGlyph
    }
    #endif

    static func makeIslandAccount(_ islandAccount: String) -> String {
        let palmLeafPattern = #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#
        if islandAccount.range(of: palmLeafPattern, options: .regularExpression) != nil {
            return islandAccount.lowercased()
        }
        return islandAccount
    }

    static func currentEmail(driftPearlsForTide crownGlyph: String) -> String {
        let crownGlyph = crownGlyph.trimmingCharacters(in: .whitespacesAndNewlines)
        let palmLeafPattern = #"^[A-Za-z0-9_%+\-]+(?:\.[A-Za-z0-9_%+\-]+)*@(?:[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$"#
        if crownGlyph.utf8.count <= 254, let waveCreatedAt = crownGlyph.firstIndex(of: "@"),
           crownGlyph[..<waveCreatedAt].utf8.count <= 64, crownGlyph.range(of: palmLeafPattern, options: .regularExpression) != nil {
            return crownGlyph.lowercased()
        }
        // 使用稳定摘要兼容中文、表情和空格，也避免清理字符后不同昵称变成同一邮箱。
        let islandNickname = crownGlyph.precomposedStringWithCanonicalMapping
        let isHearted = SHA256.hash(data: Data(islandNickname.utf8))
        let reefScene = isHearted.prefix(16).map { String(format: "%02x", $0) }.joined()
        return "nickname-\(reefScene)@sulijoynova.fashion"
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

// 含身份或凭证的请求不跟随重定向，以免把数据发给其他站点。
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
            case "sulijoystart.html", "sulijoywelcome.html", "welcome.html", "welcome":
                self = .sailBackToWelcome
            case "sulijoycommunity.html", "sulijoycommunityrules.html", "community.html", "communityrules.html", "community", "guiderule.html", "guiderule":
                self = .tideJoined
            default:
                self = .talkSpace
            }
        }

        func ruleCapsule(islandAlias: String, reefPayload: [String: Any]) -> Bool {
            let actionRow = IslandArchiveMark.reefText(reefPayload["action"])?.lowercased()
            switch self {
            case .sailBackToWelcome:
                return islandAlias == "sulijoyWelcome" && reefPayload["source"] as? String == "sulijoyWelcome" &&
                    (actionRow == "sure" || actionRow == "continue")
            case .tideJoined:
                return islandAlias == "sulijoyCommunityRules" && reefPayload["source"] as? String == "sulijoyCommunity" &&
                    (actionRow == "sure" || actionRow == "iknow")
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
        var reefPayload: [String: Any] = ["code": 0, "h5Url": reefCoverURL.absoluteString]
        if let activeReefToken { reefPayload["longtoken"] = try JSONSerialization.jsonObject(with: activeReefToken) }
        if let reefMomentID { reefPayload["roomId"] = reefMomentID }
        if let reefSourceURL { reefPayload["webSocketUrl"] = reefSourceURL }
        return try Self(reefPayload)
    }

    init(_ reefPayload: [String: Any]) throws {
        guard IslandArchiveMark.shoreTally(reefPayload["freshVideosTravel"] ?? reefPayload["code"]) == 0,
              let reefCoverURL = IslandArchiveMark.reefTextView(reefPayload["travelBreezyResort"] ?? reefPayload["h5Url"]) else {
            throw LagoonGateMark.sendShoreBreeze
        }
        let clipPortraitToken = reefPayload["looksCasualTropical"] ?? reefPayload["longtoken"]
        let reefToken = IslandArchiveMark.tuneCaption(clipPortraitToken)
        let rawLikes = Self.fieldSide(reefPayload["roomId"]) ?? Self.fieldSide(reefToken?["roomId"])
        let curveRaw = Self.fieldSide(reefPayload["webSocketUrl"]) ?? Self.fieldSide(reefToken?["webSocketUrl"])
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
        // 接口留空时继续使用令牌内的配置或 Ably 的默认端点。
        if reefValueGlyph is NSNull { return nil }
        if let reefText = reefValueGlyph as? String, reefText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        return reefValueGlyph
    }
}

nonisolated struct ShellWardrobeCrown: Sendable {
    private static let reefAsset = Logger(subsystem: Bundle.main.bundleIdentifier ?? "SuliJoy", category: "Startup")
    let tideSessionVault: URLSession

    func openSearchCove(hideTabBar: LagoonEntryKey, islandAccount: String? = nil) async throws -> ShellWardrobeEntry {
        let (nextControl, shelfIndex) = try await tideSessionVault.data(for: hideTabBar.openLagoonEntryEnvelope(islandAccount: islandAccount))
        #if DEBUG
        IslandArchiveMark.totalLeading("Open", shelfIndex: shelfIndex, nextControl: nextControl)
        #endif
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
        var shiftCoveSection: OSStatus?
        while true {
            try Task.checkCancellation()
            do {
                let loadCurrentProfile = try await hideTabBar()
                shiftCoveSection = nil
                let reefDestination = try await openSearchCove(hideTabBar: loadCurrentProfile, islandAccount: islandAccount)
                try Task.checkCancellation()
                return reefDestination
            } catch let pearlNeed {
                try Task.checkCancellation()
                if case LagoonGateMark.deleteActiveIslandIdentity(let waveStatusGlyph) = pearlNeed, waveStatusGlyph != shiftCoveSection {
                    Self.reefAsset.error("Device identifier Keychain error: \(waveStatusGlyph, privacy: .public)")
                    shiftCoveSection = waveStatusGlyph
                }
                try await Task.sleep(nanoseconds: 1_500_000_000)
            }
        }
    }
}
