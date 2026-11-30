import CoreFoundation
import CryptoKit
import Foundation
import OSLog
import Security

nonisolated enum SuliJoyStartupError: Error {
    case invalidResponse, invalidConnection
    case deviceStorage(OSStatus)
}

nonisolated struct SuliJoyStartupIdentity: Sendable {
    static let appID = "41395785"
    static let faceOrigin = "https://server.sulijoynova.fashion"
    static let openPath = "/sunny3/wardrobe/pattern/styling"
    static let receiptURL = URL(string: "https://suil.cl159hzy.link/sulijoy/suresucuss")!
    static let pushKey = "sulijoy.startup.pushToken"
    private static let deviceKey = "sulijoy.startup.deviceID"
    @MainActor private static var sessionDeviceID: String?
    let deviceID: String
    let version: String
    let pushToken: String?

    @MainActor static func current() throws -> Self {
        let defaults = UserDefaults.standard
        let deviceID = try sessionDeviceID ?? persistentDeviceID()
        sessionDeviceID = deviceID
        return Self(
            deviceID: deviceID,
            version: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0",
            pushToken: defaults.string(forKey: pushKey)
        )
    }

    private static func persistentDeviceID() throws -> String {
        //设备号
    return "seufhiuheg"
        let item: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: deviceKey,
            kSecAttrAccount as String: appID
        ]
        if let stored = try readDeviceID(item) { return stored }

        // 首次写入成功后再使用新设备号请求 Open。
        let deviceID = UUID().uuidString + appID
        var attributes = item
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        attributes[kSecValueData as String] = Data(deviceID.utf8)
        let status = SecItemAdd(attributes as CFDictionary, nil)
        if status == errSecDuplicateItem {
            guard let stored = try readDeviceID(item) else { throw SuliJoyStartupError.deviceStorage(errSecItemNotFound) }
            return stored
        }
        guard status == errSecSuccess else { throw SuliJoyStartupError.deviceStorage(status) }
        return deviceID
    }

    private static func readDeviceID(_ item: [String: Any]) throws -> String? {
        var query = item
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var value: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &value)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw SuliJoyStartupError.deviceStorage(status) }
        guard let data = value as? Data, let stored = String(data: data, encoding: .utf8),
              stored.hasSuffix(appID), UUID(uuidString: String(stored.dropLast(appID.count))) != nil else {
            throw SuliJoyStartupError.deviceStorage(errSecDecode)
        }
        return stored
    }

    func openRequest(account: String? = nil) throws -> URLRequest {
        let url = URL(string: Self.faceOrigin + Self.openPath)!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Self.appID, forHTTPHeaderField: "wardrobeCasualHarbor")
        request.setValue(version, forHTTPHeaderField: "travelFashionSharing")
        request.setValue(deviceID, forHTTPHeaderField: "outfitVoiceEvents")
        var body: [String: String] = [:]
        if let pushToken { body["brightLifestyleEnsemble"] = pushToken }
        if let account = SuliJoyStartupJSON.text(account, limit: 1020), account.utf16.count <= 254 {
            body["sunnyCharmReactions"] = account
        }
        request.httpBody = try JSONEncoder().encode(body)
        return request
    }

    func loginURL(entry: URL, showLogin: Bool) -> URL? {
        var components = URLComponents(url: entry, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "appId", value: Self.appID),
            URLQueryItem(name: "appVersion", value: version),
            URLQueryItem(name: "deviceId", value: deviceID),
            URLQueryItem(name: "lang", value: Locale.preferredLanguages.first ?? "en")
        ]
        if let pushToken {
            components?.queryItems?.append(URLQueryItem(name: "pushToken", value: pushToken))
        }
        components?.fragment = showLogin ? "/login" : "/"
        return components?.url
    }
}

