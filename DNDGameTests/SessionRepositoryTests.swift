//
//  SessionRepositoryTests.swift
//  DNDGameTests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest
import CoreData
@testable import DNDGame

final class SessionRepositoryTests: BaseTestCase {
    
    var sessionRepository: SessionRepository!
    var characterRepository: CharacterRepository!
    
    override func setUp() async throws {
        try await super.setUp()
        sessionRepository = SessionRepository(container: persistenceController.container)
        characterRepository = CharacterRepository(persistenceController: persistenceController)
    }
    
    override func tearDown() async throws {
        sessionRepository = nil
        characterRepository = nil
        try await super.tearDown()
    }
    
    // MARK: - Creation Tests
    
    func testCreateSession() async throws {
        // When
        let session = try await sessionRepository.createSession(title: "Test Adventure")
        
        // Then
        XCTAssertNotNil(session.id)
        XCTAssertEqual(session.title, "Test Adventure")
        XCTAssertEqual(session.sessionMode, .solo)
        XCTAssertNotNil(session.createdAt)
        XCTAssertNotNil(session.lastPlayedAt)
    }
    
    func testCreateSessionWithCharacters() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Hero",
            characterClass: .fighter,
            race: .human
        )
        
        // When
        let session = try await sessionRepository.createSession(
            title: "Adventure with Hero",
            characters: [character]
        )
        
        // Then
        XCTAssertEqual(session.characterArray.count, 1)
        XCTAssertEqual(session.characterArray.first?.name, "Hero")
    }
    
    // MARK: - Fetch Tests
    
    func testFetchSessionById() async throws {
        // Given
        let created = try await sessionRepository.createSession(title: "Find Me")
        let id = created.id!
        
        // When
        let fetched = try await sessionRepository.fetchSession(id: id)
        
        // Then
        XCTAssertNotNil(fetched)
        XCTAssertEqual(fetched?.title, "Find Me")
    }
    
    func testFetchAllSessions() async throws {
        // Given
        _ = try await sessionRepository.createSession(title: "Session 1")
        _ = try await sessionRepository.createSession(title: "Session 2")
        _ = try await sessionRepository.createSession(title: "Session 3")
        
        // When
        let sessions = try await sessionRepository.fetchAllSessions()
        
        // Then
        XCTAssertEqual(sessions.count, 3)
    }
    
    func testFetchActiveSessions() async throws {
        // Given
        let session1 = try await sessionRepository.createSession(title: "Recent")
        let session2 = try await sessionRepository.createSession(title: "Old")
        _ = session1
        
        // Set session2 to old date
        let oldDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        session2.lastPlayedAt = oldDate
        try await sessionRepository.updateSession(session2)
        
        // When
        let activeSessions = try await sessionRepository.fetchActiveSessions()
        
        // Then
        XCTAssertEqual(activeSessions.count, 1)
        XCTAssertEqual(activeSessions.first?.title, "Recent")
    }
    
    func testFetchSessionsForCharacter() async throws {
        // Given
        let character = try await characterRepository.createCharacter(
            name: "Hero",
            characterClass: .fighter,
            race: .human
        )
        
        let session1 = try await sessionRepository.createSession(
            title: "With Hero",
            characters: [character]
        )
        _ = session1
        _ = try await sessionRepository.createSession(title: "Without Hero")
        
        // When
        let sessions = try await sessionRepository.fetchSessions(for: character)
        
        // Then
        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions.first?.title, "With Hero")
    }
    
    // MARK: - Update Tests
    
    func testUpdateSession() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Original")
        
        // When
        session.title = "Updated"
        try await sessionRepository.updateSession(session)
        
        let fetched = try await sessionRepository.fetchSession(id: session.id!)
        
        // Then
        XCTAssertEqual(fetched?.title, "Updated")
    }
    
    func testUpdateLastPlayed() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        let originalDate = session.lastPlayedAt
        
        // Wait a moment to ensure time difference
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // When
        try await sessionRepository.updateLastPlayed(session)
        
        // Then
        XCTAssertNotNil(session.lastPlayedAt)
        XCTAssertNotEqual(session.lastPlayedAt, originalDate)
    }
    
    // MARK: - Delete Tests
    
    func testDeleteSession() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "To Delete")
        let id = session.id!
        
        // When
        try await sessionRepository.deleteSession(session)
        let fetched = try await sessionRepository.fetchSession(id: id)
        
        // Then
        XCTAssertNil(fetched)
    }
    
    func testCountSessions() async throws {
        // Given
        _ = try await sessionRepository.createSession(title: "Session 1")
        _ = try await sessionRepository.createSession(title: "Session 2")
        
        // When
        let count = try await sessionRepository.countSessions()
        
        // Then
        XCTAssertEqual(count, 2)
    }
    
    // MARK: - Message Tests
    
    func testAddMessage() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        
        // When
        let message = try await sessionRepository.addMessage(
            to: session,
            role: .player,
            content: "Hello!"
        )
        
        // Then
        XCTAssertNotNil(message.id)
        XCTAssertEqual(message.content, "Hello!")
        XCTAssertEqual(message.messageRole, .player)
        XCTAssertEqual(session.sortedMessages.count, 1)
    }
    
    func testFetchMessages() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        _ = try await sessionRepository.addMessage(to: session, role: .system, content: "Start")
        _ = try await sessionRepository.addMessage(to: session, role: .dungeonMaster, content: "Welcome")
        _ = try await sessionRepository.addMessage(to: session, role: .player, content: "Thanks")
        
        // When
        let messages = try await sessionRepository.fetchMessages(for: session)
        
        // Then
        XCTAssertEqual(messages.count, 3)
        XCTAssertEqual(messages[0].content, "Start")
        XCTAssertEqual(messages[1].content, "Welcome")
        XCTAssertEqual(messages[2].content, "Thanks")
    }
    
    func testFetchMessagesWithLimit() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        for i in 1...10 {
            _ = try await sessionRepository.addMessage(
                to: session,
                role: .player,
                content: "Message \(i)"
            )
        }
        
        // When
        let messages = try await sessionRepository.fetchMessages(for: session, limit: 5)
        
        // Then
        XCTAssertEqual(messages.count, 5)
    }
    
    // MARK: - Dice Roll Tests
    
    func testAddDiceRoll() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        
        // When
        let roll = try await sessionRepository.addRoll(
            to: session,
            diceType: .d20,
            count: 1,
            modifier: 5,
            purpose: .attack,
            advantage: .none,
            results: [15]
        )
        
        // Then
        XCTAssertNotNil(roll.id)
        XCTAssertEqual(roll.dice, .d20)
        XCTAssertEqual(roll.total, 20) // 15 + 5
        XCTAssertEqual(session.sortedRolls.count, 1)
    }
    
    func testFetchDiceRolls() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        _ = try await sessionRepository.addRoll(
            to: session,
            diceType: .d20,
            count: 1,
            modifier: 0,
            results: [10]
        )
        _ = try await sessionRepository.addRoll(
            to: session,
            diceType: .d6,
            count: 2,
            modifier: 3,
            results: [4, 5]
        )
        
        // When
        let rolls = try await sessionRepository.fetchRolls(for: session)
        
        // Then
        XCTAssertEqual(rolls.count, 2)
    }
    
    // MARK: - Validation Tests
    
    func testCreateSessionWithEmptyTitleThrowsError() async {
        // Then
        await XCTAssertThrowsError(
            try await sessionRepository.createSession(title: "")
        ) { error in
            XCTAssertTrue(error is ValidationError)
        }
    }
    
    // MARK: - Cascade Delete Tests
    
    func testDeletingSessionDeletesMessages() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        _ = try await sessionRepository.addMessage(to: session, role: .player, content: "Hello")
        let messageId = session.sortedMessages.first?.id
        
        // When
        try await sessionRepository.deleteSession(session)
        
        // Then
        let request = NSFetchRequest<Message>(entityName: "Message")
        request.predicate = NSPredicate(format: "id == %@", messageId! as CVarArg)
        let messages = try testContext.fetch(request)
        XCTAssertEqual(messages.count, 0)
    }
    
    func testDeletingSessionDeletesRolls() async throws {
        // Given
        let session = try await sessionRepository.createSession(title: "Test")
        _ = try await sessionRepository.addRoll(
            to: session,
            diceType: .d20,
            count: 1,
            modifier: 0,
            results: [10]
        )
        let rollId = session.sortedRolls.first?.id
        
        // When
        try await sessionRepository.deleteSession(session)
        
        // Then
        let request = NSFetchRequest<DiceRoll>(entityName: "DiceRoll")
        request.predicate = NSPredicate(format: "id == %@", rollId! as CVarArg)
        let rolls = try testContext.fetch(request)
        XCTAssertEqual(rolls.count, 0)
    }
}
