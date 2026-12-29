import Foundation

/// What a tool answers with. Failures are answers too, so the assistant can read them and act.
struct MCPResult: Equatable {
    var text: String
    var isError = false

    static func failure(_ text: String) -> MCPResult { MCPResult(text: text, isError: true) }

    /// `object` as JSON text.
    static func json(_ object: [String: Any]) -> MCPResult {
        let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        return MCPResult(text: data.map { String(decoding: $0, as: UTF8.self) } ?? "{}")
    }
}

struct MCPError: LocalizedError, Equatable {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}

/// One argument of a tool, described to the assistant and checked against what it sends.
struct MCPArgument {
    enum Kind {
        case text
        case choice([String])
        case number(ClosedRange<Double>)
        case integer(ClosedRange<Int>)
        case flag
    }

    let name: String
    let kind: Kind
    let description: String

    var schema: [String: Any] {
        var schema: [String: Any] = ["description": description]
        switch kind {
        case .text: schema["type"] = "string"
        case .choice(let values):
            schema["type"] = "string"
            schema["enum"] = values
        case .number(let range):
            schema["type"] = "number"
            schema["minimum"] = range.lowerBound
            schema["maximum"] = range.upperBound
        case .integer(let range):
            schema["type"] = "integer"
            schema["minimum"] = range.lowerBound
            schema["maximum"] = range.upperBound
        case .flag: schema["type"] = "boolean"
        }
        return schema
    }

    func check(_ value: Any) throws {
        let isFlag = (value as? NSNumber).map { CFGetTypeID($0) == CFBooleanGetTypeID() } ?? false
        let number = isFlag ? nil : (value as? NSNumber)?.doubleValue
        switch kind {
        case .text:
            guard value is String else { throw MCPError("\(name) has to be text.") }
        case .choice(let values):
            guard let text = value as? String, values.contains(text) else { throw MCPError("\(name) has to be one of: \(values.joined(separator: ", ")).") }
        case .number(let range):
            guard let number, range.contains(number) else {
                throw MCPError(String(format: "%@ has to be a number from %g to %g.", name, range.lowerBound, range.upperBound))
            }
        case .integer(let range):
            guard let number, number.rounded() == number, Double(range.lowerBound)...Double(range.upperBound) ~= number else {
                throw MCPError("\(name) has to be a whole number from \(range.lowerBound) to \(range.upperBound).")
            }
        case .flag:
            guard isFlag else { throw MCPError("\(name) has to be true or false.") }
        }
    }
}

struct MCPTool {
    let name: String
    let title: String
    let description: String
    var arguments: [MCPArgument] = []
    var isReadOnly = false
    var isDestructive = false

    var schema: [String: Any] {
        [
            "name": name,
            "title": title,
            "description": description,
            "inputSchema": [
                "type": "object",
                "properties": Dictionary(uniqueKeysWithValues: arguments.map { ($0.name, $0.schema) }),
                "additionalProperties": false,
            ] as [String: Any],
            "annotations": ["title": title, "readOnlyHint": isReadOnly, "destructiveHint": isDestructive, "openWorldHint": false] as [String: Any],
        ]
    }

    func check(_ input: [String: Any]) throws {
        for (name, value) in input.sorted(by: { $0.key < $1.key }) {
            guard let argument = arguments.first(where: { $0.name == name }) else {
                let known = arguments.map(\.name).joined(separator: ", ")
                throw MCPError(known.isEmpty ? "\(self.name) takes no arguments." : "\(self.name) has no argument \(name). It takes: \(known).")
            }
            try argument.check(value)
        }
    }

    static func named(_ name: String) -> MCPTool? { all.first { $0.name == name } }

    private static let recording = MCPArgument(name: "recording", kind: .text, description: "The id from list_recordings. Left out, the newest recording is used.")
    private static let coordinate = -100_000.0...100_000.0

