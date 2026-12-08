import XCTest

/// Checks the enlarged sheet: the "About this plate" toggle, the removed hand lens
/// and the bookmark on the herbarium card.
final class PlateSheetUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = [
            "-AppleLanguages", "(en)", "-AppleLocale", "en_GB",
            "-skipCover", "YES", "-screenTab", "folio", "-screenSheet", "4",
            "-favoritePlates", "()"
        ]
        app.launch()
    }

    private var toggle: XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier == 'labelToggle' OR label IN {'About this plate', 'Less'}")).firstMatch
    }

    private func isExpanded() -> Bool { toggle.label == "Less" }

    private func waitFor(expanded: Bool, file: StaticString = #filePath, line: UInt = #line) {
        let predicate = NSPredicate { _, _ in self.isExpanded() == expanded }
        let exp = XCTNSPredicateExpectation(predicate: predicate, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [exp], timeout: 2), .completed,
                       "Card should be \(expanded ? "open" : "closed")", file: file, line: line)
    }

    /// Repeated taps on the middle of the button open and close the card every time.
    func testToggleRespondsToRepeatedTaps() {
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        var expanded = false
        for _ in 0..<8 {
            toggle.tap()
            expanded.toggle()
            waitFor(expanded: expanded)
        }
    }

    /// Taps beside the words, near both ends of the button, still count.
    func testToggleRespondsAtTheEdges() {
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.06, dy: 0.5)).tap()
        waitFor(expanded: true)
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.5)).tap()
        waitFor(expanded: false)
    }

    /// Tapping the names on the card opens it too.
    func testTappingTheNamesOpensTheCard() {
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        app.staticTexts.matching(NSPredicate(format: "label == %@", "Cantharellus cibarius")).firstMatch.tap()
        waitFor(expanded: true)
    }

    /// The hand lens is gone from the toolbar.
    func testNoHandLens() {
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Hand lens"].exists)
    }

    /// A bookmark set in the toolbar also shows on the card.
    func testBookmarkShowsOnTheCard() {
        XCTAssertTrue(toggle.waitForExistence(timeout: 10))
        XCTAssertFalse(app.images["In the field journal"].exists)
        app.buttons["Add to field journal"].tap()
        XCTAssertTrue(app.images["In the field journal"].waitForExistence(timeout: 2))
        app.buttons["Remove from field journal"].tap()
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"),
                                             object: app.images["In the field journal"])
        XCTAssertEqual(XCTWaiter.wait(for: [gone], timeout: 2), .completed)
    }
}
