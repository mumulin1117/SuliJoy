import Foundation

nonisolated struct SuliJoyBusinessConnection: Sendable {
    let channel: String
    let address: URL
    let expires: Date?

    static func resolve(_ destination: SuliJoyStartupDestination, session: URLSession) async throws -> Self? {
        guard !destination.invalidConnection else { throw SuliJoyStartupError.invalidConnection }
        guard let data = destination.token, var token = SuliJoyStartupJSON.object(
            String(decoding: data, as: UTF8.self)
        ) else {
            if destination.hasConnectionConfiguration { throw SuliJoyStartupError.invalidConnection }
            return nil
        }

        // 已签发的 TokenDetails 也可能带 keyName，只有缺少访问令牌时才走兑换。
        let issuedToken = SuliJoyStartupJSON.text(token["token"] ?? token["accessToken"], limit: 16_384)
        let signed = issuedToken == nil && (token["keyName"] != nil || token["mac"] != nil)
        if signed {
            guard let key = SuliJoyStartupJSON.text(token["keyName"], limit: 256),
                  key.range(of: #"^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$"#, options: .regularExpression) != nil,
                  SuliJoyStartupJSON.text(token["nonce"]) != nil, SuliJoyStartupJSON.text(token["mac"]) != nil,
                  let timestamp = milliseconds(token["timestamp"]), timestamp > 0 else {
                throw SuliJoyStartupError.invalidConnection
            }
            let fields: Set<String> = ["keyName", "nonce", "mac", "timestamp", "ttl", "capability", "clientId"]
            let url = URL(string: "https://main.realtime.ably.net/keys/\(key)/requestToken")!
            var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: token.filter { fields.contains($0.key) })
            let (reply, response) = try await session.data(for: request)
            #if DEBUG
            SuliJoyStartupJSON.logResponse("Ably requestToken", response: response, data: reply)
            #endif
            // 参考项目按 2xx 判断成功，Ably 签发新令牌时会返回 201。
            guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode), response.url == url,
                  reply.count <= 1_048_576,
                  let granted = SuliJoyStartupJSON.object(String(decoding: reply, as: UTF8.self)) else {
                throw SuliJoyStartupError.invalidConnection
            }
            token = granted
        }

        guard let access = SuliJoyStartupJSON.text(token["token"] ?? token["accessToken"], limit: 16_384),
              let permissions = SuliJoyStartupJSON.object(token["capability"]) as? [String: [String]],
              !permissions.isEmpty else {
            if signed || destination.roomID != nil || destination.socketURL != nil {
                throw SuliJoyStartupError.invalidConnection
            }
            return nil
        }
        let expiry = milliseconds(token["expires"]).map { Date(timeIntervalSince1970: Double($0) / 1000) }
        if signed || token["expires"] != nil {
            guard let expiry, expiry > Date() else { throw SuliJoyStartupError.invalidConnection }
        }
        let channel: String
        if let room = destination.roomID {
            guard validChannel(room), permissions.contains(where: { allows(room, resource: $0.key, operations: $0.value) }) else {
                throw SuliJoyStartupError.invalidConnection
            }
            channel = room
        } else {
            // 无房间配置时，只能使用兑换结果中唯一明确授予订阅权限的具体频道。
            let candidates = permissions.filter { validChannel($0.key) && canSubscribe($0.value) }
            guard expiry != nil, candidates.count == 1, let only = candidates.keys.first else { return nil }
            channel = only
        }
        var parts = URLComponents(string: destination.socketURL ?? "wss://main.realtime.ably.net/")
        guard parts?.scheme?.lowercased() == "wss", let host = parts?.host?.lowercased(),
              ["realtime.ably.net", "realtime.ably.io", "realtime.ably.com"].contains(where: {
                  host == $0 || host.hasSuffix("." + $0)
              }), parts?.user == nil, parts?.password == nil, parts?.fragment == nil,
              parts?.port == nil || parts?.port == 443 else {
            throw SuliJoyStartupError.invalidConnection
        }
        let reserved = ["key", "accesstoken", "format", "v", "resume", "recover"]
        let existing = (parts?.queryItems ?? []).filter { !reserved.contains($0.name.lowercased()) }
        parts?.queryItems = existing + [
            URLQueryItem(name: "accessToken", value: access),
            URLQueryItem(name: "format", value: "json"),
            URLQueryItem(name: "v", value: "2")
        ]
        guard let address = parts?.url else { throw SuliJoyStartupError.invalidConnection }
        return Self(channel: channel, address: address, expires: expiry)
    }

    fileprivate static func milliseconds(_ value: Any?) -> Int? {
        if let text = SuliJoyStartupJSON.text(value, limit: 32) { return Int(text) }
        return SuliJoyStartupJSON.integer(value)
    }

    private static func validChannel(_ channel: String) -> Bool {
        SuliJoyStartupJSON.text(channel, limit: 512) == channel && !channel.contains("*") && !channel.hasPrefix("[")
    }

    private static func canSubscribe(_ operations: [String]) -> Bool {
        operations.contains("subscribe") || operations.contains("*")
    }

    private static func allows(_ channel: String, resource: String, operations: [String]) -> Bool {
        guard canSubscribe(operations) else { return false }
        if resource == "*" || resource == "[*]*" { return true }
        let pattern = resource.split(separator: ":", omittingEmptySubsequences: false)
        let actual = channel.split(separator: ":", omittingEmptySubsequences: false)
        guard let last = pattern.last, last == "*" ? actual.count >= pattern.count : pattern.count == actual.count else { return false }
        return zip(pattern, actual).allSatisfy { $0 == "*" || $0 == $1 }
    }
}

