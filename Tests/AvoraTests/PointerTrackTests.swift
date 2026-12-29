import CoreGraphics
import Testing
import ZoomEngine
@testable import Avora

@Suite struct PointerTrackTests {
    private var track = PointerTrack()
    private var tick = 0

    /// Reads the mouse at 120 Hz for `seconds`.
    private mutating func rest(_ seconds: Double, at location: CGPoint = CGPoint(x: 10, y: 10), isDown: Bool = false, downs: UInt32 = 0) {
        for _ in 0..<Int((seconds * 120).rounded()) {
            track.read(.init(location: location, isDown: isDown, downCount: downs), shape: nil, time: Double(tick) / 120) { CGPoint(x: $0.x * 2, y: $0.y * 2) }
            tick += 1
        }
    }

    @Test mutating func aRealClickIsRecordedOnce() {
        rest(0.1)
        rest(0.1, isDown: true, downs: 1)
        rest(0.1, downs: 1)
        #expect(track.clicks.map(\.isDown) == [true, false])
        #expect(track.clicks[0].position == CGPoint(x: 20, y: 20))
    }

    @Test mutating func aClickBetweenTwoReadingsIsNotLost() {
        rest(0.1)
        rest(0.1, downs: 1)
        #expect(track.clicks.map(\.isDown) == [true, false])
        #expect(track.clicks[0].time < track.clicks[1].time)
    }

    @Test mutating func aShownPointerGlidesThereAndClicksOnArrival() throws {
        rest(1)
        track.show(at: CGPoint(x: 110, y: 60), clicks: true, time: 1)
        rest(1)
        let moving = track.cursor.filter { $0.time > 1 && $0.time < 1 + PointerTrack.glide }
        #expect(moving.count > 50)
        #expect(zip(moving, moving.dropFirst()).allSatisfy { $0.position.x <= $1.position.x })
        #expect(track.cursor.last?.position == CGPoint(x: 220, y: 120))
        #expect(track.clicks.map(\.isDown) == [true, false])
        let down = try #require(track.clicks.first)
        #expect(down.position == CGPoint(x: 220, y: 120))
        #expect(abs(down.time - 1 - PointerTrack.glide) < 0.02)
    }

    @Test mutating func aShownPointerCanMoveWithoutClickingAndGoOnFromThere() {
        rest(0.1)
        track.show(at: CGPoint(x: 100, y: 100), clicks: false, time: 0.1)
        rest(1)
        #expect(track.clicks.isEmpty)
        track.show(at: CGPoint(x: 200, y: 100), clicks: false, time: 1.1)
        rest(1)
        #expect(track.cursor.filter { $0.time > 1.1 }.allSatisfy { $0.position.x >= 200 && $0.position.y == 200 })
    }

    @Test mutating func theRealMouseTakesOverWhenItMoves() {
        rest(0.1)
        track.show(at: CGPoint(x: 100, y: 100), clicks: false, time: 0.1)
        rest(1)
        rest(0.1, at: CGPoint(x: 30, y: 40))
        #expect(track.cursor.last?.position == CGPoint(x: 60, y: 80))
    }

    @Test mutating func shownClicksMakeZooms() {
        rest(1)
        track.show(at: CGPoint(x: 100, y: 60), clicks: true, time: 1)
        rest(5)
        #expect(ZoomSegments.make(clickTimes: track.clicks.map(\.time), duration: 6, config: ZoomConfig()).count == 1)
    }
}
