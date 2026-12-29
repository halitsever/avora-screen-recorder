import AVFoundation
import SwiftUI

/// Counts how often the window was opened, so the preview can play its opening each time.
final class WindowOpening: ObservableObject {
    @Published var count = 0
}

struct MainView: View {
    static let width: CGFloat = 400

    @ObservedObject var controller: RecordingController
    @ObservedObject var preferences: Preferences
    @ObservedObject var opening: WindowOpening
    let openVideos: () -> Void
    let openSettings: () -> Void
    /// Space the window buttons take at the top; the header shares it.
    var titlebarHeight: CGFloat = 32

    /// The backdrop under the mouse, tried on before it is picked.
    @State private var tried: BackgroundPreset?

    var body: some View {
        VStack(spacing: 12) {
            PreviewStage(preset: tried ?? preferences.background, mode: preferences.captureMode, look: preferences.settings,
                         showsCamera: preferences.cameraID != nil, state: controller.state, opening: opening.count)
            BackdropStrip(preferences: preferences, tried: $tried)
            HStack(spacing: 8) {
                ModePicker(mode: $preferences.captureMode)
                SourceButtons(preferences: preferences)
            }
            .disabled(controller.state != .idle)
            .opacity(controller.state == .idle ? 1 : 0.4)
            RecordControl(controller: controller, mode: preferences.captureMode)
        }
        .padding(.horizontal, 12).padding(.bottom, 12)
        .padding(.top, titlebarHeight + 6)
        .overlay(alignment: .top) { header }
        .frame(width: Self.width)
        .background(alignment: .top) { glow }
        .background(Palette.background)
        .foregroundStyle(Color(white: 0.93))
        .preferredColorScheme(.dark)
        .animation(.easeOut(duration: 0.2), value: controller.state == .idle)
    }

    /// The backdrop's own colors spill softly into the window.
    private var glow: some View {
        let preset = tried ?? preferences.background
        return Image(nsImage: BackgroundThumbnails.image(for: preset, size: CGSize(width: 376, height: 235)))
            .resizable()
            .frame(height: 300)
            .blur(radius: 60)
            .opacity(preset.fill == .none ? 0 : 0.4)
            .id(preset.id)
            .transition(.opacity)
            .animation(.easeOut(duration: 0.35), value: preset.id)
            .accessibilityHidden(true)
    }

    /// Shares the title bar with the window buttons.
    private var header: some View {
        HStack(spacing: 2) {
            Spacer()
            HeaderButton(title: "Open Videos Folder", symbol: "folder", action: openVideos)
            HeaderButton(title: "Settings", symbol: "gearshape", action: openSettings)
        }
        .overlay { Text("avora").font(Brand.wordmarkFont(size: 14)).accessibilityAddTraits(.isHeader) }
        .padding(.horizontal, 10)
        .frame(height: titlebarHeight + 4)
    }
}

private struct HeaderButton: View {
    let title: String
    let symbol: String
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(isHovered ? 0.95 : 0.6))
                .frame(width: 26, height: 24)
                .background(.white.opacity(isHovered ? 0.1 : 0), in: RoundedRectangle(cornerRadius: 6))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .help(title)
        .accessibilityLabel(title)
    }
}

/// Every backdrop in one row that swells under the mouse like the Dock. Moving over one tries it
/// on in the preview, a click keeps it.
private struct BackdropStrip: View {
    @ObservedObject var preferences: Preferences
    @Binding var tried: BackgroundPreset?
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @State private var mouse: CGFloat?

    /// A color, picture or wallpaper picked in Settings comes last.
    private var presets: [BackgroundPreset] {
        let current = preferences.background
        return BackgroundPreset.all.contains(current) ? BackgroundPreset.all : BackgroundPreset.all + [current]
    }

