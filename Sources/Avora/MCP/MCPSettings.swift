import AppKit
import SwiftUI

/// How an assistant is told to start Avora's MCP server.
enum MCPSetup {
    static func claudeCode(executable: String) -> String {
        "claude mcp add --scope user avora -- '\(executable.replacingOccurrences(of: "'", with: "'\\''"))' mcp"
    }

    static func json(executable: String) -> String {
        let config = ["mcpServers": ["avora": ["command": executable, "args": ["mcp"]] as [String: Any]]]
        let data = try? JSONSerialization.data(withJSONObject: config, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        return data.map { String(decoding: $0, as: UTF8.self) } ?? ""
    }

    /// macOS runs an app opened straight from Downloads at a path that changes every time.
    static func isTemporary(_ executable: String) -> Bool { executable.contains("/AppTranslocation/") }
}

/// The MCP tab of the settings window.
struct MCPSettings: View {
    @ObservedObject var preferences: Preferences
    private let executable = Bundle.main.executablePath ?? CommandLine.arguments[0]

    var body: some View {
        Form {
            Section("Model Context Protocol") {
                Toggle("Let AI assistants use Avora", isOn: $preferences.allowsAssistants)
                Text("Assistants such as Claude, Cursor and VS Code can then record this Mac's screen, read transcripts and export videos. Any app you run can connect while this is on. The menu bar always shows when Avora is recording.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if preferences.allowsAssistants {
                Section("Connect an Assistant") {
                    if MCPSetup.isTemporary(executable) {
                        Label("Move Avora to Applications and open it again first. macOS is running it from a temporary place.", systemImage: "exclamationmark.triangle")
                    } else {
                        SetupRow(title: "Claude Code", note: "Run this in Terminal.", text: MCPSetup.claudeCode(executable: executable))
                        SetupRow(title: "Claude Desktop, Cursor and others", note: "Add this to the app's MCP configuration file.", text: MCPSetup.json(executable: executable))
                    }
                }
                Section("What Assistants Can Do") {
                    ForEach(MCPTool.all, id: \.name) { tool in
                        LabeledContent(tool.title) { Text(tool.name).font(.system(.caption, design: .monospaced)) }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}

private struct SetupRow: View {
    let title: String
    let note: String
    let text: String
    @State private var isCopied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text(note).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button(isCopied ? "Copied" : "Copy") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text, forType: .string)
                    isCopied = true
                }
                .accessibilityLabel("Copy the setup for \(title)")
            }
            Text(text)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .task(id: isCopied) {
            guard isCopied else { return }
            try? await Task.sleep(for: .seconds(2))
            isCopied = false
        }
    }
}
