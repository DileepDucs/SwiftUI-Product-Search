//
//  Search_Autocomplete_AppUITestsLaunchTests.swift
//  Search Autocomplete AppUITests
//
//  Created by Dileep Jaiswal on 20/12/26.
//

import XCTest

final class Search_Autocomplete_AppUITestsLaunchTests: XCTestCase {

    // Capture the launch screen for each UI configuration.
    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunch() throws {
        let app = XCUIApplication()
        app.launch()


        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Launch Screen"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