    var body: some View {
        GeometryReader { proxy in
            let step = proxy.size.width / CGFloat(presets.count)
            HStack(spacing: 0) {
                ForEach(Array(presets.enumerated()), id: \.element.id) { index, preset in
                    dot(preset, size: size(at: (CGFloat(index) + 0.5) * step, step: step)).frame(width: step, height: proxy.size.height)
                }
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let point):
                    mouse = point.x
                    let preset = presets[min(max(Int(point.x / step), 0), presets.count - 1)]
                    if tried != preset { tried = preset }
                case .ended:
                    mouse = nil
                    tried = nil
                }
            }
            .animation(.spring(response: 0.25, dampingFraction: 0.75), value: mouse)
        }
        .frame(height: 30)
    }

    private func size(at center: CGFloat, step: CGFloat) -> CGFloat {
        guard let mouse, !reducesMotion else { return 19 }
        return 19 + 9 * max(0, 1 - abs(mouse - center) / (step * 2))
    }

    private func dot(_ preset: BackgroundPreset, size: CGFloat) -> some View {
        let isSelected = preset.id == preferences.backgroundID
        return Button { preferences.backgroundID = preset.id } label: {
            Image(nsImage: BackgroundThumbnails.image(for: preset, size: CGSize(width: 28, height: 28)))
                .resizable()
                .overlay { if preset.fill == .none { Image(systemName: "nosign").font(.system(size: size * 0.55)).foregroundStyle(.white.opacity(0.7)) } }
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(.white.opacity(0.18), lineWidth: 0.5))
                .frame(width: size, height: size)
                .padding(2.5)
                .overlay(Circle().strokeBorder(isSelected ? .white : .clear, lineWidth: 1.5))
                .fixedSize()
        }
        .buttonStyle(.plain)
        .help(preset.name)
        .accessibilityLabel("\(preset.name) backdrop")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ModePicker: View {
    @Binding var mode: CaptureMode
    @Namespace private var highlight

    private let entries: [(mode: CaptureMode, title: String, symbol: String)] = [
        (.screen, "Screen", "display"), (.window, "Window", "macwindow"), (.area, "Area", "rectangle.dashed"),
    ]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(entries, id: \.mode) { entry in
                Button { mode = entry.mode } label: {
                    VStack(spacing: 4) {
                        Image(systemName: entry.symbol).font(.system(size: 15)).frame(height: 17)
                        Text(entry.title).font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.white.opacity(mode == entry.mode ? 1 : 0.6))
                    .frame(maxWidth: .infinity).frame(height: 46)
                    .background {
                        if mode == entry.mode {
                            RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.14)).matchedGeometryEffect(id: "mode", in: highlight)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Record \(entry.title)")
                .accessibilityAddTraits(mode == entry.mode ? .isSelected : [])
            }
        }
        .padding(3)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 11))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: mode)
    }
}

/// Microphone, the Mac's own sound and camera, one click away.
private struct SourceButtons: View {
    @ObservedObject var preferences: Preferences

    var body: some View {
        HStack(spacing: 2) {
            deviceMenu("Microphone", symbol: "mic", selection: $preferences.microphoneID, devices: { MicrophoneRecorder.devices })
            Button { preferences.recordsSystemAudio.toggle() } label: {
                SourceIcon(symbol: preferences.recordsSystemAudio ? "speaker.wave.2.fill" : "speaker.slash", isOn: preferences.recordsSystemAudio)
            }
            .buttonStyle(.plain)
            .help(preferences.recordsSystemAudio ? "The Mac's sound is recorded" : "The Mac's sound is off")
            .accessibilityLabel("System audio")
            .accessibilityValue(preferences.recordsSystemAudio ? "On" : "Off")
            deviceMenu("Camera", symbol: "video", selection: $preferences.cameraID, devices: { CameraRecorder.devices })
        }
        .padding(3)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 11))
    }

    private func deviceMenu(_ title: String, symbol: String, selection: Binding<String?>, devices: @escaping () -> [AVCaptureDevice]) -> some View {
        let isOn = selection.wrappedValue != nil
        return Menu {
            Picker(title, selection: selection) {
                Text("Off").tag(String?.none)
                ForEach(devices(), id: \.uniqueID) { Text($0.localizedName).tag(String?.some($0.uniqueID)) }
            }
            .pickerStyle(.inline)
        } label: {
            SourceIcon(symbol: isOn ? "\(symbol).fill" : "\(symbol).slash", isOn: isOn)
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(isOn ? "\(title) is on" : "\(title) is off")
        .accessibilityLabel(title)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

private struct SourceIcon: View {
    let symbol: String
    let isOn: Bool
    @State private var isHovered = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 14))
            .foregroundStyle(isOn ? Palette.accentBright : .white.opacity(isHovered ? 0.9 : 0.55))
            .contentTransition(.symbolEffect(.replace))
            .frame(width: 38, height: 46)
            .background(isOn ? Palette.accent.opacity(0.2) : .white.opacity(isHovered ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 8))
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .animation(.easeOut(duration: 0.15), value: isOn)
    }
}

