//
//  BaseTestCase.swift
//  DNDGameTests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest
import CoreData
@testable import DNDGame

/// Base test case class with common test utilities
@MainActor
class BaseTestCase: XCTestCase {
    var testContext: NSManagedObjectContext!
    var persistenceController: PersistenceController!
    
    override func setUp() {
        super.setUp()
        // Set up in-memory persistence controller for testing
        persistenceController = PersistenceController(inMemory: true)
        testContext = persistenceController.container.viewContext
    }
    
    override func tearDown() {
        // Clean up after each test
        testContext = nil
        persistenceController = nil
        super.tearDown()
    }
    
    /// Helper to save the test context
    func saveContext() throws {
        if testContext.hasChanges {
            try testContext.save()
        }
    }
    
    /// Helper to create a fresh context
    func createBackgroundContext() -> NSManagedObjectContext {
        return persistenceController.container.newBackgroundContext()
    }
}
