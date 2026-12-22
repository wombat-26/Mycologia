import XCTest

/// Apple's rating dialog comes after enough plates, when the enlarged plate is closed, and not before.
final class ReviewReminderUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    private func openAndClosePlate(platesSeenBefore: Int, uses: Int) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_GB",
                               "-skipCover", "YES", "-screenTab", "folio", "-screenSheet", "4",
                               "-screenReview", "YES", "-reviewLastRequest", "none",
                               "-reviewPlatesSeen", "\(platesSeenBefore)", "-reviewUses", "\(uses)"]
        app.launch()
        let close = app.buttons["Close"].firstMatch
        XCTAssertTrue(close.waitForExistence(timeout: 10))
        close.tap()
        return app
    }

    /// The dialog belongs to the system: it may show up in the app or in SpringBoard,
    /// and it speaks the language of the device, not the one this test gives the app.
    private func dialogAppears(in app: XCUIApplication, within seconds: TimeInterval) -> Bool {
        let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let end = Date().addingTimeInterval(seconds)
        while Date() < end {
            for host in [app, board] {
                let named = NSPredicate(format: "label CONTAINS[c] 'Tap a star' OR label CONTAINS[c] 'Tippe auf einen Stern'")
                if host.descendants(matching: .any).matching(named).firstMatch.exists { return true }
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
        return false
    }

    private func attachScreen(_ name: String) {
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testTenthPlateAsks() {
        let app = openAndClosePlate(platesSeenBefore: 9, uses: 0)
        let shown = dialogAppears(in: app, within: 12)
        attachScreen("tenth-plate")
        XCTAssertTrue(shown)
    }

    func testThirdUseAsks() {
        let app = openAndClosePlate(platesSeenBefore: 0, uses: 2)
        let shown = dialogAppears(in: app, within: 12)
        attachScreen("third-use")
        XCTAssertTrue(shown)
    }

    func testFirstPlateDoesNotAsk() {
        let app = openAndClosePlate(platesSeenBefore: 0, uses: 0)
        XCTAssertFalse(dialogAppears(in: app, within: 6))
    }
}
