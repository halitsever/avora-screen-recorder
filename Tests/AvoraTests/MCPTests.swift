import AVFoundation
import Foundation
import Testing
import ZoomEngine
@testable import Avora

private let modernMeta: [String: Any] = [
    "io.modelcontextprotocol/protocolVersion": "2026-07-28", "io.modelcontextprotocol/clientCapabilities": [String: Any](),
]

private func ask(_ method: String, _ params: [String: Any] = [:], call: @escaping (String, [String: Any]) -> MCPResult = { _, _ in MCPResult(text: "ok") }) throws -> [String: Any] {
    let line = try JSONSerialization.data(withJSONObject: ["jsonrpc": "2.0", "id": 7, "method": method, "params": params])
    let reply = try #require(MCPProtocol(version: "9.9", call: call).reply(to: line))
    #expect(!reply.contains(0x0A))
    let message = try #require(try JSONSerialization.jsonObject(with: reply) as? [String: Any])
    #expect(message["id"] as? Int == 7)
    return message
}

private func result(_ message: [String: Any]) throws -> [String: Any] { try #require(message["result"] as? [String: Any]) }
private func code(_ message: [String: Any]) -> Int? { (message["error"] as? [String: Any])?["code"] as? Int }

struct MCPProtocolTests {
    @Test(arguments: [("2025-06-18", "2025-06-18"), ("2025-11-25", "2025-11-25"), ("1999-01-01", "2025-11-25")])
    func initializeAgreesOnAVersion(wanted: String, given: String) throws {
        let answer = try result(ask("initialize", ["protocolVersion": wanted]))
        #expect(answer["protocolVersion"] as? String == given)
        #expect((answer["serverInfo"] as? [String: Any])?["version"] as? String == "9.9")
    }

    @Test func modernClientsDiscoverTheServer() throws {
        let answer = try result(ask("server/discover", ["_meta": modernMeta]))
        #expect(answer["resultType"] as? String == "complete")
        #expect((answer["supportedVersions"] as? [String])?.first == "2026-07-28")
        #expect((answer["_meta"] as? [String: Any])?["io.modelcontextprotocol/serverInfo"] != nil)
    }

    @Test func anUnknownVersionIsRefusedWithTheKnownOnes() throws {
        var meta = modernMeta
        meta["io.modelcontextprotocol/protocolVersion"] = "2099-01-01"
        let message = try ask("tools/list", ["_meta": meta])
        #expect(code(message) == -32022)
        let data = (message["error"] as? [String: Any])?["data"] as? [String: Any]
        #expect((data?["supported"] as? [String])?.contains("2026-07-28") == true)
        #expect(data?["requested"] as? String == "2099-01-01")
    }

    @Test func modernRequestsHaveToSayTheirCapabilities() throws {
        #expect(code(try ask("tools/list", ["_meta": ["io.modelcontextprotocol/protocolVersion": "2026-07-28"]])) == -32602)
    }

    @Test func everyToolIsListedWithASchema() throws {
        let tools = try #require(try result(ask("tools/list"))["tools"] as? [[String: Any]])
        #expect(tools.compactMap { $0["name"] as? String } == MCPTool.all.map(\.name))
        #expect(Set(MCPTool.all.map(\.name)).count == MCPTool.all.count)
        for tool in tools { #expect((tool["inputSchema"] as? [String: Any])?["type"] as? String == "object") }
    }

    @Test func callsReachTheApp() throws {
        let answer = try result(ask("tools/call", ["name": "export_video", "arguments": ["format": "gif"]]) { name, input in
            MCPResult(text: "\(name) \(input["format"] ?? "")")
        })
        #expect((answer["content"] as? [[String: Any]])?.first?["text"] as? String == "export_video gif")
        #expect(answer["isError"] as? Bool == false)
    }

    @Test func wrongArgumentsAreAnAnswerAndNeverReachTheApp() throws {
        let answer = try result(ask("tools/call", ["name": "export_video", "arguments": ["format": "avi"]]) { _, _ in
            Issue.record("called")
            return MCPResult(text: "")
        })
        #expect(answer["isError"] as? Bool == true)
    }

    @Test func protocolMistakesGetTheirCodes() throws {
        #expect(code(try ask("resources/list")) == -32601)
        #expect(code(try ask("tools/call", ["name": "nope"])) == -32602)
        #expect(code(try ask("tools/call", ["name": "get_status", "arguments": [1]])) == -32602)
        let server = MCPProtocol(version: "1") { _, _ in MCPResult(text: "") }
        let broken = try #require(server.reply(to: Data("{".utf8)))
        #expect(String(decoding: broken, as: UTF8.self).contains("-32700"))
        #expect(server.reply(to: Data(#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#.utf8)) == nil)
    }
}

struct MCPArgumentTests {
    @Test(arguments: [
        ["fps": 24], ["fps": 30.5], ["fps": true], ["zoom": 9], ["burn_captions": 1], ["burn_captions": "true"], ["recording": 3], ["output": "/etc/hosts"],
    ] as [[String: any Sendable]])
    func unfitArgumentsAreRefused(input: [String: any Sendable]) throws {
        #expect(throws: MCPError.self) { try MCPTool.named("export_video")!.check(input) }
    }

    @Test func aRecordingTargetIsOneThing() throws {
        #expect(try MCPActions.target([:]) == .pointer)
        #expect(try MCPActions.target(["window_id": 12]) == .window(12))
        #expect(try MCPActions.target(["display_id": 1]) == .display(1))
        #expect(try MCPActions.target(["x": -10, "y": 20, "width": 300, "height": 200]) == .area(CGRect(x: -10, y: 20, width: 300, height: 200)))
        #expect(throws: MCPError.self) { try MCPActions.target(["x": 1, "y": 2]) }
        #expect(throws: MCPError.self) { try MCPActions.target(["window_id": 1, "display_id": 1]) }
    }
}

private func freshPreferences() -> Preferences { Preferences(defaults: UserDefaults(suiteName: "avora-mcp-\(UUID().uuidString)")!) }

private func makeRecording(_ name: String, in root: URL) throws -> RecordingFolder {
    let folder = RecordingFolder(url: root.appending(path: name, directoryHint: .isDirectory))
    try FileManager.default.createDirectory(at: folder.cursors, withIntermediateDirectories: true)
    try Data().write(to: folder.video)
    try JSONEncoder().encode(InputLog(sourceSize: CGSize(width: 1000, height: 600), pointPixelScale: 1, duration: 12)).write(to: folder.log)
    return folder
}

/// Two plain frames, enough for the exporter.
private func writeVideo(to url: URL) async throws {
    try? FileManager.default.removeItem(at: url)
    let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
    let input = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 320, AVVideoHeightKey: 192])
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: nil)
    writer.add(input)
    writer.startWriting()
    writer.startSession(atSourceTime: .zero)
    for second in 0..<2 {
        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(nil, 320, 192, kCVPixelFormatType_32BGRA, nil, &buffer)
        while !input.isReadyForMoreMediaData { try await Task.sleep(for: .milliseconds(5)) }
        adaptor.append(try #require(buffer), withPresentationTime: CMTime(value: CMTimeValue(second), timescale: 1))
    }
    input.markAsFinished()
    await writer.finishWriting()
}

