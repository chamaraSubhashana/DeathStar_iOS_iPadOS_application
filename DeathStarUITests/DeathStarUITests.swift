//
//  DeathStarUITests.swift
//  DeathStarUITests
//
//  Created by chamara on 2026-03-26.
//

import XCTest

final class DeathStarUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testHomeScreenAppearsInMockMode() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["home.title"].waitForExistence(timeout: 12))
        XCTAssertTrue(app.textFields["home.searchField"].waitForExistence(timeout: 2))
    }
}