@MainActor final class SuliJoyBusinessChannel {
    private let session: URLSession
    private let onState: (Bool) -> Void
    private let onMessage: ([String: Any], Int?) -> Void
    let connection: SuliJoyBusinessConnection
    private var task: Task<Void, Never>?
    private var socket: URLSessionWebSocketTask?
    private var generation = UUID()
    private var recentIDs: [String] = []
    private var authorizationRejected = false
    private(set) var subscribed = false
    var channel: String { connection.channel }

    private var canReconnect: Bool {
        guard !authorizationRejected else { return false }
        return connection.expires.map { $0 > Date() } ?? true
    }

    init(
        connection: SuliJoyBusinessConnection, session: URLSession,
        onState: @escaping (Bool) -> Void, onMessage: @escaping ([String: Any], Int?) -> Void
    ) {
        self.connection = connection
        self.session = session
        self.onState = onState
        self.onMessage = onMessage
    }

    func start() {
        guard task == nil, canReconnect else { return }
        let generation = UUID()
        self.generation = generation
        task = Task { [weak self] in
            await self?.run(generation)
        }
    }

    func stop() {
        generation = UUID()
        task?.cancel()
        task = nil
        socket?.cancel(with: .goingAway, reason: nil)
        socket = nil
        setSubscribed(false)
    }

    private func run(_ generation: UUID) async {
        defer {
            if self.generation == generation {
                task = nil
                setSubscribed(false)
            }
        }
        var failures = 0
        while self.generation == generation && !Task.isCancelled && canReconnect {
            do {
                try await listen(generation) { failures = 0 }
            } catch {
                guard self.generation == generation, !Task.isCancelled else { return }
                setSubscribed(false)
                guard canReconnect else { return }
                try? await Task.sleep(nanoseconds: UInt64(min(1 << failures, 30)) * 1_000_000_000)
                failures = min(failures + 1, 5)
            }
        }
    }