@MainActor
struct MCPActionsTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: "avora-mcp-\(UUID().uuidString)", directoryHint: .isDirectory)

    private func actions(allowed: Bool = true, open: @escaping (RecordingFolder) -> Void = { _ in }) -> MCPActions {
        let preferences = freshPreferences()
        preferences.allowsAssistants = allowed
        return MCPActions(controller: RecordingController(), preferences: preferences, root: root,
                          newVideo: { [root] in root.appending(path: "video.\($0)") }, openEditor: open)
    }

    @Test func assistantsStayOutUntilLetIn() async {
        #expect(!freshPreferences().allowsAssistants)
        #expect(await actions(allowed: false).run("get_status", [:]) == .failure(MCPCommand.off))
        #expect(await !actions().run("get_status", [:]).isError)
    }

    @Test func recordingsAreListedAndOpenedByID() async throws {
        _ = try makeRecording("one", in: root)
        var opened: [String] = []
        let actions = actions { opened.append($0.id) }
        let list = await actions.run("list_recordings", [:])
        #expect(list.text.contains(#""recording" : "one""#) && list.text.contains(#""seconds" : 12"#))
        #expect(await !actions.run("open_in_editor", ["recording": "one"]).isError)
        #expect(opened == ["one"])
    }

    @Test(arguments: ["../one", "/", "", "two"])
    func anIDNeverLeavesTheRecordings(id: String) async throws {
        _ = try makeRecording("one", in: root)
        #expect(await actions { _ in Issue.record("opened") }.run("open_in_editor", ["recording": id]).isError)
    }

    @Test func aSavedTranscriptIsReadAsItIs() async throws {
        let folder = try makeRecording("one", in: root)
        try folder.save(RecordingEdits(captions: [Caption(start: 1, end: 2.5, text: "Merhaba")]))
        let answer = await actions().run("get_transcript", [:])
        #expect(!answer.isError && answer.text.contains("Merhaba") && answer.text.contains("2.5"))
    }

    @Test func aFailedExportIsAnAnswer() async throws {
        _ = try makeRecording("one", in: root)
        let actions = actions()
        #expect(await actions.run("export_video", ["format": "gif"]).isError)
        #expect(!actions.isWorking)
        #expect(await actions.run("get_status", [:]).text.contains("failed"))
    }

    @Test func aFinishedExportSaysSo() async throws {
        let folder = try makeRecording("one", in: root)
        try await writeVideo(to: folder.video)
        let answer = await actions().run("export_video", ["format": "gif"])
        #expect(!answer.isError && answer.text.contains(#""state" : "done""#))
        #expect(FileManager.default.fileExists(atPath: root.appending(path: "video.gif").path))
    }

    @Test func aPointerNeedsARecordingAndASpot() async {
        let idle = await actions().run("show_pointer", ["x": 10, "y": 10])
        #expect(idle.isError && idle.text.contains("Nothing is being recorded"))
        let nowhere = await actions().run("show_pointer", ["x": 10])
        #expect(nowhere.isError && nowhere.text.contains("needs x and y"))
    }

    @Test func nothingToStopIsAnError() async {
        for tool in ["stop_recording", "pause_recording", "resume_recording", "discard_recording"] { #expect(await actions().run(tool, [:]).isError) }
    }

    @Test func exportsStartFromTheUsersLook() throws {
        let preferences = freshPreferences()
        preferences.settings.zoom = 3
        preferences.settings.aspect = .square
        preferences.savePreset(named: "Tall")
        preferences.settings.zoom = 2
        let style = try MCPActions.style(["aspect": "vertical", "fps": 30, "burn_captions": true, "background": "sky"], preferences: preferences)
        #expect(style.aspect == .vertical && style.fps == 30 && style.burnsCaptions && style.zoomScale == 2 && style.background.id == "sky")
        #expect(try MCPActions.style(["preset": "Tall"], preferences: preferences).zoomScale == 3)
        #expect(throws: MCPError.self) { try MCPActions.style(["preset": "Wide"], preferences: preferences) }
        #expect(throws: MCPError.self) { try MCPActions.style(["background": "nope"], preferences: preferences) }
    }

    @Test func numbersStayShortInJSON() {
        #expect(MCPResult.json(["a": MCPActions.rounded(0.1699)]).text.contains(": 0.17\n"))
        #expect(MCPResult.json(["a": MCPActions.rounded(-1440)]).text.contains(": -1440\n"))
    }

    @Test func anExportNeverReplacesAVideo() throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let url = root.appending(path: "Avora 1.mp4")
        #expect(MCPActions.unused(url) == url)
        try Data().write(to: url)
        #expect(MCPActions.unused(url).lastPathComponent == "Avora 1 2.mp4")
    }
}

