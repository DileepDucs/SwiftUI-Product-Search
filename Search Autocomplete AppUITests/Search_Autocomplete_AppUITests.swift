//
//  Search_Autocomplete_AppUITests.swift
//  Search Autocomplete AppUITests
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import XCTest

final class Search_Autocomplete_AppUITests: XCTestCase {

    override func setUpWithError() throws {

        continueAfterFailure = false

    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

    }

    @MainActor
    // Measure how long the app takes to launch.
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