    private func listen(_ generation: UUID, onAttach: () -> Void) async throws {
        let socket = session.webSocketTask(with: connection.address)
        let channel = connection.channel
        socket.maximumMessageSize = 1_048_576
        self.socket = socket
        socket.resume()
        let timeout = Task {
            try await Task.sleep(nanoseconds: 15_000_000_000)
            socket.cancel(with: .goingAway, reason: nil)
        }
        let heartbeat = Task {
            while !Task.isCancelled {
                try await Task.sleep(nanoseconds: 25_000_000_000)
                let pongTimeout = Task {
                    try await Task.sleep(nanoseconds: 10_000_000_000)
                    socket.cancel(with: .goingAway, reason: nil)
                }
                defer { pongTimeout.cancel() }
                let received = await withCheckedContinuation { continuation in
                    socket.sendPing { error in continuation.resume(returning: error == nil) }
                }
                if !received {
                    socket.cancel(with: .goingAway, reason: nil)
                    return
                }
            }
        }
        defer {
            timeout.cancel()
            heartbeat.cancel()
            socket.cancel(with: .goingAway, reason: nil)
            if self.socket === socket { self.socket = nil }
        }
        var attachSent = false
        while self.generation == generation && !Task.isCancelled {
            let message = try await socket.receive()
            try Task.checkCancellation()
            guard self.generation == generation else { return }
            let data: Data
            switch message {
            case .data(let value): data = value
            case .string(let value): data = Data(value.utf8)
            @unknown default: continue
            }
            guard let frame = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let action = SuliJoyStartupJSON.integer(frame["action"]) else { continue }
            let frameChannel = frame["channel"] as? String
            #if DEBUG
            if action != 0 && action != 15 {
                let fields = frame.filter { ["action", "channel", "error"].contains($0.key) }
                SuliJoyStartupJSON.debugLog("Ably 帧", body: fields)
            }
            #endif
            switch action {
            case 4 where !attachSent:
                attachSent = true
                let attach = try JSONSerialization.data(withJSONObject: ["action": 10, "channel": channel])
                try await socket.send(.string(String(decoding: attach, as: UTF8.self)))
            case 11 where attachSent && !subscribed && frameChannel == channel:
                timeout.cancel()
                setSubscribed(true)
                onAttach()
            case 15 where subscribed && frameChannel == channel:
                let messages = frame["messages"] as? [[String: Any]] ?? []
                for (index, message) in messages.enumerated() {
                    let id = SuliJoyStartupJSON.text(message["id"]) ??
                        SuliJoyStartupJSON.text(frame["id"]).map { "\($0):\(index)" }
                    if let id, recentIDs.contains(id) { continue }
                    guard let payload = Self.decode(message) else {
                        #if DEBUG
                        let details = message.filter { ["id", "name", "encoding"].contains($0.key) }
                        SuliJoyStartupJSON.debugLog("Ably 消息解码失败", body: details)
                        #endif
                        continue
                    }
                    if let id { recentIDs = Array((recentIDs + [id]).suffix(256)) }
                    let timestamp = SuliJoyBusinessConnection.milliseconds(message["timestamp"] ?? frame["timestamp"])
                    #if DEBUG
                    var details: [String: Any] = ["channel": channel, "data": payload]
                    details["name"] = message["name"]
                    details["timestamp"] = timestamp
                    SuliJoyStartupJSON.debugLog("Ably 消息", body: details)
                    #endif
                    onMessage(payload, timestamp)
                    guard self.generation == generation else { return }
                }
            case 5, 6, 8, 9, 13:
                if action == 13, let frameChannel, frameChannel != channel { continue }
                if let error = frame["error"] as? [String: Any],
                   let code = SuliJoyStartupJSON.integer(error["code"]), (40140..<40150).contains(code) {
                    authorizationRejected = true
                }
                throw SuliJoyStartupError.invalidConnection
            default:
                break
            }
        }
    }

    private func setSubscribed(_ value: Bool) {
        guard subscribed != value else { return }
        subscribed = value
        onState(value)
    }

    private static func decode(_ message: [String: Any]) -> [String: Any]? {
        var value: Any? = message["data"]
        for encoding in (message["encoding"] as? String ?? "").split(separator: "/").reversed() {
            switch encoding {
            case "base64":
                guard let text = value as? String, let data = Data(base64Encoded: text) else { return nil }
                value = String(data: data, encoding: .utf8)
            case "json":
                value = SuliJoyStartupJSON.object(value)
            case "utf-8":
                break
            default:
                return nil
            }
        }
        return SuliJoyStartupJSON.object(value)
    }
}
