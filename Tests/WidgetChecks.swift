import XCTest

/// Adds the widgets to the Home Screen the way a person would, taps Drink and keeps pictures of what happens.
final class WidgetChecks: XCTestCase {
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private var folder: URL { URL(fileURLWithPath: "/tmp/shots") }

    override func setUp() {
        continueAfterFailure = true
        let app = XCUIApplication()
        app.launchArguments = ["-sample"]
        app.launch()
        sleep(5)
        keep("app")
        XCUIDevice.shared.press(.home)
        sleep(4)
        keep("island")
    }

    func testLarge() {
        add(page: 2, "large")
        drink("large")
    }

    func testMediumAndSmall() {
        add(page: 1, "medium")
        drink("medium")
        add(page: 0, "small")
        drink("small")
    }

    private func drink(_ name: String) {
        let button = home.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Drink'")).firstMatch
        guard button.waitForExistence(timeout: 10) else { return stuck("\(name) has no Drink button") }
        keep("\(name)-0")
        let start = Date.now
        button.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        for _ in 0..<14 {
            let picture = XCUIScreen.main.screenshot()
            save(picture, String(format: "%@-t%05.2f", name, Date.now.timeIntervalSince(start)))
            usleep(150_000)
        }
    }

    private func add(page: Int, _ name: String) {
        home.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.76)).press(forDuration: 2.5)
        sleep(2)
        let edit = home.buttons["Edit"]
        if edit.waitForExistence(timeout: 8) { edit.tap() }
        guard press(home.buttons["Add Widget"], "\(name): no Add Widget") else { return }
        let search = home.searchFields.firstMatch
        guard press(search, "\(name): no search field") else { return }
        search.typeText("Sippet")
        sleep(3)
        let found = home.collectionViews.cells.matching(NSPredicate(format: "label CONTAINS 'Sippet'")).firstMatch
        let text = home.staticTexts.matching(NSPredicate(format: "label == 'Sippet'")).firstMatch
        guard press(found.exists ? found : text, "\(name): not in the gallery") else { return }
        sleep(3)
        for _ in 0..<page { home.swipeLeft(); sleep(1) }
        keep("\(name)-gallery")
        guard press(home.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget'")).firstMatch, "\(name): can't add") else { return }
        sleep(3)
        XCUIDevice.shared.press(.home)
        sleep(4)
    }

    private func press(_ element: XCUIElement, _ problem: String) -> Bool {
        guard element.waitForExistence(timeout: 12) else { stuck(problem); return false }
        element.tap()
        sleep(1)
        return true
    }

    private func stuck(_ problem: String) {
        keep("problem-" + problem.filter { $0.isLetter || $0 == " " })
        try? home.debugDescription.write(to: folder.appendingPathComponent("problem.txt"), atomically: true, encoding: .utf8)
        XCTFail(problem)
    }

    private func keep(_ name: String) { save(XCUIScreen.main.screenshot(), name) }

    private func save(_ picture: XCUIScreenshot, _ name: String) {
        try? picture.pngRepresentation.write(to: folder.appendingPathComponent(name + ".png"))
    }
}
