import AppKit
import ScreenCaptureKit
import ZoomEngine

/// Runs the tools of MCPTool in the app.
@MainActor
final class MCPActions {
    /// How long a call waits for a render. Some assistants give up on a call after a minute.
    var patience: TimeInterval = 45

    private let controller: RecordingController
    private let preferences: Preferences
    private let root: URL
    private let newVideo: (String) throws -> URL
    private let openEditor: (RecordingFolder) -> Void

    /// Something slow that one call starts and a later one may ask about.
    private final class Job {
        let key: String
        var progress = 0.0
        var result: Result<[String: Any], Error>?

        init(key: String) { self.key = key }
    }

    private var job: Job?
    var isWorking: Bool { job.map { $0.result == nil } ?? false }

    init(controller: RecordingController, preferences: Preferences, root: URL = RawRecordings.root,
         newVideo: @escaping (String) throws -> URL = { try RecordingFolder.newMovieURL(fileExtension: $0) }, openEditor: @escaping (RecordingFolder) -> Void) {
        self.controller = controller
        self.preferences = preferences
        self.root = root
        self.newVideo = newVideo
        self.openEditor = openEditor
    }

    func run(_ name: String, _ input: [String: Any]) async -> MCPResult {
        do {
            // Turning the setting off also ends calls that were already on their way.
            guard preferences.allowsAssistants else { throw MCPError(MCPCommand.off) }
            guard let tool = MCPTool.named(name) else { throw MCPError("Avora has no tool \(name).") }
            try tool.check(input)
            return .json(try await answer(name, input))
        } catch let error as SCStreamError where error.code == .userDeclined {
            return .failure(PermissionError.screenRecording.localizedDescription)
        } catch {
            return .failure(error.localizedDescription)
        }
    }

    private func answer(_ name: String, _ input: [String: Any]) async throws -> [String: Any] {
        switch name {
        case "get_status": return status()
        case "list_capture_targets": return try await targets()
        case "start_recording": return try await start(input)
        case "show_pointer": return try await showPointer(input)
        case "pause_recording": return try setPaused(true)
        case "resume_recording": return try setPaused(false)
        case "stop_recording": return try await stop()
        case "discard_recording":
            guard case .recording = controller.state else { throw MCPError("Nothing is being recorded.") }
            await controller.discard(restart: false)
            return ["discarded": true]
        case "list_recordings":
            let folders = RawRecordings.finished(in: root).prefix(50)
            return ["recordings": await Task.detached { folders.map(Self.describe) }.value]
        case "get_transcript": return try await transcript(try recording(input))
        case "export_video": return try await export(input)
        case "open_in_editor":
            let folder = try recording(input)
            openEditor(folder)
            return ["opened": folder.id]
        default: throw MCPError("Avora has no tool \(name).")
        }
    }

    // MARK: Recording

    private func status() -> [String: Any] {
        var status: [String: Any] = [
            "microphone": preferences.microphoneID != nil, "system_audio": preferences.recordsSystemAudio, "camera": preferences.cameraID != nil,
            "screen_recording_permission": CGPreflightScreenCaptureAccess(),
        ]
        switch controller.state {
        case .idle: status["state"] = "idle"
        case .starting: status["state"] = "starting"
        case .recording(let timer):
            status["state"] = timer.isPaused ? "paused" : "recording"
            status["recorded_seconds"] = Self.rounded(timer.elapsed())
        case .rendering(let progress):
            status["state"] = "rendering"
            status["progress"] = Self.rounded(progress)
        }
        if let last = controller.lastSaved { status["last_recording"] = ["recording": last.folder.id, "video": last.video.path] }
        if let job {
            var entry: [String: Any] = ["task": job.key]
            switch job.result {
            case nil:
                entry["state"] = "working"
                entry["progress"] = Self.rounded(job.progress)
            case .success(let result):
                entry["state"] = "done"
                // A transcript is long, and get_transcript has it.
                if result["video"] != nil { entry["result"] = result }
            case .failure(let error):
                entry["state"] = "failed"
                entry["error"] = error.localizedDescription
            }
            status["last_task"] = entry
        }
        return status
    }

