import AVFoundation
import AppKit
import SwiftUI

enum SettingsPane: String, CaseIterable, Identifiable {
    case sound, camera, look, cursor, captions, export, mcp

    var id: Self { self }

    var title: String {
        switch self {
        case .sound: "Sound"
        case .camera: "Camera"
        case .look: "Look"
        case .cursor: "Cursor & Zoom"
        case .captions: "Captions & Keys"
        case .export: "Export"
        case .mcp: "MCP"
        }
    }

    var symbol: String {
        switch self {
        case .sound: "waveform"
        case .camera: "video"
        case .look: "photo.on.rectangle"
        case .cursor: "cursorarrow.motionlines"
        case .captions: "captions.bubble"
        case .export: "square.and.arrow.up"
        case .mcp: "network"
        }
    }
}

struct SettingsView: View {
    static let size = CGSize(width: 700, height: 540)

    @ObservedObject var preferences: Preferences
    @State var pane = SettingsPane.sound
    @Namespace private var highlight

    private var settings: Binding<RenderSettings> { $preferences.settings }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider().overlay(Palette.border)
            VStack(alignment: .leading, spacing: 0) {
                Text(pane.title).font(.system(size: 17, weight: .semibold))
                    .padding(.horizontal, 20).frame(height: 52)
                    .accessibilityAddTraits(.isHeader)
                if showsPreview {
                    PreviewStage(preset: preferences.background, mode: .screen, look: preferences.settings, showsCamera: preferences.cameraID != nil)
                        .frame(height: 190)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 4)
                }
                Form { content }
                    .formStyle(.grouped)
                    .scrollContentBackground(.hidden)
                    // A new pane starts at its top.
                    .id(pane)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .background(Palette.background)
        .foregroundStyle(Palette.foreground)
        .tint(Palette.accent)
        .preferredColorScheme(.dark)
    }

    /// Changes to the look show right above the controls that make them.
    private var showsPreview: Bool {
        switch pane {
        case .look, .cursor: true
        case .camera: preferences.cameraID != nil
        case .sound, .captions, .export, .mcp: false
        }
    }

    private var sidebar: some View {
        VStack(spacing: 2) {
            ForEach(SettingsPane.allCases) { item in
                Button { pane = item } label: {
                    HStack(spacing: 9) {
                        Image(systemName: item.symbol).font(.system(size: 13)).frame(width: 20)
                            .foregroundStyle(pane == item ? Palette.accentBright : Palette.muted)
                        Text(item.title).font(.system(size: 13, weight: pane == item ? .medium : .regular)).lineLimit(1)
                            .foregroundStyle(pane == item ? Palette.foreground : Palette.muted)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 8).frame(height: 32)
                    .background {
                        if pane == item {
                            RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.1)).matchedGeometryEffect(id: "pane", in: highlight)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(pane == item ? .isSelected : [])
            }
            Spacer()
            Text("Avora \(AppVersion.current)").font(.caption).foregroundStyle(Palette.muted)
                .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8)
        }
        .padding(.horizontal, 10).padding(.bottom, 14)
        // Below the window buttons.
        .padding(.top, 52)
        .frame(width: 188)
        .background(Palette.surface.opacity(0.6))
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: pane)
    }

    @ViewBuilder private var content: some View {
        switch pane {
        case .sound: SoundSection(preferences: preferences)
        case .camera: CameraSection(preferences: preferences)
        case .look:
            BackdropSection(preferences: preferences)
            if preferences.background.fill != .none { FrameSection(settings: settings) }
        case .cursor:
            MotionSection(settings: settings)
            CursorSection(settings: settings)
        case .captions:
            CaptionSection(preferences: preferences)
            KeyboardSection(settings: settings)
        case .export:
            VideoSection(settings: settings)
            AfterRecordingSection(preferences: preferences)
            PresetsSection(preferences: preferences)
            Section {
                LabeledContent("All look and export settings") {
                    Button("Restore Defaults") { preferences.settings = RenderSettings() }
                        .disabled(preferences.settings == RenderSettings())
                }
            }
        case .mcp: MCPSettings(preferences: preferences)
        }
    }
}

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let preferences: Preferences
    private var window: NSWindow?

    init(preferences: Preferences) {
        self.preferences = preferences
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.setActivationPolicy(.regular)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        DockPresence.windowWillClose(notification)
    }

    private func makeWindow() -> NSWindow {
        let content = NSHostingView(rootView: SettingsView(preferences: preferences))
        // The sidebar runs up behind the window buttons.
        content.safeAreaRegions = []
        let window = NSWindow(contentRect: CGRect(origin: .zero, size: SettingsView.size),
                              styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
        window.title = "Avora Settings"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = Palette.backgroundColor
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = content
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }
}

