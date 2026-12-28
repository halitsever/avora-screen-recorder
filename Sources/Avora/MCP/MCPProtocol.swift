import Foundation

/// The Model Context Protocol (modelcontextprotocol.io) without its transport: one JSON-RPC
/// message in, at most one out. It answers both the revision of 2026-07-28, where every request
/// names its version, and the ones before it, which begin with "initialize".
struct MCPProtocol {
    static let modern = "2026-07-28"
    static let earlier = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"]
    static let instructions = """
        Avora records this Mac's screen and turns the recording into a finished video with automatic zooms. \
        Look for a window or display with list_capture_targets, record with start_recording and stop_recording, \
        and use export_video for other shapes and formats of the same recording. \
        A recording shows what is on the user's screen, so only record when they asked for it.
        """

    let version: String
    let call: (String, [String: Any]) -> MCPResult

    private static let meta = "io.modelcontextprotocol"

    private struct Refusal: Error {
        let code: Int
        let message: String
        var data: [String: Any]?
    }

    /// Whether answering may take long, so that other messages should not wait for it.
    static func isToolCall(_ line: Data) -> Bool {
        (try? JSONSerialization.jsonObject(with: line) as? [String: Any])?["method"] as? String == "tools/call"
    }

    /// nil when the message needs no answer.
    func reply(to line: Data) -> Data? {
        var id: Any = NSNull()
        do {
            guard let body = try? JSONSerialization.jsonObject(with: line) else { throw Refusal(code: -32700, message: "The message is not JSON") }
            guard let message = body as? [String: Any], message["jsonrpc"] as? String == "2.0" else {
                throw Refusal(code: -32600, message: "Send one JSON-RPC 2.0 message per line")
            }
            guard let method = message["method"] as? String else {
                if message["result"] != nil || message["error"] != nil { return nil }
                throw Refusal(code: -32600, message: "The message has no method")
            }
            // Notifications need no answer.
            guard let given = message["id"] else { return nil }
            guard given is String || given is NSNumber else { throw Refusal(code: -32600, message: "The id has to be text or a number") }
            id = given
            guard let params = (message["params"] ?? [String: Any]()) as? [String: Any] else {
                throw Refusal(code: -32602, message: "The parameters have to be an object")
            }
            return encode(["jsonrpc": "2.0", "id": id, "result": try answer(method, params)])
        } catch {
            let refusal = error as? Refusal ?? Refusal(code: -32603, message: error.localizedDescription)
            var body: [String: Any] = ["code": refusal.code, "message": refusal.message]
            body["data"] = refusal.data
            return encode(["jsonrpc": "2.0", "id": id, "error": body])
        }
    }

    private var serverInfo: [String: Any] {
        ["name": "avora", "title": "Avora", "version": version, "websiteUrl": "https://projects.halit.org/avora-screen-recorder/"]
    }

    private func answer(_ method: String, _ params: [String: Any]) throws -> [String: Any] {
        if method == "initialize" {
            let wanted = params["protocolVersion"] as? String
            return [
                "protocolVersion": Self.earlier.first { $0 == wanted } ?? Self.earlier[0],
                "capabilities": ["tools": [String: Any]()],
                "serverInfo": serverInfo,
                "instructions": Self.instructions,
            ]
        }
        let isModern = try readVersion(params["_meta"] as? [String: Any] ?? [:])
        func complete(_ result: [String: Any], kept: Bool = false) -> [String: Any] {
            guard isModern else { return result }
            var result = result
            result["resultType"] = "complete"
            result["_meta"] = ["\(Self.meta)/serverInfo": serverInfo]
            if kept {
                result["ttlMs"] = 3_600_000
                result["cacheScope"] = "public"
            }
            return result
        }
        switch method {
        case "server/discover" where isModern:
            return complete(["supportedVersions": [Self.modern] + Self.earlier, "capabilities": ["tools": [String: Any]()],
                             "instructions": Self.instructions], kept: true)
        case "ping" where !isModern:
            return [:]
        case "tools/list":
            return complete(["tools": MCPTool.all.map(\.schema)], kept: true)
        case "tools/call":
            guard let name = params["name"] as? String, let input = (params["arguments"] ?? [String: Any]()) as? [String: Any] else {
                throw Refusal(code: -32602, message: "Name a tool and give its arguments as an object")
            }
            guard let tool = MCPTool.named(name) else { throw Refusal(code: -32602, message: "Unknown tool: \(name.prefix(100))") }
            var result: MCPResult
            do {
                try tool.check(input)
                result = call(name, input)
            } catch {
                result = .failure(error.localizedDescription)
            }
            return complete(["content": [["type": "text", "text": result.text]], "isError": result.isError])
        default:
            throw Refusal(code: -32601, message: "Unknown method: \(method.prefix(100))")
        }
    }

    /// Whether a request is written in the modern revision. Older ones say no version after "initialize".
    private func readVersion(_ meta: [String: Any]) throws -> Bool {
        guard let version = meta["\(Self.meta)/protocolVersion"] else { return false }
        let supported = [Self.modern] + Self.earlier
        guard let version = version as? String, supported.contains(version) else {
            throw Refusal(code: -32022, message: "Unsupported protocol version", data: ["supported": supported, "requested": "\(version)"])
        }
        guard version == Self.modern else { return false }
        guard meta["\(Self.meta)/clientCapabilities"] is [String: Any] else {
            throw Refusal(code: -32602, message: "Give \(Self.meta)/clientCapabilities in _meta")
        }
        return true
    }

    private func encode(_ message: [String: Any]) -> Data? {
        try? JSONSerialization.data(withJSONObject: message, options: [.sortedKeys, .withoutEscapingSlashes])
    }
}
