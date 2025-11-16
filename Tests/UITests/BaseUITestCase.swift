//
//  BaseUITestCase.swift
//  DNDGameUITests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest

/// Base UI test case class with common UI testing utilities
class BaseUITestCase: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        
        // In UI tests it is usually best to stop immediately when a failure occurs
        continueAfterFailure = false
        
        // Initialize the app
        app = XCUIApplication()
        
        // Configure launch arguments for testing
        app.launchArguments = ["--uitesting"]
    }
    
    override func tearDown() {
        app = nil
        super.tearDown()
    }
    
    /// Helper to launch the app with specific configuration
    func launchApp(with arguments: [String] = []) {
        app.launchArguments += arguments
        app.launch()
    }
    
    /// Helper to wait for an element to exist
    func waitForElement(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        return element.waitForExistence(timeout: timeout)
    }
    
    /// Helper to take a screenshot with a name
    func takeScreenshot(named name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
