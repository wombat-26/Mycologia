import XCTest

/// The "About" page names the author, links to the website and shows the version.
final class AboutUITests: XCTestCase {
    func testVersionAndAuthor() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(de)", "-AppleLocale", "de_DE",
                               "-skipCover", "YES", "-screenTab", "herbarium"]
        app.launch()
        let info = app.buttons["Über diese App"].firstMatch
        XCTAssertTrue(info.waitForExistence(timeout: 10))
        info.tap()
        let version = app.staticTexts["appVersion"]
        XCTAssertTrue(version.waitForExistence(timeout: 5))
        XCTAssertNotNil(version.label.range(of: #"^Version \d+\.\d+(\.\d+)? \(\d+(\.\d+)?\)$"#, options: .regularExpression), version.label)
        for _ in 0..<4 { app.swipeUp() }
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "about"; shot.lifetime = .keepAlways
        add(shot)
        let author = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'App von Matthias Eckardt'")).firstMatch
        XCTAssertTrue(author.isHittable)
    }
}
