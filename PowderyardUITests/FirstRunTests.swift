import XCTest

final class FirstRunTests: XCTestCase {
    @MainActor
    func testFirstHopAndSavedRun() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["GF_SILENT_QA"] = "1"
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_GB"]
        app.launch()
        XCTAssertTrue(app.buttons["menu-crossing"].waitForExistence(timeout: 10))
        capture(app, "First launch")
        app.buttons["menu-atlas"].tap()
        XCTAssertTrue(app.navigationBars["Trail atlas"].waitForExistence(timeout: 5))
        capture(app, "Trail atlas")
        app.buttons["route-0"].tap()
        back(app)
        back(app)
        app.buttons["Controls"].tap()
        XCTAssertTrue(app.switches["Haptics"].exists)
        back(app)
        app.buttons["menu-crossing"].tap()
        XCTAssertTrue(app.staticTexts["Depth 0"].waitForExistence(timeout: 5))
        let fresh = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'floe-1-' AND identifier ENDSWITH '-fresh'")).firstMatch
        XCTAssertTrue(fresh.waitForExistence(timeout: 5))
        fresh.tap()
        XCTAssertTrue(app.staticTexts["Depth 1"].waitForExistence(timeout: 5))
        capture(app, "First landing")
        app.buttons["Feather trails"].tap()
        app.buttons["trailTile1"].tap()
        app.buttons["trailTile2"].tap()
        app.buttons["Undo"].tap()
        app.buttons["trailTile2"].tap()
        back(app)
        app.buttons["Feather trails"].tap()
        for tile in [6, 10, 11] { app.buttons["trailTile\(tile)"].tap() }
        XCTAssertTrue(app.descendants(matching: .any)["trailComplete"].firstMatch.waitForExistence(timeout: 5))
        capture(app, "Perfect feather trail")
        app.buttons["Next trail"].tap()
        back(app)
        app.buttons["crossing-menu"].tap()
        app.buttons["Records"].tap()
        capture(app, "Records")
        XCUIDevice.shared.press(.home)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["menu-crossing"].waitForExistence(timeout: 5))
        app.buttons["menu-crossing"].tap()
        XCTAssertTrue(app.staticTexts["Depth 1"].waitForExistence(timeout: 10))
        let crack = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'floe-2-' AND identifier ENDSWITH '-cracked'")).firstMatch
        crack.tap()
        XCTAssertTrue(app.staticTexts["The ice cracked"].waitForExistence(timeout: 5))
        app.buttons["Try again"].tap()
        for row in 1...12 {
            let target = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND identifier ENDSWITH '-fresh'", "floe-\(row)-")).firstMatch
            XCTAssertTrue(target.waitForExistence(timeout: 5))
            target.tap()
            if row < 12 {
                XCTAssertTrue(app.staticTexts["Depth \(row)"].waitForExistence(timeout: 5))
            }
        }
        XCTAssertTrue(app.staticTexts["Across the lake"].waitForExistence(timeout: 5))
        capture(app, "Far shore")
        app.buttons["Try again"].tap()
        XCTAssertTrue(app.staticTexts["Depth 0"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testLandscapeCrossing() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["GF_SILENT_QA"] = "1"
        app.launchArguments = ["-ReviewScreen", "yard", "-AppleLanguages", "(en)"]
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launch()
        if app.buttons["Try again"].exists { app.buttons["Try again"].tap() }
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        let fresh = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'floe-1-' AND identifier ENDSWITH '-fresh'")).firstMatch
        XCTAssertTrue(fresh.waitForExistence(timeout: 5))
        fresh.tap()
        XCTAssertTrue(app.staticTexts["Depth 1"].waitForExistence(timeout: 5))
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "Landscape crossing"
        shot.lifetime = .keepAlways
        add(shot)
        XCUIDevice.shared.orientation = .portrait
        app.buttons["crossing-menu"].tap()
        app.buttons["Records"].tap()
        back(app)
        app.buttons["menu-crossing"].tap()
        XCTAssertGreaterThan(app.frame.height, app.frame.width)
        let portrait = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        portrait.name = "Crossing portrait"
        portrait.lifetime = .keepAlways
        add(portrait)
    }

    @MainActor
    func testLocalizedTrails() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchEnvironment["GF_SILENT_QA"] = "1"
        for (lang, name) in [("ar", "مسارات الريش"), ("zh-Hant", "羽毛小徑")] {
            app.launchArguments = ["-ReviewScreen", "yard", "-AppleLanguages", "(\(lang))"]
            app.launch()
            XCTAssertTrue(app.buttons[name].waitForExistence(timeout: 10))
            app.buttons[name].tap()
            XCTAssertTrue(app.navigationBars[name].waitForExistence(timeout: 5))
            capture(app, "Trails " + lang)
            app.terminate()
        }
    }

    @MainActor
    func testWindAndLanternTrailsAndAwards() {
        let app = XCUIApplication()
        continueAfterFailure = false
        app.launchEnvironment["GF_SILENT_QA"] = "1"
        app.launchArguments = ["-ReviewScreen", "yard", "-AppleLanguages", "(en)"]
        func select(_ index: Int) {
            app.buttons["trailAtlas"].tap()
            let chapter = app.buttons[index == 6 ? "chapter-1" : "chapter-2"]
            XCTAssertTrue(chapter.waitForExistence(timeout: 5), app.debugDescription)
            chapter.tap()
            let option = app.buttons["route-\(index)"]
            XCTAssertTrue(option.waitForExistence(timeout: 5), app.debugDescription)
            option.tap()
        }
        func step(_ tiles: [Int]) {
            for tile in tiles { app.buttons["trailTile\(tile)"].tap() }
        }
        app.launch()
        app.buttons["Feather trails"].tap()
        select(6)
        step([11])
        select(10)
        step([9, 10])
        XCTAssertTrue(app.staticTexts["Lantern lit. The gate is open."].exists)
        capture(app, "Lantern gate")
        app.terminate()
        app.launch()
        app.buttons["Feather trails"].tap()
        XCTAssertTrue(app.staticTexts["Lantern lit. The gate is open."].exists)
        step([6, 5, 1, 2, 3])
        XCTAssertTrue(app.descendants(matching: .any)["trailComplete"].firstMatch.exists)
        select(6)
        step([15, 14, 10, 6, 2, 1, 5, 4])
        XCTAssertTrue(app.descendants(matching: .any)["trailComplete"].firstMatch.exists)
        back(app)
        XCTAssertTrue(app.navigationBars["Feather trails"].waitForNonExistence(timeout: 5))
        app.buttons["crossing-menu"].tap()
        app.buttons["Awards"].tap()
        let awards = app.navigationBars["Awards"]
        XCTAssertTrue(awards.waitForExistence(timeout: 5), app.debugDescription)
        let medal = app.descendants(matching: .any)["award-nest-earned"].firstMatch
        let list = app.scrollViews.firstMatch
        for _ in 0..<3 where !medal.isHittable { list.swipeUp() }
        XCTAssertTrue(medal.exists, app.debugDescription)
        capture(app, "Field awards")
    }

    @MainActor private func back(_ app: XCUIApplication) {
        app.navigationBars.buttons.firstMatch.tap()
    }

    @MainActor private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