struct Swatch: View {
    let preset: BackgroundPreset
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            Image(nsImage: BackgroundThumbnails.image(for: preset, size: CGSize(width: 90, height: 62)))
                .resizable()
                .aspectRatio(1.45, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
                .padding(3)
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(isSelected ? Palette.foreground : .clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .help(preset.name)
        .accessibilityLabel(preset.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct RecordControl: View {
    @ObservedObject var controller: RecordingController
    let mode: CaptureMode

    private var title: String {
        switch mode {
        case .screen: "Start Recording"
        case .window: "Choose a Window"
        case .area: "Choose an Area"
        }
    }

    var body: some View {
        switch controller.state {
        case .idle:
            Button { Task { await controller.toggle() } } label: {
                HStack(spacing: 9) {
                    Circle().fill(Palette.recordMark).frame(width: 10, height: 10)
                    Text(title).contentTransition(.opacity)
                    Text(Shortcut.toggleRecording.display).font(.system(size: 11)).opacity(0.75)
                }
            }
            .buttonStyle(PrimaryButtonStyle())

        case .starting:
            Button("Starting…") {}.buttonStyle(PrimaryButtonStyle()).disabled(true)

        case .recording(let timer):
            HStack(spacing: 8) {
                Button { controller.togglePause() } label: { Image(systemName: timer.isPaused ? "play.fill" : "pause.fill") }
                    .buttonStyle(GhostButtonStyle())
                    .help(timer.isPaused ? "Resume (\(Shortcut.togglePause.display))" : "Pause (\(Shortcut.togglePause.display))")
                    .accessibilityLabel(timer.isPaused ? "Resume Recording" : "Pause Recording")
                Button { Task { await controller.discard(restart: true) } } label: { Image(systemName: "arrow.counterclockwise") }
                    .buttonStyle(GhostButtonStyle())
                    .help("Start over (\(Shortcut.restart.display))")
                    .accessibilityLabel("Restart Recording")
                Button { Task { await controller.toggle() } } label: {
                    HStack(spacing: 9) {
                        RoundedRectangle(cornerRadius: 2).fill(Palette.recordMark).frame(width: 10, height: 10)
                        Text("Stop Recording")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
            }

        case .rendering(let progress):
            Text("Rendering \(Int(progress * 100))%")
                .font(.system(size: 13.5, weight: .semibold)).monospacedDigit()
                .frame(maxWidth: .infinity).frame(height: 44)
                .background(alignment: .leading) {
                    GeometryReader { Rectangle().fill(Palette.accent).frame(width: $0.size.width * progress) }
                }
                .background(Palette.accent.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .animation(.linear(duration: 0.2), value: progress)
        }
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration)
    }

    private struct Face: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.onAccent)
                .frame(maxWidth: .infinity).frame(height: 44)
                .background(Palette.accent.opacity(isEnabled ? 1 : 0.5), in: RoundedRectangle(cornerRadius: 11))
                .brightness(configuration.isPressed ? -0.06 : isHovered ? 0.05 : 0)
                .scaleEffect(configuration.isPressed ? 0.98 : 1)
                .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
                .animation(.easeOut(duration: 0.15), value: isHovered)
                .onHover { isHovered = $0 }
        }
    }
}

private struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .frame(width: 48, height: 44)
            .background(.white.opacity(configuration.isPressed ? 0.14 : 0.08), in: RoundedRectangle(cornerRadius: 11))
    }
}
