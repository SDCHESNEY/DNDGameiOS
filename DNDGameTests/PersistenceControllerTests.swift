//
//  PersistenceControllerTests.swift
//  DNDGameTests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest
import CoreData
@testable import DNDGame

final class PersistenceControllerTests: BaseTestCase {
    
    func testPersistenceControllerInitialization() {
        // Given/When - setUp creates the controller
        
        // Then
        XCTAssertNotNil(persistenceController)
        XCTAssertNotNil(testContext)
    }
    
    func testInMemoryStoreIsUsedForTesting() {
        // Given
        let description = persistenceController.container.persistentStoreDescriptions.first
        
        // Then
        XCTAssertNotNil(description)
        // In-memory store should have /dev/null URL or NSInMemoryStoreType
        let isInMemory = description?.url?.path == "/dev/null" || description?.type == NSInMemoryStoreType
        XCTAssertTrue(isInMemory, "Store should be in-memory for testing")
    }
    
    func testContextCanSaveData() {
        // Given
        // Add a simple entity save test once we have entities defined
        
        // When
        let result = Result { try saveContext() }
        
        // Then
        switch result {
        case .success:
            XCTAssertTrue(true, "Context saved successfully")
        case .failure(let error):
            XCTFail("Failed to save context: \(error)")
        }
    }
    
    func testBackgroundContextCreation() {
        // When
        let backgroundContext = createBackgroundContext()
        
        // Then
        XCTAssertNotNil(backgroundContext)
        XCTAssertNotEqual(backgroundContext, testContext)
    }
}