/// Avora shows a Dock icon only while one of its windows is open.
enum DockPresence {
    @MainActor
    static func windowWillClose(_ notification: Notification) {
        let closing = notification.object as? NSWindow
        let othersOpen = NSApp.windows.contains { $0 !== closing && $0.isVisible && $0.canBecomeMain }
        NSApp.setActivationPolicy(othersOpen ? .regular : .accessory)
    }
}

private struct SoundSection: View {
    @ObservedObject var preferences: Preferences
    @State private var microphones = MicrophoneRecorder.devices

    var body: some View {
        Section {
            Picker("Microphone", selection: $preferences.microphoneID) {
                Text("Off").tag(String?.none)
                ForEach(microphones, id: \.uniqueID) { Text($0.localizedName).tag(String?.some($0.uniqueID)) }
            }
            if preferences.microphoneID != nil {
                Picker("Voice", selection: $preferences.settings.voice) {
                    Text("As recorded").tag(VoicePreset.off)
                    Text("Even level").tag(VoicePreset.standard)
                    Text("Clear, without background noise").tag(VoicePreset.clear)
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVCaptureDevice.wasConnectedNotification)) { _ in microphones = MicrophoneRecorder.devices }
        .onReceive(NotificationCenter.default.publisher(for: AVCaptureDevice.wasDisconnectedNotification)) { _ in microphones = MicrophoneRecorder.devices }
        Section {
            Toggle("Record system audio", isOn: $preferences.recordsSystemAudio)
        } footer: {
            Text("Your voice and the Mac's sound are kept apart and mixed on export.").font(.caption).foregroundStyle(.secondary)
        }
    }
}

private struct KeyboardSection: View {
    @Binding var settings: RenderSettings

    var body: some View {
        Section {
            Toggle("Show keyboard shortcuts", isOn: asking($settings.showsShortcuts))
            Toggle("Note when you type", isOn: asking($settings.notesTyping))
        } header: {
            Text("Keyboard")
        } footer: {
            Text("Lets the editor speed up typing. Avora notes when you type, never what. Both need \(KeystrokeRecorder.permission) access.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }

    /// Turning either on asks macOS for the access it needs.
    private func asking(_ value: Binding<Bool>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue }, set: { on in
            value.wrappedValue = on
            if on { KeystrokeRecorder.requestAccess() }
        })
    }
}

private struct AfterRecordingSection: View {
    @ObservedObject var preferences: Preferences

    var body: some View {
        Section("After Recording") {
            Picker("Finished video", selection: $preferences.afterRecording) {
                Text("Show in Finder").tag(Preferences.AfterRecording.reveal)
                Text("Copy to clipboard").tag(Preferences.AfterRecording.copy)
                Text("Show and copy").tag(Preferences.AfterRecording.revealAndCopy)
            }
            Toggle("Open the editor", isOn: $preferences.opensEditorAfterRecording)
        }
    }
}

/// Which camera to record and how its bubble looks in the video.
private struct CameraSection: View {
    @ObservedObject var preferences: Preferences
    @State private var cameras = CameraRecorder.devices

    var body: some View {
        Section {
            Picker("Camera", selection: $preferences.cameraID) {
                Text("Off").tag(String?.none)
                ForEach(cameras, id: \.uniqueID) { Text($0.localizedName).tag(String?.some($0.uniqueID)) }
            }
            if preferences.cameraID != nil {
                Toggle("Show a preview while recording", isOn: $preferences.showsCameraPreview)
                CameraLookRows(look: $preferences.settings.camera)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: AVCaptureDevice.wasConnectedNotification)) { _ in cameras = CameraRecorder.devices }
        .onReceive(NotificationCenter.default.publisher(for: AVCaptureDevice.wasDisconnectedNotification)) { _ in cameras = CameraRecorder.devices }
    }
}
