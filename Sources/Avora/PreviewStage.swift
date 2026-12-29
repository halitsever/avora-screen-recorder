import SwiftUI

/// Where the preview's camera looks. Points on the desktop are fractions with a top-left origin.
struct PreviewCamera: Equatable {
    var scale = 1.0
    var focus = CGPoint(x: 0.5, y: 0.5)

    /// How far the zoomed desktop moves to bring the focus to the middle. As in the videos, it
    /// always covers its resting frame.
    func offset(for desktop: CGSize) -> CGSize {
        func slide(_ focus: Double, _ length: Double) -> Double {
            let limit = (scale - 1) / 2 * length
            return min(max((0.5 - focus) * length * scale, -limit), limit)
        }
        return CGSize(width: slide(focus.x, desktop.width), height: slide(focus.y, desktop.height))
    }

    /// The place on the desktop that shows at `point` of the stage.
    func place(at point: CGPoint, stage: CGSize, desktop: CGSize) -> CGPoint {
        let offset = offset(for: desktop)
        func unit(_ point: Double, _ stage: Double, _ offset: Double, _ length: Double) -> Double {
            min(max((point - stage / 2 - offset) / (length * scale) + 0.5, 0), 1)
        }
        return CGPoint(x: unit(point.x, stage.width, offset.width, desktop.width), y: unit(point.y, stage.height, offset.height, desktop.height))
    }
}

/// A sample desktop that behaves like an Avora video: the cursor glides after the pointer and a
/// click zooms in on its spot. It plays one take by itself when the window opens.
struct PreviewStage: View {
    let preset: BackgroundPreset
    let mode: CaptureMode
    let look: RenderSettings
    let showsCamera: Bool
    var state = RecordingController.State.idle
    /// Changes every time the window opens; nil plays nothing by itself.
    var opening: Int?

    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @State private var camera = PreviewCamera()
    @State private var pointer = Self.rest
    @State private var clicks = 0
    @State private var showsHint = false
    @State private var hasTried = false
    @State private var take: Task<Void, Never>?

    private static let rest = CGPoint(x: 0.36, y: 0.82)
    private static let demo = CGPoint(x: 0.695, y: 0.554)
    /// The same time a click holds the zoom in a video.
    private static let hold = 2.5
    /// The desktop is drawn this much larger and scaled down, so it stays sharp when zoomed in.
    private static let detail = 2.0
    private static let glide = Animation.spring(response: 0.7, dampingFraction: 0.86)

