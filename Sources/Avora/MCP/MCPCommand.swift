import AppKit

/// `Avora mcp` is what an assistant starts: it speaks MCP over stdin and stdout and hands tool
/// calls to the app. macOS ties Screen Recording to the app that asks, so the assistant's own
/// child process could not record.
enum MCPCommand {
    static let off = "Avora does not let assistants in yet. Ask the user to turn on \"Let AI assistants use Avora\" in Avora's Settings, under MCP."
    /// Longer than the app takes to answer, even while it renders (see MCPActions.patience).
    static let timeout = 60

    static func run() -> Never {
        let server = MCPProtocol(version: AppVersion.current) { callApp($0, $1) }
        let output = NSLock()
        let calls = DispatchGroup()
        let send = { (line: Data) in
            guard var reply = server.reply(to: line) else { return }
            reply.append(0x0A)
            output.withLock { FileHandle.standardOutput.write(reply) }
        }
        while let text = readLine() {
            guard !text.allSatisfy(\.isWhitespace) else { continue }
            let line = Data(text.utf8)
            if MCPProtocol.isToolCall(line) {
                DispatchQueue.global(qos: .userInitiated).async(group: calls) { send(line) }
            } else {
                send(line)
            }
        }
        calls.wait()
        exit(0)
    }

    static func callApp(_ tool: String, _ arguments: [String: Any], path: String = MCPSocket.path) -> MCPResult {
        guard let socket = (try? MCPSocket.connect(to: path)) ?? launchedApp(path) else {
            return .failure(isAllowed ? "Avora is not running and could not be opened. Ask the user to open it." : off)
        }
        defer { close(socket) }
        MCPSocket.setTimeout(timeout, on: socket)
        guard MCPSocket.send(["tool": tool, "arguments": arguments], to: socket), let answer = MCPSocket.receive(from: socket),
              let text = answer["text"] as? String
        else { return .failure("Avora did not answer. It may be waiting for the user in a dialog. Check with get_status before trying again.") }
        return MCPResult(text: text, isError: answer["isError"] as? Bool ?? false)
    }

    private static var isAllowed: Bool { UserDefaults.standard.bool(forKey: Preferences.assistantsKey) }

    /// Opens the app in the background and waits for its socket. Only when assistants are let in.
    private static func launchedApp(_ path: String) -> Int32? {
        let app = Bundle.main.bundleURL
        guard isAllowed, app.pathExtension == "app" else { return nil }
        #if APP_STORE
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        NSWorkspace.shared.openApplication(at: app, configuration: configuration)
        #else
        let open = Process()
        open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        open.arguments = ["-g", app.path]
        open.standardOutput = FileHandle.nullDevice
        guard (try? open.run()) != nil else { return nil }
        #endif
        for _ in 0..<75 {
            usleep(200_000)
            if let socket = try? MCPSocket.connect(to: path) { return socket }
        }
        return nil
    }
}
