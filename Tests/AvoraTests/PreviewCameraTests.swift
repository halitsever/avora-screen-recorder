import CoreGraphics
import Testing
@testable import Avora

struct PreviewCameraTests {
    private let stage = CGSize(width: 400, height: 250)
    private let desktop = CGSize(width: 320, height: 200)

    @Test func atRestNothingMoves() {
        #expect(PreviewCamera().offset(for: desktop) == .zero)
        #expect(PreviewCamera().place(at: CGPoint(x: 200, y: 125), stage: stage, desktop: desktop) == CGPoint(x: 0.5, y: 0.5))
    }

    @Test func theFocusComesToTheMiddle() {
        let camera = PreviewCamera(scale: 2, focus: CGPoint(x: 0.6, y: 0.4))
        let place = camera.place(at: CGPoint(x: 200, y: 125), stage: stage, desktop: desktop)
        #expect(abs(place.x - 0.6) < 1e-9 && abs(place.y - 0.4) < 1e-9)
    }

    @Test(arguments: [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 1)])
    func aCornerNeverShowsAGap(focus: CGPoint) {
        let offset = PreviewCamera(scale: 2, focus: focus).offset(for: desktop)
        #expect(abs(offset.width) == desktop.width / 2 && abs(offset.height) == desktop.height / 2)
    }

    @Test func pointsOutsideTheDesktopStayOnItsEdge() {
        #expect(PreviewCamera().place(at: .zero, stage: stage, desktop: desktop) == .zero)
    }
}