    static let all: [MCPTool] = [
        MCPTool(name: "get_status", title: "See what Avora is doing",
                description: "Says whether Avora is idle, recording, paused or rendering, for how long, which sound and camera are recorded, whether macOS lets Avora record the screen, and how the last recording or export went, with the path of its video.",
                isReadOnly: true),
        MCPTool(name: "list_capture_targets", title: "List screens and windows",
                description: "Lists the displays and the open windows that start_recording can record, with their ids and their frames in points from the top left of the main display.",
                isReadOnly: true),
        MCPTool(name: "start_recording", title: "Start recording",
                description: "Starts recording a display, one window or an area. Without arguments it records the display under the mouse. Sound, camera and look follow the user's own settings. Tell the user before you start, and call stop_recording when done. The video zooms in on clicks of the Mac's mouse. If you click in apps or web pages yourself, call show_pointer before each click, or the video shows no pointer and no zooms.",
                arguments: [
                    MCPArgument(name: "display_id", kind: .integer(0...Int(UInt32.max)), description: "Record this display, from list_capture_targets."),
                    MCPArgument(name: "window_id", kind: .integer(0...Int(UInt32.max)), description: "Record only this window, from list_capture_targets."),
                    MCPArgument(name: "x", kind: .number(coordinate), description: "Left edge of an area to record, in points. Give x, y, width and height together."),
                    MCPArgument(name: "y", kind: .number(coordinate), description: "Top edge of the area."),
                    MCPArgument(name: "width", kind: .number(CaptureGeometry.minimumSize...100_000), description: "Width of the area."),
                    MCPArgument(name: "height", kind: .number(CaptureGeometry.minimumSize...100_000), description: "Height of the area."),
                ]),
        MCPTool(name: "show_pointer", title: "Show the pointer",
                description: "Moves the pointer drawn in the video to a spot and shows a click there, which the video zooms in on. It does not touch the Mac's mouse or click anything. Call it right before each click you make with a tool that does not move the Mac's mouse, such as a browser tool; it answers when the pointer has arrived.",
                arguments: [
                    MCPArgument(name: "x", kind: .number(coordinate), description: "In points from the left of the main display, like the frames of list_capture_targets. For a spot in a web page add window.screenX."),
                    MCPArgument(name: "y", kind: .number(coordinate), description: "In points from the top of the main display. For a spot in a web page add window.screenY + window.outerHeight - window.innerHeight."),
                    MCPArgument(name: "click", kind: .flag, description: "false only moves the pointer. Left out, it clicks."),
                ]),
        MCPTool(name: "pause_recording", title: "Pause recording", description: "Pauses the recording. The paused time is left out of the video."),
        MCPTool(name: "resume_recording", title: "Resume recording", description: "Goes on with a paused recording."),
        MCPTool(name: "stop_recording", title: "Stop recording",
                description: "Stops the recording, renders the video with the user's look and answers with its path. A long video goes on rendering after the answer; get_status then says when it is ready."),
        MCPTool(name: "discard_recording", title: "Discard recording",
                description: "Stops the recording in progress and deletes it without saving anything. This cannot be undone.", isDestructive: true),
        MCPTool(name: "list_recordings", title: "List recordings",
                description: "Lists the recordings Avora still keeps, newest first, with id, date, length and what was recorded. They are kept for 7 days and can be exported again in any format.",
                isReadOnly: true),
        MCPTool(name: "get_transcript", title: "Read a transcript",
                description: "What was said in a recording, as lines with start and end in seconds. Written on the Mac the first time it is asked for, which can take a while; call it again if it is not ready.",
                arguments: [recording]),
        MCPTool(name: "export_video", title: "Export a video",
                description: "Renders a recording to a new file in Movies/Avora and answers with its path. What is left out follows the user's settings, and edits made in the editor apply. A long video goes on rendering after the answer; get_status then says when it is ready.",
                arguments: [
                    recording,
                    MCPArgument(name: "preset", kind: .text, description: "Name of a look the user saved in Avora. The other arguments change it."),
                ] + exportSettings.map(\.argument) + [
                    MCPArgument(name: "background", kind: .text,
                                description: "Backdrop: \(BackgroundPreset.all.map(\.id).joined(separator: ", ")), wallpaper, color:RRGGBB or image:<path>."),
                ]),
        MCPTool(name: "open_in_editor", title: "Open in the editor",
                description: "Opens a recording in Avora's editor, so the user can cut it, change zooms and blur things themselves.",
                arguments: [recording]),
    ]

    /// Arguments of export_video that change one of the render settings each.
    static let exportSettings: [(argument: MCPArgument, key: String)] = [
        (MCPArgument(name: "format", kind: .choice(RenderSettings.Format.allCases.map(\.rawValue)), description: "h264 and hevc make an .mp4, prores a .mov. A gif has no sound, 15 fps and at most 960 pixels of width."), "format"),
        (MCPArgument(name: "aspect", kind: .choice(RenderSettings.Aspect.allCases.map(\.rawValue)), description: "Shape: auto as recorded, wide 16:9, square 1:1, classic 4:3, vertical 9:16, portrait 3:4, feed 4:5."), "aspect"),
        (MCPArgument(name: "resolution", kind: .choice(RenderSettings.Resolution.allCases.map(\.rawValue)), description: "source as recorded, uhd 4K, fullHD 1080p, hd 720p."), "resolution"),
        (MCPArgument(name: "quality", kind: .choice(RenderSettings.Quality.allCases.map(\.rawValue)), description: "studio is the largest file, web the smallest."), "quality"),
        (MCPArgument(name: "fps", kind: .integer(30...60), description: "Frames per second."), "fps"),
        (MCPArgument(name: "zoom", kind: .number(1.25...3), description: "How far clicks zoom in."), "zoom"),
        (MCPArgument(name: "motion_blur", kind: .number(0...1), description: "0 turns motion blur off."), "motionBlur"),
        (MCPArgument(name: "padding", kind: .number(0...0.25), description: "Space around the screen when there is a backdrop, as a share of the frame."), "padding"),
        (MCPArgument(name: "click_effect", kind: .choice(RenderSettings.ClickEffect.allCases.map(\.rawValue)), description: "What a click looks like."), "clickEffect"),
        (MCPArgument(name: "burn_captions", kind: .flag, description: "Draw captions into the video."), "burnsCaptions"),
        (MCPArgument(name: "save_subtitles", kind: .flag, description: "Save an .srt file next to the video."), "savesSubtitles"),
    ]
}
