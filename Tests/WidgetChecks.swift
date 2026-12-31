import os
import XCTest

/// Adds the widgets to the Home Screen the way a person would, taps Drink and keeps pictures of what happens.
final class WidgetChecks: XCTestCase {
    private let home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private var folder: URL { URL(fileURLWithPath: "/tmp/shots") }

    override func setUp() { continueAfterFailure = true }
    private func start(_ variant: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-empty", "-variant", variant]
        app.launch()
        sleep(4)
        XCUIDevice.shared.press(.home)
        sleep(5)
    }
    private func say(_ text: String) { log.notice("TEST \(text, privacy: .public)") }
    private let log = Logger(subsystem: "sippet", category: "probe")

    func testCard() {
        start("K")
        add(page: 2, "large", first: true)
        for variant in ["K", "M", "L"] {
            say("=== variant \(variant)")
            start(variant)
            guard let drink = spot("Drink"), let undo = spot("Undo") else { stuck("no buttons \(variant)"); continue }
            say("first cup"); drink.tap(); sleep(9); keep("\(variant)-1first")
            say("second cup"); drink.tap(); sleep(9); keep("\(variant)-2second")
            say("to the goal"); for _ in 0..<5 { drink.tap(); sleep(2) }; sleep(8); keep("\(variant)-3goal")
            say("undo below the goal"); undo.tap(); sleep(9); keep("\(variant)-4undo")
            say("app closed, all undone"); for _ in 0..<6 { undo.tap(); sleep(2) }
            XCUIApplication().terminate(); sleep(3)
            say("first cup with the app closed"); drink.tap(); sleep(10); keep("\(variant)-5closed")
        }
    }

    private func fast(_ label: String, _ times: Int, _ name: String) {
        guard let button = spot(label) else { return stuck("\(name) has no button") }
        for _ in 0..<times { button.tap() }
        sleep(1)
        keep("\(name)-after1s")
        sleep(6)
        keep("\(name)-z")
    }

    /// The topmost button with this label, which belongs to the widget that was added last.
    private func spot(_ label: String) -> XCUICoordinate? {
        let screen = home.frame
        let all = home.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", label)).allElementsBoundByIndex
        let seen = all.map(\.frame).filter { screen.contains($0) && $0.width > 20 && $0.minY > 50 }
        guard let box = seen.min(by: { $0.minY < $1.minY }) else { return nil }
        return home.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: box.midX, dy: box.midY))
    }

    private func tap(_ label: String, _ name: String) {
        guard let button = spot(label) else { return stuck("\(name) has no button") }
        keep("\(name)-0")
        let start = Date.now
        button.tap()
        for _ in 0..<5 {
            let picture = XCUIScreen.main.screenshot()
            save(picture, String(format: "%@-t%05.2f", name, Date.now.timeIntervalSince(start)))
        }
        sleep(5)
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
