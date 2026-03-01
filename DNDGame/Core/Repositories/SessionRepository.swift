//
//  SessionRepository.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

/// Repository for managing game session data operations
actor SessionRepository {

    private let container: NSPersistentContainer

    init(container: NSPersistentContainer) {
        self.container = container
    }

    /// Convenience factory for production use.
    @MainActor static func makeShared() -> SessionRepository {
        SessionRepository(container: PersistenceController.shared.container)
    }

    // MARK: - Create

    /// Create a new game session
    func createSession(title: String,
                       characters: [Character] = [],
                       mode: SessionMode = .solo) async throws -> GameSession {
        let context = container.viewContext
        // Pass Sendable objectIDs across the actor boundary instead of managed objects.
        let characterIDs = characters.map { $0.objectID }

        return try await context.perform {
            let session = GameSession(context: context, title: title, mode: mode)

            for id in characterIDs {
                if let character = try? context.existingObject(with: id) as? Character {
                    session.addCharacter(character)
                }
            }

            try session.validate()

            if context.hasChanges {
                try context.save()
            }

            return session
        }
    }

    // MARK: - Read

    /// Fetch a session by ID
    func fetchSession(id: UUID) async throws -> GameSession? {
        let context = container.viewContext

        return try await context.perform {
            let request = NSFetchRequest<GameSession>(entityName: "GameSession")
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            return try context.fetch(request).first
        }
    }

    /// Fetch all sessions sorted by last played
    func fetchAllSessions() async throws -> [GameSession] {
        let context = container.viewContext

        return try await context.perform {
            let request = GameSession.fetchRequestSortedByLastPlayed()
            return try context.fetch(request)
        }
    }

    /// Fetch active sessions (played in last 7 days)
    func fetchActiveSessions() async throws -> [GameSession] {
        let context = container.viewContext

        return try await context.perform {
            let request = GameSession.fetchRequestActiveSessions()
            return try context.fetch(request)
        }
    }

    /// Fetch sessions for a specific character
    func fetchSessions(for character: Character) async throws -> [GameSession] {
        let context = container.viewContext
        let characterID = character.objectID

        return try await context.perform {
            guard let char = try? context.existingObject(with: characterID) as? Character else { return [] }
            let request = NSFetchRequest<GameSession>(entityName: "GameSession")
            request.predicate = NSPredicate(format: "ANY characters == %@", char)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \GameSession.lastPlayedAt, ascending: false)]
            return try context.fetch(request)
        }
    }

    // MARK: - Update

    /// Update a session
    func updateSession(_ session: GameSession) async throws {
        let context = container.viewContext
        let sessionID = session.objectID

        try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else { return }
            try s.validate()
            if context.hasChanges { try context.save() }
        }
    }

    /// Update session's last played timestamp
    func updateLastPlayed(_ session: GameSession) async throws {
        let context = container.viewContext
        let sessionID = session.objectID

        try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else { return }
            s.updateLastPlayed()
            if context.hasChanges { try context.save() }
        }
    }

    // MARK: - Delete

    /// Delete a session
    func deleteSession(_ session: GameSession) async throws {
        let context = container.viewContext
        let sessionID = session.objectID

        try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else { return }
            context.delete(s)
            if context.hasChanges { try context.save() }
        }
    }

    // MARK: - Messages

    /// Add a message to a session
    func addMessage(to session: GameSession,
                    role: MessageRole,
                    content: String) async throws -> Message {
        let context = container.viewContext
        let sessionID = session.objectID

        return try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else {
                throw NSError(domain: "SessionRepository", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "Session not found"])
            }
            let message = Message(context: context, role: role, content: content, session: s)
            s.addMessage(message)
            s.updateLastPlayed()
            if context.hasChanges { try context.save() }
            return message
        }
    }

    /// Fetch messages for a session
    func fetchMessages(for session: GameSession, limit: Int? = nil) async throws -> [Message] {
        let context = container.viewContext
        let sessionID = session.objectID

        return try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else { return [] }
            let request = Message.fetchRequest(for: s)
            if let limit = limit { request.fetchLimit = limit }
            return try context.fetch(request)
        }
    }

    // MARK: - Dice Rolls

    /// Add a dice roll to a session
    func addRoll(to session: GameSession,
                 diceType: DiceType,
                 count: Int = 1,
                 modifier: Int = 0,
                 purpose: RollPurpose = .custom,
                 advantage: RollAdvantage = .none,
                 results: [Int]) async throws -> DiceRoll {
        let context = container.viewContext
        let sessionID = session.objectID

        return try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else {
                throw NSError(domain: "SessionRepository", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: "Session not found"])
            }
            let roll = DiceRoll(context: context, diceType: diceType, count: count,
                                modifier: modifier, purpose: purpose,
                                advantage: advantage, results: results, session: s)
            s.addRoll(roll)
            s.updateLastPlayed()
            if context.hasChanges { try context.save() }
            return roll
        }
    }

    /// Fetch dice rolls for a session
    func fetchRolls(for session: GameSession, limit: Int? = nil) async throws -> [DiceRoll] {
        let context = container.viewContext
        let sessionID = session.objectID

        return try await context.perform {
            guard let s = try? context.existingObject(with: sessionID) as? GameSession else { return [] }
            let request = DiceRoll.fetchRequest(for: s, limit: limit)
            return try context.fetch(request)
        }
    }

    // MARK: - Batch Operations

    /// Delete all sessions
    func deleteAllSessions() async throws {
        let context = container.viewContext

        try await context.perform {
            let request: NSFetchRequest<NSFetchRequestResult> = GameSession.fetchRequest()
            let batchDelete = NSBatchDeleteRequest(fetchRequest: request)
            try context.execute(batchDelete)
            context.reset()
        }
    }

    /// Count total sessions
    func countSessions() async throws -> Int {
        let context = container.viewContext

        return try await context.perform {
            let request = NSFetchRequest<GameSession>(entityName: "GameSession")
            return try context.count(for: request)
        }
    }
}