nonisolated enum SuliJoyStartupJSON {
    static func text(_ value: Any?, limit: Int = 8192) -> String? {
        guard let raw = value as? String, raw.utf8.count <= limit else { return nil }
        let result = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !result.isEmpty, result.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
        return result
    }

    static func object(_ value: Any?) -> [String: Any]? {
        if let object = value as? [String: Any] { return object }
        if let value = value as? String, value.utf8.count <= 1_048_576 {
            return try? JSONSerialization.jsonObject(with: Data(value.utf8)) as? [String: Any]
        }
        return nil
    }

    static func integer(_ value: Any?) -> Int? {
        guard let number = value as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID() else { return nil }
        return Int(exactly: number.doubleValue)
    }

    #if DEBUG
    private static let privateLogFields: Set<String> = [
        "apikey", "authorization", "brightcommunitybreezy", "brightlifestyleensemble", "clientsecret",
        "connectionkey", "consentactionrail", "cookie", "deviceno", "deviceid", "email", "jwt", "keyname",
        "mac", "nonce", "outfitvoiceevents", "password", "sessionid", "setcookie", "signature", "sunnycharmreactions"
    ]

    static func logResponse(_ label: String, response: URLResponse, data: Data) {
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        let label = "\(label) HTTP \(status)"
        if data.count <= 1_048_576, let body = try? JSONSerialization.jsonObject(with: data) {
            debugLog(label, body: body)
        } else {
            print("[SuliJoy] \(label) [非 JSON 或响应过大，共 \(data.count) 字节]")
        }
    }

    static func debugLog(_ label: String, body: Any) {
        let safeBody = redactLogValue(body, depth: 0)
        guard let data = try? JSONSerialization.data(
            withJSONObject: safeBody, options: [.sortedKeys, .fragmentsAllowed, .withoutEscapingSlashes]
        ) else { return }
        let text = String(decoding: data, as: UTF8.self)
        let preview = text.prefix(8_192)
        let suffix = preview.count < text.count ? " …[已截断]" : ""
        print("[SuliJoy] \(label) \(preview)\(suffix)")
    }

    private static func redactLogValue(_ value: Any, depth: Int) -> Any {
        guard depth < 16 else { return "[已截断]" }
        if let fields = value as? [String: Any] {
            return fields.reduce(into: [String: Any]()) { result, field in
                let key = field.key.lowercased().filter { $0.isLetter || $0.isNumber }
                // 保留 longtoken 的字段结构，便于区分签名请求和已签发令牌。
                if key == "longtoken" || key == "lookscasualtropical" {
                    result[field.key] = Self.object(field.value).map { redactLogValue($0, depth: depth + 1) } ?? "[已隐藏]"
                } else if privateLogFields.contains(key) || key.hasSuffix("token") {
                    result[field.key] = "[已隐藏]"
                } else {
                    result[field.key] = redactLogValue(field.value, depth: depth + 1)
                }
            }
        }
        if let items = value as? [Any] {
            return items.map { redactLogValue($0, depth: depth + 1) }
        }
        if let string = value as? String {
            if string.first == "{", let fields = object(string) {
                return redactLogValue(fields, depth: depth + 1)
            }
            if string.contains("://"), var url = URLComponents(string: string), url.scheme != nil, url.host != nil {
                url.user = nil
                url.password = nil
                url.query = nil
                url.fragment = nil
                return url.string ?? "[已隐藏]"
            }
        }
        return value
    }
    #endif

    static func accountIdentifier(_ account: String) -> String {
        let emailPattern = #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#
        if account.range(of: emailPattern, options: .regularExpression) != nil {
            return account.lowercased()
        }
        return account
    }

    static func registrationEmail(for nickname: String) -> String {
        let nickname = nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailPattern = #"^[A-Za-z0-9_%+\-]+(?:\.[A-Za-z0-9_%+\-]+)*@(?:[A-Za-z0-9](?:[A-Za-z0-9\-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$"#
        if nickname.utf8.count <= 254, let at = nickname.firstIndex(of: "@"),
           nickname[..<at].utf8.count <= 64, nickname.range(of: emailPattern, options: .regularExpression) != nil {
            return nickname.lowercased()
        }
        // 使用稳定摘要兼容中文、表情和空格，也避免清理字符后不同昵称变成同一邮箱。
        let canonicalNickname = nickname.precomposedStringWithCanonicalMapping
        let digest = SHA256.hash(data: Data(canonicalNickname.utf8))
        let suffix = digest.prefix(16).map { String(format: "%02x", $0) }.joined()
        return "nickname-\(suffix)@sulijoynova.fashion"
    }

    static func https(_ value: Any?) -> URL? {
        guard let value = text(value), let parts = URLComponents(string: value),
              parts.scheme?.lowercased() == "https", let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil, parts.port == nil || parts.port == 443 else { return nil }
        return parts.url
    }

    static func browserURL(_ value: Any?) -> URL? {
        guard let value = text(value), var parts = URLComponents(string: value),
              let scheme = parts.scheme?.lowercased(), let host = parts.host?.lowercased(), !host.isEmpty,
              parts.user == nil, parts.password == nil else { return nil }
        let isAppStore = host == "apps.apple.com" || host == "itunes.apple.com"
        switch scheme {
        case "https":
            guard parts.port == nil || parts.port == 443 else { return nil }
        case "http":
            guard parts.port == nil || parts.port == 80 else { return nil }
        case "itms-apps":
            guard isAppStore, parts.port == nil else { return nil }
        default:
            return nil
        }
        parts.scheme = scheme
        if isAppStore {
            parts.scheme = "itms-apps"
            parts.port = nil
        }
        return parts.url
    }

    static func sameOrigin(_ first: URL, _ second: URL) -> Bool {
        guard let a = https(first.absoluteString), let b = https(second.absoluteString) else { return false }
        return a.host?.lowercased() == b.host?.lowercased()
    }
}

