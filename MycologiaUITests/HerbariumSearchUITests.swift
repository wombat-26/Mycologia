import XCTest

/// The herbarium searches both series unless one of them is chosen.
final class HerbariumSearchUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws { continueAfterFailure = false }

    private func launch(_ extra: [String] = []) {
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_GB",
                               "-skipCover", "YES", "-screenTab", "herbarium",
                               "-favoritePlates", "()"] + extra
        app.launch()
    }

    private func search(_ text: String) {
        let field = app.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText(text)
    }

    private func card(_ latin: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", latin)).firstMatch
    }

    /// A plate of the Second Series and one of the First are both found without touching a filter.
    func testSearchCoversBothSeries() {
        launch()
        search("goblet")
        XCTAssertTrue(card("Pseudoclitocybe cyathiformis").waitForExistence(timeout: 5))
        app.terminate()
        launch()
        search("fliegenpilz ")   // trailing space, as left by the keyboard's suggestions
        XCTAssertTrue(card("Amanita muscaria").waitForExistence(timeout: 5))
    }

    /// With only the First Series on show, hits in the Second are offered and one tap shows them.
    func testHitsInTheOtherSeriesAreOffered() {
        launch(["-screenVolume", "1"])
        search("goblet")
        let more = app.buttons["otherSeries"]
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        XCTAssertFalse(card("Pseudoclitocybe cyathiformis").exists)
        more.tap()
        XCTAssertTrue(card("Pseudoclitocybe cyathiformis").waitForExistence(timeout: 5))
        XCTAssertFalse(more.exists)
    }
}
