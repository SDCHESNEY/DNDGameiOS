//
//  MainTabViewUITests.swift
//  DNDGameUITests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest

final class MainTabViewUITests: BaseUITestCase {
    
    func testAppLaunchesSuccessfully() {
        // When
        launchApp()
        
        // Then
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
        takeScreenshot(named: "App Launch")
    }
    
    func testMainTabBarIsVisible() {
        // Given
        launchApp()
        
        // When
        let tabBar = app.tabBars.firstMatch
        
        // Then
        XCTAssertTrue(waitForElement(tabBar))
        XCTAssertTrue(tabBar.exists)
    }
    
    func testAllTabsAreAccessible() {
        // Given
        launchApp()
        let tabBar = app.tabBars.firstMatch
        
        // Then - Check all tabs exist
        XCTAssertTrue(tabBar.buttons["Session"].exists)
        XCTAssertTrue(tabBar.buttons["Character"].exists)
        XCTAssertTrue(tabBar.buttons["Dice"].exists)
        XCTAssertTrue(tabBar.buttons["Settings"].exists)
    }
    
    func testNavigationBetweenTabs() {
        // Given
        launchApp()
        let tabBar = app.tabBars.firstMatch
        
        // When/Then - Navigate to each tab
        tabBar.buttons["Session"].tap()
        XCTAssertTrue(app.navigationBars["Session"].exists)
        
        tabBar.buttons["Character"].tap()
        XCTAssertTrue(app.navigationBars["Character"].exists)
        
        tabBar.buttons["Dice"].tap()
        XCTAssertTrue(app.navigationBars["Dice"].exists)
        
        tabBar.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].exists)
        
        takeScreenshot(named: "All Tabs Navigation")
    }
}
