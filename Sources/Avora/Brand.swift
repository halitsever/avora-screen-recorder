import AppKit
import CoreImage
import SwiftUI

enum Brand {
    static var mark: NSImage? { NSImage(named: "AvoraMark") }

    /// Sora ships inside the app bundle; a plain `swift run` falls back to the system font.
    static func registerFonts() {
        guard let url = Bundle.main.url(forResource: "Sora", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }

    static func wordmarkFont(size: CGFloat) -> Font {
        let weightAxis = 0x7767_6874 // 'wght'
        let descriptor = NSFontDescriptor(fontAttributes: [
            .family: "Sora",
            NSFontDescriptor.AttributeName(kCTFontVariationAttribute as String): [weightAxis: 600],
        ])
        guard let font = NSFont(descriptor: descriptor, size: size), font.familyName == "Sora" else {
            return .system(size: size, weight: .semibold)
        }
        return Font(font)
    }
}

extension Color {
    init(rgb: UInt32) {
        self.init(.sRGB, red: Double(rgb >> 16 & 0xFF) / 255, green: Double(rgb >> 8 & 0xFF) / 255,
                  blue: Double(rgb & 0xFF) / 255)
    }
}

/// Small cached renders of each backdrop for the picker and the menu.
@MainActor
enum BackgroundThumbnails {
    private static var cache: [String: NSImage] = [:]
    private static let context = CIContext()

    static func image(for preset: BackgroundPreset, size: CGSize) -> NSImage {
        let key = "\(preset.id)-\(Int(size.width))x\(Int(size.height))"
        if let cached = cache[key] { return cached }
        let pixels = CGSize(width: size.width * 2, height: size.height * 2)
        let image = context.createCGImage(preset.image(size: pixels), from: CGRect(origin: .zero, size: pixels))
            .map { NSImage(cgImage: $0, size: size) } ?? NSImage(size: size)
        cache[key] = image
        return image
    }
}

/// shadcn/ui's dark zinc colors for every window, with the red of recording as the only accent.
enum Palette {
    static let background = Color(rgb: 0x09090B)
    static let backgroundColor = NSColor(srgbRed: 0x09 / 255, green: 0x09 / 255, blue: 0x0B / 255, alpha: 1)
    static let surface = Color(rgb: 0x18181B)
    static let border = Color(rgb: 0x27272A)
    static let muted = Color(rgb: 0xA1A1AA)
    static let foreground = Color(rgb: 0xFAFAFA)
    /// Buttons and controls; dark enough for white text on it.
    static let accent = Color(rgb: 0xDC2626)
    static let accentColor = NSColor(srgbRed: 0xDC / 255, green: 0x26 / 255, blue: 0x26 / 255, alpha: 1)
    /// Text and icons on the accent.
    static let onAccent = Color.white
    /// The dot and square on the record button.
    static let recordMark = Color.white
    /// Icons and lines on the dark background.
    static let accentBright = Color(rgb: 0xF25555)
}

/// The primary button: red with white text.
struct SolidButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Palette.onAccent)
            .padding(.horizontal, 14).frame(height: 30)
            .background(Palette.accent.opacity(configuration.isPressed ? 0.85 : isEnabled ? 1 : 0.5), in: RoundedRectangle(cornerRadius: 7))
    }
}

/// Toolbar buttons that only show a background under the mouse.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration) }

    private struct Face: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled
        @State private var isHovered = false

        var body: some View {
            configuration.label
                .font(.system(size: 13))
                .foregroundStyle(Palette.foreground.opacity(isEnabled ? 0.9 : 0.35))
                .padding(.horizontal, 9).frame(minWidth: 30).frame(height: 30)
                .background(.white.opacity(configuration.isPressed ? 0.14 : isHovered && isEnabled ? 0.08 : 0), in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
                .onHover { isHovered = $0 }
                .animation(.easeOut(duration: 0.12), value: isHovered)
        }
    }
}