    private func targets() async throws -> [String: Any] {
        let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
        let frame = { (rect: CGRect) in ["x": rect.minX, "y": rect.minY, "width": rect.width, "height": rect.height].mapValues(Self.rounded) }
        let windows = content.windows.filter {
            $0.windowLayer == 0 && $0.frame.width >= CaptureGeometry.minimumSize && $0.frame.height >= CaptureGeometry.minimumSize
                && $0.owningApplication?.processID != ProcessInfo.processInfo.processIdentifier
        }
        return [
            "displays": content.displays.map { display -> [String: Any] in
                ["display_id": Int(display.displayID), "is_main": display.displayID == CGMainDisplayID(), "frame": frame(CGDisplayBounds(display.displayID))]
            },
            "windows": windows.map { window -> [String: Any] in
                ["window_id": Int(window.windowID), "app": window.owningApplication?.applicationName ?? "", "title": window.title ?? "", "frame": frame(window.frame)]
            },
        ]
    }

    enum Target: Equatable {
        case pointer
        case display(CGDirectDisplayID)
        case window(CGWindowID)
        case area(CGRect)
    }

    nonisolated static func target(_ input: [String: Any]) throws -> Target {
        let display = (input["display_id"] as? NSNumber)?.uint32Value, window = (input["window_id"] as? NSNumber)?.uint32Value
        let sides = ["x", "y", "width", "height"].compactMap { (input[$0] as? NSNumber)?.doubleValue }
        guard sides.isEmpty || sides.count == 4 else { throw MCPError("An area needs x, y, width and height together.") }
        guard [display != nil, window != nil, !sides.isEmpty].filter({ $0 }).count <= 1 else {
            throw MCPError("Give a display_id, a window_id or an area, not more than one of them.")
        }
        if let display { return .display(display) }
        if let window { return .window(window) }
        return sides.isEmpty ? .pointer : .area(CGRect(x: sides[0], y: sides[1], width: sides[2], height: sides[3]))
    }

    private func start(_ input: [String: Any]) async throws -> [String: Any] {
        let wanted = try Self.target(input)
        guard controller.state == .idle else { throw MCPError("Avora is busy. get_status says with what.") }
        let target: CaptureTarget
        switch wanted {
        case .pointer: target = try await .current()
        case .display(let id): target = try await .display(id)
        case .window(let id):
            target = try await .window(id)
            WindowTracker.owner(of: id).flatMap(NSRunningApplication.init(processIdentifier:))?.activate()
        case .area(let area): target = try await .area(area)
        }
        try await catchingErrors { await controller.start(reusing: target) }
        guard case .recording = controller.state else { throw MCPError("The recording did not start.") }
        return ["state": "recording", "width": Int(target.pixelSize.width), "height": Int(target.pixelSize.height)]
    }

    /// Answers once the pointer is there, so the assistant's own click comes right after it.
    private func showPointer(_ input: [String: Any]) async throws -> [String: Any] {
        guard let x = (input["x"] as? NSNumber)?.doubleValue, let y = (input["y"] as? NSNumber)?.doubleValue else { throw MCPError("show_pointer needs x and y.") }
        guard case .recording(let timer) = controller.state else { throw MCPError("Nothing is being recorded.") }
        guard !timer.isPaused else { throw MCPError("The recording is paused.") }
        let clicks = input["click"] as? Bool ?? true
        guard controller.showPointer(at: CGPoint(x: x, y: y), clicks: clicks) else {
            throw MCPError("That point is outside the recording. list_capture_targets has the frames of displays and windows.")
        }
        try? await Task.sleep(for: .seconds(PointerTrack.glide))
        return ["x": Self.rounded(x), "y": Self.rounded(y), "clicked": clicks]
    }

