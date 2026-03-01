//
//  ExportImportTests.swift
//  DNDGameTests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest
import CoreData
@testable import DNDGame

final class ExportImportTests: BaseTestCase {
    
    var exportService: ExportService!
    var importService: ImportService!
    var characterRepository: CharacterRepository!
    var sessionRepository: SessionRepository!
    
    override func setUp() async throws {
        try await super.setUp()
        exportService = ExportService(persistenceController: persistenceController)
        importService = ImportService(persistenceController: persistenceController)
        characterRepository = CharacterRepository(persistenceController: persistenceController)
        sessionRepository = SessionRepository(container: persistenceController.container)
    }
    
    override func tearDown() async throws {
        exportService = nil
        importService = nil
        characterRepository = nil
        sessionRepository = nil
        try await super.tearDown()
    }
    
    // MARK: - Character Export/Import Tests
    
    func testExportCharacter() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Test Hero",
            characterClass: .fighter,
            race: .human,
            level: 5,
            abilityScores: (str: 16, dex: 14, con: 15, int: 10, wis: 12, cha: 11)
        )
        
        // When
        let data = try await exportService.exportCharacter(character)
        
        // Then
        XCTAssertFalse(data.isEmpty)
        
        // Verify JSON is valid
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertNotNil(json)
        XCTAssertEqual(json?["name"] as? String, "Test Hero")
        XCTAssertEqual(json?["level"] as? Int, 5)
    }
    
    func testImportCharacter() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Export Me",
            characterClass: .wizard,
            race: .elf,
            level: 3,
            abilityScores: (str: 8, dex: 14, con: 12, int: 16, wis: 13, cha: 10)
        )
        let exportedData = try await exportService.exportCharacter(character)
        
        // When
        let imported = try await importService.importCharacter(from: exportedData)
        
        // Then
        XCTAssertNotNil(imported.id)
        XCTAssertEqual(imported.name, "Export Me")
        XCTAssertEqual(imported.classType, .wizard)
        XCTAssertEqual(imported.raceType, .elf)
        XCTAssertEqual(imported.level, 3)
        XCTAssertEqual(imported.strength, 8)
        XCTAssertEqual(imported.intelligence, 16)
    }
    
    func testCharacterRoundTrip() async throws {
        // Given - Create a complex character
        let original = try await characterRepository.createCharacter(
            name: "Complete Hero",
            characterClass: .paladin,
            race: .dragonborn,
            level: 7,
            abilityScores: (str: 16, dex: 10, con: 14, int: 10, wis: 14, cha: 16)
        )
        
        // Add items
        _ = try await characterRepository.addItem(
            to: original,
            name: "Longsword",
            type: .weapon,
            quantity: 1,
            weight: 3.0
        )
        
        // Add condition
        _ = try await characterRepository.addCondition(
            to: original,
            name: "Blessed",
            type: .custom,
            duration: 10
        )
        
        // Export
        let exported = try await exportService.exportCharacter(original)
        
        // Delete original to ensure fresh import
        try await characterRepository.deleteCharacter(original)
        
        // Import
        let imported = try await importService.importCharacter(from: exported)
        
        // Then - Verify all properties
        XCTAssertEqual(imported.name, "Complete Hero")
        XCTAssertEqual(imported.level, 7)
        XCTAssertEqual(imported.strength, 16)
        XCTAssertEqual(imported.charisma, 16)
        XCTAssertEqual(imported.itemArray.count, 1)
        XCTAssertEqual(imported.itemArray.first?.name, "Longsword")
        XCTAssertEqual(imported.conditionArray.count, 1)
        XCTAssertEqual(imported.conditionArray.first?.name, "Blessed")
    }
    
    // MARK: - Session Export/Import Tests
    
    func testExportSession() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Hero",
            characterClass: .fighter,
            race: .human
        )
        let session = try await sessionRepository.createSession(
            title: "Test Quest",
            characters: [character]
        )
        _ = try await sessionRepository.addMessage(
            to: session,
            role: .dungeonMaster,
            content: "Welcome!"
        )
        
        // When
        let data = try await exportService.exportSession(session)
        
        // Then
        XCTAssertFalse(data.isEmpty)
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertNotNil(json)
        XCTAssertEqual(json?["title"] as? String, "Test Quest")
    }
    
    func testImportSession() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Hero",
            characterClass: .fighter,
            race: .human
        )
        let session = try await sessionRepository.createSession(
            title: "Adventure",
            characters: [character]
        )
        _ = try await sessionRepository.addMessage(
            to: session,
            role: .player,
            content: "Let's go!"
        )
        
        let exportedData = try await exportService.exportSession(session)
        
        // When
        let imported = try await importService.importSession(from: exportedData)
        
        // Then
        XCTAssertNotNil(imported.id)
        XCTAssertEqual(imported.title, "Adventure")
        XCTAssertEqual(imported.sortedMessages.count, 1)
        XCTAssertEqual(imported.sortedMessages.first?.content, "Let's go!")
    }
    
    func testSessionRoundTripWithMultipleMessages() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Epic Quest")
        
        // Add multiple messages
        _ = try await sessionRepository.addMessage(to: session, role: .system, content: "Game started")
        _ = try await sessionRepository.addMessage(to: session, role: .dungeonMaster, content: "You enter a dark cave")
        _ = try await sessionRepository.addMessage(to: session, role: .player, content: "I light a torch")
        
        // Add dice rolls
        _ = try await sessionRepository.addRoll(
            to: session,
            diceType: .d20,
            count: 1,
            modifier: 3,
            purpose: .abilityCheck,
            results: [15]
        )
        
        // Export
        let exported = try await exportService.exportSession(session)
        
        // Delete
        try await sessionRepository.deleteSession(session)
        
        // Import
        let imported = try await importService.importSession(from: exported)
        
        // Then
        XCTAssertEqual(imported.title, "Epic Quest")
        XCTAssertEqual(imported.sortedMessages.count, 3)
        XCTAssertEqual(imported.sortedMessages[0].content, "Game started")
        XCTAssertEqual(imported.sortedMessages[1].content, "You enter a dark cave")
        XCTAssertEqual(imported.sortedMessages[2].content, "I light a torch")
        XCTAssertEqual(imported.sortedRolls.count, 1)
        XCTAssertEqual(imported.sortedRolls.first?.total, 18)
    }
    
    // MARK: - Full Backup Tests
    
    func testExportAll() async throws {
        // Given
        let character1 = try await characterRepository.createCharacter(
            name: "Hero 1",
            characterClass: .fighter,
            race: .human
        )
        let character2 = try await characterRepository.createCharacter(
            name: "Hero 2",
            characterClass: .wizard,
            race: .elf
        )
        
        let session = try await sessionRepository.createSession(
            title: "Adventure",
            characters: [character1, character2]
        )
        _ = try await sessionRepository.addMessage(to: session, role: .player, content: "Test")
        
        // When
        let backupData = try await exportService.exportAll()
        
        // Then
        XCTAssertFalse(backupData.isEmpty)
        
        let json = try JSONSerialization.jsonObject(with: backupData) as? [String: Any]
        XCTAssertNotNil(json)
        XCTAssertEqual(json?["version"] as? String, "1.0")
        
        let characters = json?["characters"] as? [[String: Any]]
        XCTAssertEqual(characters?.count, 2)
        
        let sessions = json?["sessions"] as? [[String: Any]]
        XCTAssertEqual(sessions?.count, 1)
    }
    
    func testImportAll() async throws {
        // Given - Create test data
        let character = try await characterRepository.createCharacter(
            name: "Backup Hero",
            characterClass: .rogue,
            race: .halfling
        )
        let session = try await sessionRepository.createSession(
            title: "Backup Quest",
            characters: [character]
        )
        _ = try await sessionRepository.addMessage(to: session, role: .player, content: "Save this")
        
        // Export
        let backup = try await exportService.exportAll()
        
        // Clear all data
        try await sessionRepository.deleteAllSessions()
        try await characterRepository.deleteAllPlayerCharacters()
        
        // Verify empty
        let sessionsBeforeImport = try await sessionRepository.fetchAllSessions()
        let charactersBeforeImport = try await characterRepository.fetchAllCharacters()
        XCTAssertEqual(sessionsBeforeImport.count, 0)
        XCTAssertEqual(charactersBeforeImport.count, 0)
        
        // When - Import
        try await importService.importAll(from: backup)
        
        // Then - Verify restored
        let sessionsAfter = try await sessionRepository.fetchAllSessions()
        let charactersAfter = try await characterRepository.fetchAllCharacters()
        
        XCTAssertEqual(charactersAfter.count, 1)
        XCTAssertEqual(charactersAfter.first?.name, "Backup Hero")
        
        XCTAssertEqual(sessionsAfter.count, 1)
        XCTAssertEqual(sessionsAfter.first?.title, "Backup Quest")
        XCTAssertEqual(sessionsAfter.first?.sortedMessages.count, 1)
    }
    
    // MARK: - JSON Format Tests
    
    func testExportedJSONIsWellFormed() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "JSON Test",
            characterClass: .fighter,
            race: .human
        )
        
        // When
        let data = try await exportService.exportCharacter(character)
        let jsonString = String(data: data, encoding: .utf8)
        
        // Then
        XCTAssertNotNil(jsonString)
        XCTAssertTrue(jsonString!.contains("\"name\" : \"JSON Test\""))
        XCTAssertTrue(jsonString!.contains("\"characterClass\" : \"Fighter\""))
    }
    
    func testImportHandlesInvalidJSON() async {
        // Given
        let invalidJSON = "{ invalid json }".data(using: .utf8)!
        
        // Then
        await XCTAssertThrowsError(
            try await importService.importCharacter(from: invalidJSON)
        )
    }
}

// MARK: - Test Helpers
extension XCTestCase {
    func XCTAssertThrowsError<T>(
        _ expression: @autoclosure () async throws -> T,
        _ errorHandler: (Error) -> Void = { _ in }
    ) async {
        do {
            _ = try await expression()
            XCTFail("Expected error to be thrown")
        } catch {
            errorHandler(error)
        }
    }
}