    var body: some View {
        GeometryReader { proxy in
            let stage = proxy.size
            // Like OutputStyle, no backdrop means nothing to frame.
            let isFramed = preset.fill != .none
            let fit = isFramed ? 1 - look.padding * 2 : 1
            let desktop = CGSize(width: stage.width * fit, height: stage.height * fit)
            ZStack {
                Image(nsImage: BackgroundThumbnails.image(for: preset, size: CGSize(width: 376, height: 235)))
                    .resizable()
                    .blur(radius: isFramed ? look.backgroundBlur * 24 : 0, opaque: true)
                    // The backdrop moves a little less than the screen, as in the videos.
                    .scaleEffect(1 + (camera.scale - 1) * 0.125)
                    .id(preset.id)
                    .transition(.opacity)
                desktopView(size: CGSize(width: desktop.width * Self.detail, height: desktop.height * Self.detail))
                    .scaleEffect(camera.scale / Self.detail)
                    .frame(width: desktop.width, height: desktop.height)
                    .offset(camera.offset(for: desktop))
                    // Keeps its text from running into the timer on top.
                    .blur(radius: isCovered ? 5 : 0)
                if showsCamera { cameraBubble(in: stage) }
                overlay
            }
            .frame(width: stage.width, height: stage.height)
            .overlay {
                MouseArea { point in
                    guard state == .idle, clicks > 0 || showsHint || opening == nil else { return }
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        pointer = camera.place(at: point, stage: stage, desktop: desktop)
                    }
                } onClick: { point in
                    guard state == .idle else { return }
                    hasTried = true
                    click(at: camera.place(at: point, stage: stage, desktop: desktop))
                }
            }
        }
        .aspectRatio(16 / 10, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.white.opacity(0.1), lineWidth: 1))
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: preset.id)
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: mode)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: showsCamera)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: look)
        .animation(.easeOut(duration: 0.25), value: showsHint)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preview of a video with the \(preset.name) backdrop")
        .onChange(of: opening, initial: true) { play() }
        .onDisappear { take?.cancel() }
    }

    private var isCovered: Bool {
        switch state {
        case .recording, .rendering: true
        case .idle, .starting: false
        }
    }

    private func desktopView(size: CGSize) -> some View {
        PreviewDesktop()
            .overlay { CaptureFrame(mode: mode) }
            .overlay(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    ClickRing(clicks: clicks, size: size.width * 0.07)
                    PreviewPointer(u: size.width / 100 * 0.85 * look.cursorScale).opacity(look.showsCursor ? 1 : 0)
                }
                .offset(x: pointer.x * size.width, y: pointer.y * size.height)
            }
            .frame(width: size.width, height: size.height)
            .clipShape(RoundedRectangle(cornerRadius: preset.fill == .none ? 0 : look.cornerRadius * size.width))
            .compositingGroup()
            .shadow(color: .black.opacity(preset.fill == .none ? 0 : look.shadow), radius: 12 * Self.detail, y: 6 * Self.detail)
    }

    private func cameraBubble(in stage: CGSize) -> some View {
        let short = look.camera.size * min(stage.width, stage.height), ratio = look.camera.aspect.ratio
        let size = ratio >= 1 ? CGSize(width: short * ratio, height: short) : CGSize(width: short, height: short / ratio)
        let corner = look.camera.position.alignment
        return Image(systemName: "person.fill")
            .font(.system(size: short * 0.45))
            .foregroundStyle(.white.opacity(0.9))
            .frame(width: size.width, height: size.height)
            .background(LinearGradient(colors: [Color(rgb: 0x5B6B8C), Color(rgb: 0x2B3347)], startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: short * look.camera.roundness))
            .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
            .scaleEffect(camera.scale > 1 && look.camera.shrinksOnZoom ? 0.7 : 1, anchor: UnitPoint(corner))
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: corner)
            .allowsHitTesting(false)
            .transition(.scale(scale: 0.4).combined(with: .opacity))
    }

    @ViewBuilder private var overlay: some View {
        switch state {
        case .recording(let timer):
            VStack(spacing: 6) {
                TimelineView(.periodic(from: timer.started, by: 1)) { context in
                    Text(timer.clock(at: context.date)).font(.system(size: 46, weight: .semibold, design: .rounded)).monospacedDigit()
                }
                Label(timer.isPaused ? "Paused" : "Recording", systemImage: timer.isPaused ? "pause.fill" : "circle.fill")
                    .labelStyle(StatusLabelStyle(tint: timer.isPaused ? .white.opacity(0.7) : Palette.accentBright))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.background.opacity(0.72))
            .transition(.opacity)
        case .rendering:
            Label("Making your video", systemImage: "film")
                .font(.system(size: 15, weight: .medium))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.background.opacity(0.72))
                .transition(.opacity)
        case .idle, .starting:
            if showsHint, !hasTried {
                Label("Click anywhere to zoom", systemImage: "cursorarrow.click")
                    .font(.system(size: 11.5, weight: .medium))
                    .padding(.horizontal, 11).padding(.vertical, 6)
                    .background(Palette.background.opacity(0.82), in: Capsule())
                    .padding(.bottom, 12)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .allowsHitTesting(false)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    /// Opens close up, pulls back, then glides over and clicks, like the start of a finished video.
    private func play() {
        take?.cancel()
        guard opening != nil else {
            pointer = Self.demo
            return
        }
        guard !reducesMotion else {
            camera = PreviewCamera()
            pointer = Self.demo
            showsHint = true
            return
        }
        showsHint = false
        pointer = Self.rest
        camera = PreviewCamera(scale: 2.6, focus: Self.demo)
        take = Task {
            guard await pause(0.25) else { return }
            withAnimation(.spring(response: 1.1, dampingFraction: 0.9)) { camera = PreviewCamera() }
            guard await pause(0.7) else { return }
            withAnimation(.spring(response: 0.75, dampingFraction: 0.88)) { pointer = Self.demo }
            guard await pause(0.75) else { return }
            zoomIn(on: Self.demo)
            guard await pause(1.5) else { return }
            withAnimation(Self.glide) { camera = PreviewCamera() }
            guard await pause(0.5) else { return }
            showsHint = true
        }
    }

    private func click(at place: CGPoint) {
        take?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { pointer = place }
        zoomIn(on: place)
        take = Task {
            guard await pause(Self.hold) else { return }
            withAnimation(reducesMotion ? nil : Self.glide) { camera = PreviewCamera() }
        }
    }

    private func zoomIn(on place: CGPoint) {
        clicks += 1
        withAnimation(reducesMotion ? nil : Self.glide) { camera = PreviewCamera(scale: look.zoom, focus: place) }
    }

    /// False when another take began meanwhile.
    private func pause(_ seconds: Double) async -> Bool {
        try? await Task.sleep(for: .seconds(seconds))
        return !Task.isCancelled
    }
}

/// Reports the mouse with a top-left origin. A SwiftUI gesture ignores the click that brings the
/// window to the front, and here that click should already zoom.
private struct MouseArea: NSViewRepresentable {
    let onMove: (CGPoint) -> Void
    let onClick: (CGPoint) -> Void

    func makeNSView(context: Context) -> Catcher { Catcher() }

    func updateNSView(_ view: Catcher, context: Context) {
        view.onMove = onMove
        view.onClick = onClick
    }

    final class Catcher: NSView {
        var onMove: (CGPoint) -> Void = { _ in }
        var onClick: (CGPoint) -> Void = { _ in }

        override var isFlipped: Bool { true }
        override var mouseDownCanMoveWindow: Bool { false }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) { onClick(convert(event.locationInWindow, from: nil)) }
        override func mouseMoved(with event: NSEvent) { onMove(convert(event.locationInWindow, from: nil)) }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            trackingAreas.forEach(removeTrackingArea)
            addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseMoved, .activeInActiveApp, .inVisibleRect], owner: self))
        }
    }
}