    private func setPaused(_ paused: Bool) throws -> [String: Any] {
        guard case .recording(let timer) = controller.state else { throw MCPError("Nothing is being recorded.") }
        if timer.isPaused != paused { controller.togglePause() }
        return ["state": paused ? "paused" : "recording", "recorded_seconds": Self.rounded(timer.elapsed())]
    }

    private func stop() async throws -> [String: Any] {
        let key = "stop_recording"
        if job?.key != key || job?.result != nil {
            guard case .recording = controller.state else { throw MCPError("Nothing is being recorded.") }
        }
        return try await work(key) { [self] _ in
            var saved: RecordingController.Saved?
            // Finder and the editor would cover what the assistant is doing.
            try await catchingErrors { saved = await controller.stop(quietly: true) }
            guard let saved else { throw MCPError("The recording was not saved.") }
            var answer: [String: Any] = ["recording": saved.folder.id, "video": saved.video.path]
            if let log = try? JSONDecoder().decode(InputLog.self, from: Data(contentsOf: saved.folder.log)) {
                let clicks = log.clicks.filter(\.isDown).count
                answer["clicks"] = clicks
                if clicks == 0 { answer["note"] = "No clicks were recorded, so the video has no zooms. If you clicked without moving the Mac's mouse, call show_pointer before each click next time." }
            }
            return answer
        }
    }

    /// Errors go back to the assistant; an alert would wait for a user who may not be looking.
    private func catchingErrors(_ body: () async -> Void) async throws {
        let alert = controller.onError
        var failure: Error?
        controller.onError = { failure = $0 }
        defer { controller.onError = alert }
        await body()
        if let failure { throw failure }
    }

    // MARK: Finished recordings

    private func recording(_ input: [String: Any]) throws -> RecordingFolder {
        let all = RawRecordings.finished(in: root)
        guard let id = input["recording"] as? String else {
            guard let latest = all.first else { throw MCPError("There are no recordings. They are kept for 7 days.") }
            return latest
        }
        // Looked up in the list, so an id can never lead to another folder.
        guard let folder = all.first(where: { $0.id == id }) else { throw MCPError("There is no recording \(id). list_recordings has the ids.") }
        return folder
    }

    nonisolated static func describe(_ folder: RecordingFolder) -> [String: Any] {
        let exists = { (url: URL) in FileManager.default.fileExists(atPath: url.path) }
        let edits = folder.loadEdits()
        var entry: [String: Any] = [
            "recording": folder.id, "microphone": exists(folder.microphone), "system_audio": exists(folder.systemAudio), "camera": exists(folder.camera),
            "edited": edits != nil, "transcribed": edits?.captions != nil,
        ]
        if let created = try? folder.url.resourceValues(forKeys: [.creationDateKey]).creationDate { entry["created"] = created.formatted(.iso8601) }
        if let log = try? JSONDecoder().decode(InputLog.self, from: Data(contentsOf: folder.log)) {
            entry["seconds"] = rounded(edits?.clipList(duration: log.duration).outputDuration ?? log.duration)
            entry["width"] = Int(log.sourceSize.width)
            entry["height"] = Int(log.sourceSize.height)
        }
        return entry
    }

    private func transcript(_ folder: RecordingFolder) async throws -> [String: Any] {
        let answer = { (captions: [Caption]) -> [String: Any] in
            ["recording": folder.id, "lines": captions.map { ["start": Self.rounded($0.start), "end": Self.rounded($0.end), "text": $0.text] as [String: Any] }]
        }
        if let captions = folder.loadEdits()?.captions { return answer(captions) }
        let locale = preferences.settings.captionLocale
        return try await work("get_transcript \(folder.id)") { _ in
            let captions = try await Captioner.transcribe(folder, locale: locale)
            // Read again, since the editor may have saved something meanwhile.
            var edits = folder.loadEdits() ?? RecordingEdits()
            if edits.captions == nil {
                edits.captions = captions
                try folder.save(edits)
            }
            return answer(edits.captions ?? captions)
        }
    }

