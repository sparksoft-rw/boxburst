import XCTest

/// Opens every screen once and keeps a picture of each.
final class WalkthroughTests: XCTestCase {
    private var app: XCUIApplication!

    @MainActor
    override func setUp() async throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launch()
    }

    @MainActor
    private func snap(_ name: String) {
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
    }

    /// Points on the 402x874 canvas, as fractions of the screen.
    @MainActor
    private func spot(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: x / 402, dy: y / 874))
    }

    @MainActor
    func testScreens() {
        sleep(2)
        snap("01-home")
        app.buttons["Skins"].tap()
        sleep(1)
        snap("02-skins")
        app.buttons["Close"].tap()
        sleep(1)
        app.buttons["Settings"].tap()
        sleep(1)
        snap("03-settings")
        app.buttons["Close"].tap()
        sleep(1)
        spot(201, 654).tap()
        sleep(1)
        snap("04-journey")
        app.buttons["Level 3"].tap()
        sleep(2)
        snap("05-level3")
    }

    @MainActor
    func testEndless() {
        sleep(1)
        app.buttons["Play"].tap()
        sleep(2)
        snap("06-endless")
        spot(79, 655).press(forDuration: 0.1, thenDragTo: spot(140, 500))
        sleep(1)
        snap("07-after-drag")
        spot(362, 97).press(forDuration: 1.2)
        sleep(3)
        snap("08-high-score")
        app.buttons["Play Again"].tap()
        sleep(1)
        snap("09-play-again")
    }

    @MainActor
    func testHook() {
        sleep(2)
        spot(34, 86).tap()
        sleep(7)
        snap("10-after-hook")
    }
}
