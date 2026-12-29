import CoreGraphics
import ZoomEngine

/// Turns readings of the mouse into cursor samples and clicks. An assistant that works in an app
/// without the real mouse says where its pointer is with `show`; that one stays until the real
/// mouse is used again.
struct PointerTrack {
    struct Reading: Equatable {
        /// In global points.
        var location: CGPoint
        var isDown: Bool
        /// How often macOS has seen a button go down, which also counts clicks between two readings.
        var downCount: UInt32
    }

    private struct Glide {
        let start: Double
        let from: CGPoint
        let to: CGPoint
        let clicks: Bool
    }

    /// How long a shown pointer takes to reach its spot, and how long its click is held.
    static let glide = 0.5
    static let press = 0.1

    private(set) var cursor: [CursorSample] = []
    private(set) var clicks: [ClickEvent] = []
    private var last: (time: Double, position: CGPoint, shape: Int?)?
    private var real: Reading?
    private var shown: Glide?
    private var location = CGPoint.zero
    private var isPressed = false

    mutating func show(at point: CGPoint, clicks: Bool, time: Double) {
        shown = Glide(start: time, from: location, to: point, clicks: clicks)
    }

    /// `pixel` places a global point in the recording.
    mutating func read(_ reading: Reading, shape: Int?, time: Double, pixel: (CGPoint) -> CGPoint) {
        let before = real ?? reading
        real = reading
        if reading != before { shown = nil }

        var isDown = reading.isDown
        if let shown {
            let progress = min(max((time - shown.start) / Self.glide, 0), 1)
            let eased = progress * progress * (3 - 2 * progress)
            location = CGPoint(x: shown.from.x + (shown.to.x - shown.from.x) * eased, y: shown.from.y + (shown.to.y - shown.from.y) * eased)
            isDown = shown.clicks && progress == 1 && time - shown.start < Self.glide + Self.press
        } else {
            location = reading.location
        }

        let position = pixel(location)
        if let last, last.position != position || last.shape != shape {
            // Re-emit the resting position so interpolation does not drift across a pause.
            if let recorded = cursor.last, recorded.time < last.time {
                cursor.append(CursorSample(time: last.time, position: last.position, shape: last.shape))
            }
            cursor.append(CursorSample(time: time, position: position, shape: shape))
        } else if last == nil {
            cursor.append(CursorSample(time: time, position: position, shape: shape))
        }

        let missed = reading.downCount != before.downCount && !isDown && !isPressed
        if missed { clicks.append(ClickEvent(time: last?.time ?? time, position: position, isDown: true)) }
        if missed || isDown != isPressed { clicks.append(ClickEvent(time: time, position: position, isDown: isDown)) }
        isPressed = isDown
        last = (time, position, shape)
    }
}