    private func export(_ input: [String: Any]) async throws -> [String: Any] {
        let folder = try recording(input)
        let style = try Self.style(input, preferences: preferences)
        guard !isWorking else { throw MCPError("Avora is still working on something else. get_status says when it is done.") }
        let video = Self.unused(try newVideo(style.format.fileExtension))
        return try await work("export_video \(video.lastPathComponent)") { job in
            try await Exporter.export(folder, to: video, style: style) { value in
                Task { @MainActor in job.progress = value }
            }
            return ["recording": folder.id, "video": video.path]
        }
    }

    /// The user's look, or a saved one, with what the assistant asked for on top.
    static func style(_ input: [String: Any], preferences: Preferences) throws -> OutputStyle {
        var settings = preferences.settings, background = preferences.background
        if let name = input["preset"] as? String {
            guard let preset = preferences.presets.first(where: { $0.name == name }) else {
                let names = preferences.presets.map(\.name).joined(separator: ", ")
                throw MCPError(names.isEmpty ? "The user has not saved any presets." : "There is no preset \(name). There are: \(names).")
            }
            settings = preset.settings
            background = .named(preset.backgroundID)
        }
        for (argument, key) in MCPTool.exportSettings {
            guard let value = input[argument.name] else { continue }
            let text = if case .flag = argument.kind { (value as? Bool == true) ? "true" : "false" } else { "\(value)" }
            guard let changed = settings.setting("\(key)=\(text)") else { throw MCPError("Avora can't use \(text) for \(argument.name).") }
            settings = changed
        }
        if let id = input["background"] as? String {
            background = .named(id)
            guard background.id != BackgroundPreset.defaultID || id == BackgroundPreset.defaultID else {
                throw MCPError("There is no background \(id). Use color:RRGGBB, image:<path>, wallpaper or one of: \(BackgroundPreset.all.map(\.id).joined(separator: ", ")).")
            }
        }
        if Distribution.isAppStore, case let .image(url) = background.fill, !FileManager.default.isReadableFile(atPath: url.path) {
            throw MCPError("macOS does not let Avora read \(url.path). Put the picture in the Movies folder, or ask the user to pick it in Avora.")
        }
        return OutputStyle(settings: settings, background: background)
    }

    /// Movie names go by the second, and an export replaces the file it writes to.
    nonisolated static func unused(_ url: URL) -> URL {
        let name = url.deletingPathExtension().lastPathComponent
        var candidate = url, number = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = url.deletingLastPathComponent().appending(path: "\(name) \(number).\(url.pathExtension)")
            number += 1
        }
        return candidate
    }

    // MARK: Slow work

    /// Runs `body` and waits for it as long as an assistant would. Asking for the same work
    /// again waits for the one already running.
    private func work(_ key: String, _ body: @escaping @MainActor (Job) async throws -> [String: Any]) async throws -> [String: Any] {
        let current: Job
        if let job, job.result == nil {
            guard job.key == key else { throw MCPError("Avora is still working on something else. get_status says when it is done.") }
            current = job
        } else {
            current = Job(key: key)
            job = current
            Task {
                do { current.result = .success(try await body(current)) } catch { current.result = .failure(error) }
            }
        }
        let deadline = Date().addingTimeInterval(patience)
        while current.result == nil, Date() < deadline { try? await Task.sleep(for: .milliseconds(100)) }
        guard let result = current.result else {
            return ["state": "working", "next": key.hasPrefix("get_transcript") ? "Call get_transcript again in a while." : "Call get_status until last_task is done; it has the path of the video."]
        }
        return try result.get().merging(["state": "done"]) { own, _ in own }
    }

    /// Two decimals, as a decimal number so that JSON does not spell out 0.17000000000000001.
    nonisolated static func rounded(_ value: Double) -> NSDecimalNumber {
        NSDecimalNumber(value: Int((value * 100).rounded())).multiplying(byPowerOf10: -2)
    }
}