// 含身份或凭证的请求不跟随重定向，以免把数据发给其他站点。
nonisolated final class SuliJoyStartupTransport: NSObject, URLSessionTaskDelegate, Sendable {
    static func session() -> URLSession {
        URLSession(configuration: .ephemeral, delegate: SuliJoyStartupTransport(), delegateQueue: nil)
    }

    func urlSession(
        _ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}

nonisolated struct SuliJoyStartupDestination: Sendable {
    enum Page: String, Sendable {
        case welcome, community, web

        init(url: URL) {
            switch url.lastPathComponent.lowercased() {
            case "sulijoystart.html", "sulijoywelcome.html", "welcome.html", "welcome":
                self = .welcome
            case "sulijoycommunity.html", "sulijoycommunityrules.html", "community.html", "communityrules.html", "community", "guiderule.html", "guiderule":
                self = .community
            default:
                self = .web
            }
        }

        func accepts(handler: String, body: [String: Any]) -> Bool {
            let action = SuliJoyStartupJSON.text(body["action"])?.lowercased()
            switch self {
            case .welcome:
                return handler == "sulijoyWelcome" && body["source"] as? String == "sulijoyWelcome" &&
                    (action == "sure" || action == "continue")
            case .community:
                return handler == "sulijoyCommunityRules" && body["source"] as? String == "sulijoyCommunity" &&
                    (action == "sure" || action == "iknow")
            case .web:
                return false
            }
        }
    }

    let url: URL
    let token: Data?
    let roomID: String?
    let socketURL: String?
    let invalidConnection: Bool
    var page: Page { Page(url: url) }
    var hasConnectionConfiguration: Bool { token != nil || roomID != nil || socketURL != nil || invalidConnection }

    func redirected(to url: URL) throws -> Self {
        var body: [String: Any] = ["code": 0, "h5Url": url.absoluteString]
        if let token { body["longtoken"] = try JSONSerialization.jsonObject(with: token) }
        if let roomID { body["roomId"] = roomID }
        if let socketURL { body["webSocketUrl"] = socketURL }
        return try Self(body)
    }

    init(_ body: [String: Any]) throws {
        guard SuliJoyStartupJSON.integer(body["freshVideosTravel"] ?? body["code"]) == 0,
              let url = SuliJoyStartupJSON.https(body["travelBreezyResort"] ?? body["h5Url"]) else {
            throw SuliJoyStartupError.invalidResponse
        }
        let rawToken = body["looksCasualTropical"] ?? body["longtoken"]
        let tokenObject = SuliJoyStartupJSON.object(rawToken)
        let rawRoom = Self.connectionField(body["roomId"]) ?? Self.connectionField(tokenObject?["roomId"])
        let rawSocket = Self.connectionField(body["webSocketUrl"]) ?? Self.connectionField(tokenObject?["webSocketUrl"])
        self.url = url
        roomID = SuliJoyStartupJSON.text(rawRoom, limit: 512)
        socketURL = SuliJoyStartupJSON.text(rawSocket)
        invalidConnection = (rawToken != nil && !(rawToken is NSNull) && tokenObject == nil) ||
            (rawRoom != nil && roomID == nil) || (rawSocket != nil && socketURL == nil)
        if let tokenObject, !tokenObject.isEmpty {
            token = try JSONSerialization.data(withJSONObject: tokenObject, options: .sortedKeys)
        } else {
            token = nil
        }
    }

    private static func connectionField(_ value: Any?) -> Any? {
        // 接口留空时继续使用令牌内的配置或 Ably 的默认端点。
        if value is NSNull { return nil }
        if let text = value as? String, text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        return value
    }
}

nonisolated struct SuliJoyStartupAPI: Sendable {
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "SuliJoy", category: "Startup")
    let session: URLSession

    func open(identity: SuliJoyStartupIdentity, account: String? = nil) async throws -> SuliJoyStartupDestination {
        let (data, response) = try await session.data(for: identity.openRequest(account: account))
        #if DEBUG
        SuliJoyStartupJSON.logResponse("Open", response: response, data: data)
        #endif
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode),
              data.count <= 1_048_576,
              let body = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw SuliJoyStartupError.invalidResponse
        }
        return try SuliJoyStartupDestination(body)
    }

    func retryOpen(
        account: String? = nil, identity: @Sendable () async throws -> SuliJoyStartupIdentity
    ) async throws -> SuliJoyStartupDestination {
        var lastStorageError: OSStatus?
        while true {
            try Task.checkCancellation()
            do {
                let currentIdentity = try await identity()
                lastStorageError = nil
                let destination = try await open(identity: currentIdentity, account: account)
                try Task.checkCancellation()
                return destination
            } catch {
                try Task.checkCancellation()
                if case SuliJoyStartupError.deviceStorage(let status) = error, status != lastStorageError {
                    Self.logger.error("Device identifier Keychain error: \(status, privacy: .public)")
                    lastStorageError = status
                }
                try await Task.sleep(nanoseconds: 1_500_000_000)
            }
        }
    }
}