struct MCPSocketTests {
    // Socket paths are limited to about 100 characters.
    private let path = "/tmp/avora-\(UUID().uuidString.prefix(8)).sock"

    /// The call blocks until the server, in this same process, answers. On a shared Swift thread it
    /// could hold the very one the answer needs, which hung on machines with few cores.
    private func call(_ tool: String, _ text: String = "") async -> MCPResult {
        await withCheckedContinuation { done in
            DispatchQueue.global().async { [path] in done.resume(returning: MCPCommand.callApp(tool, ["text": text], path: path)) }
        }
    }

    @Test func callsGoThroughTheSocket() async throws {
        let server = MCPServer(path: path) { tool, input in MCPResult(text: "\(tool) \(input["text"] ?? "")", isError: true) }
        try server.start()
        defer { server.stop() }
        let long = String(repeating: "ş\n", count: 60_000)
        #expect(await call("echo", long) == MCPResult(text: "echo \(long)", isError: true))
        let mode = try FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? Int
        #expect(mode == 0o600)
    }

    @Test func aStoppedServerIsGoneAndCanStartAgain() async throws {
        let server = MCPServer(path: path) { _, _ in MCPResult(text: "hi") }
        try server.start()
        server.stop()
        #expect(!FileManager.default.fileExists(atPath: path))
        #expect(throws: MCPSocket.Failure.self) { try MCPSocket.connect(to: path) }
        try server.start()
        defer { server.stop() }
        #expect(await call("x").text == "hi")
    }

    @Test func aSecondCopyLeavesTheFirstItsSocket() async throws {
        let first = MCPServer(path: path) { _, _ in MCPResult(text: "first") }
        try first.start()
        defer { first.stop() }
        #expect(throws: MCPSocket.Failure.self) { try MCPServer(path: path) { _, _ in MCPResult(text: "second") }.start() }
        #expect(await call("x").text == "first")
    }

    @Test func aSocketLeftByACrashIsReplaced() async throws {
        let left = try MCPSocket.listen(at: path)
        close(left)
        let server = MCPServer(path: path) { _, _ in MCPResult(text: "new") }
        try server.start()
        defer { server.stop() }
        #expect(await call("x").text == "new")
    }
}

struct MCPSetupTests {
    @Test func theCommandSurvivesSpacesAndQuotes() {
        #expect(MCPSetup.claudeCode(executable: "/Applications/It's Avora.app/Avora")
            == #"claude mcp add --scope user avora -- '/Applications/It'\''s Avora.app/Avora' mcp"#)
    }

    @Test func theConfigurationIsJSON() throws {
        let object = try JSONSerialization.jsonObject(with: Data(MCPSetup.json(executable: "/A/Avora").utf8)) as? [String: [String: [String: Any]]]
        #expect(object?["mcpServers"]?["avora"]?["command"] as? String == "/A/Avora")
    }

    @Test func translocatedAppsAreNoticed() {
        #expect(MCPSetup.isTemporary("/private/var/folders/x/AppTranslocation/1/d/Avora.app/Contents/MacOS/Avora"))
        #expect(!MCPSetup.isTemporary("/Applications/Avora.app/Contents/MacOS/Avora"))
    }
}