/// A ring that spreads from the cursor at every click.
private struct ClickRing: View {
    let clicks: Int
    let size: CGFloat

    var body: some View {
        Circle().strokeBorder(.white, lineWidth: size * 0.09)
            .frame(width: size, height: size)
            .keyframeAnimator(initialValue: 1.0, trigger: clicks) { ring, progress in
                ring.scaleEffect(0.3 + 1.1 * progress).opacity(progress < 1 ? 0.95 * (1 - progress) : 0)
            } keyframes: { _ in
                MoveKeyframe(0)
                CubicKeyframe(1, duration: 0.55)
            }
            .offset(x: -size / 2, y: -size / 2)
    }
}

/// Shows on the sample desktop what the chosen capture mode records.
private struct CaptureFrame: View {
    let mode: CaptureMode

    /// Fractions of the desktop; the window is PreviewDesktop's editor.
    private var part: CGRect {
        switch mode {
        case .screen: CGRect(x: 0, y: 0, width: 1, height: 1)
        case .window: CGRect(x: 0.48, y: 0.32, width: 0.46, height: 0.52)
        case .area: CGRect(x: 0.2, y: 0.18, width: 0.56, height: 0.56)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let frame = CGRect(x: part.minX * proxy.size.width, y: part.minY * proxy.size.height,
                               width: part.width * proxy.size.width, height: part.height * proxy.size.height)
            let corner = mode == .window ? 0.012 * proxy.size.width : 0
            ZStack(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    Color.black.opacity(0.5)
                    RoundedRectangle(cornerRadius: corner).frame(width: frame.width, height: frame.height)
                        .offset(x: frame.minX, y: frame.minY)
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                RoundedRectangle(cornerRadius: corner)
                    .strokeBorder(Palette.accentBright, style: StrokeStyle(lineWidth: 0.005 * proxy.size.width, dash: mode == .area ? [0.016 * proxy.size.width, 0.01 * proxy.size.width] : []))
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
            }
            .opacity(mode == .screen ? 0 : 1)
        }
        .allowsHitTesting(false)
    }
}

private struct StatusLabelStyle: LabelStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.icon.font(.system(size: 8)).foregroundStyle(tint)
            configuration.title.font(.system(size: 12, weight: .medium)).foregroundStyle(.white.opacity(0.8))
        }
    }
}

extension RecordingTimer {
    func clock(at date: Date) -> String {
        let seconds = Int(elapsed(at: date))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

private extension CameraLook.Position {
    var alignment: Alignment {
        switch self {
        case .topLeft: .topLeading
        case .top: .top
        case .topRight: .topTrailing
        case .left: .leading
        case .right: .trailing
        case .bottomLeft: .bottomLeading
        case .bottom: .bottom
        case .bottomRight: .bottomTrailing
        }
    }
}

private extension UnitPoint {
    init(_ alignment: Alignment) {
        let x: Double = alignment.horizontal == .leading ? 0 : alignment.horizontal == .trailing ? 1 : 0.5
        let y: Double = alignment.vertical == .top ? 0 : alignment.vertical == .bottom ? 1 : 0.5
        self.init(x: x, y: y)
    }
}
