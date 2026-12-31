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

    func testAllSizes() {
        add(page: 0, "small", first: true)
        tap("Drink", "small-1drink")
        add(page: 1, "medium")
        tap("Drink", "medium-1drink")
        tap("Undo", "medium-2undo")
        tap("Pet", "medium-3pet")
        add(page: 2, "large")
        tap("Undo", "large-1undo")
        tap("Drink", "large-2drink")
        tap("Undo", "large-3undo")
        tap("Pet", "large-4pet")
    }

    /// Taps the topmost button with this label, which belongs to the widget that was added last.
    private func tap(_ label: String, _ name: String) {
        let screen = home.frame
        let all = home.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", label)).allElementsBoundByIndex
        let seen = all.map { ($0, $0.frame) }.filter { screen.contains($0.1) && $0.1.width > 20 && $0.1.minY > 50 }
        guard let button = seen.min(by: { $0.1.minY < $1.1.minY }) else { return stuck("\(name) has no button") }
        keep("\(name)-0")
        let start = Date.now
        home.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: button.1.midX, dy: button.1.midY)).tap()
        for _ in 0..<12 {
            let picture = XCUIScreen.main.screenshot()
            save(picture, String(format: "%@-t%05.2f", name, Date.now.timeIntervalSince(start)))
            usleep(150_000)
        }
        sleep(3)
        keep("\(name)-z")
    }

    private func add(page: Int, _ name: String, first: Bool = false) {
        // An empty spot at first. Later the widget's own menu, because the page fills up.
        home.coordinate(withNormalizedOffset: first ? CGVector(dx: 0.5, dy: 0.76) : CGVector(dx: 0.25, dy: 0.17)).press(forDuration: 1.6)
        sleep(2)
        let menu = home.buttons["Edit Home Screen"]
        if !first, menu.waitForExistence(timeout: 5) { menu.tap(); sleep(2) }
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
