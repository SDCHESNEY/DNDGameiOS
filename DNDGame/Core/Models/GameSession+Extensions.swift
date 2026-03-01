//
//  GameSession+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - SessionMode Enum
enum SessionMode: String, Codable {
    case solo
    case multiplayer // Phase 2
}

// MARK: - SceneType Enum
enum SceneType: String, Codable {
    case exploration
    case combat
    case rest
    case social
    case unknown
}

// MARK: - GameSession Extension
extension GameSession {
    
    /// Convenience initializer for creating a new game session
    convenience init(context: NSManagedObjectContext, title: String, mode: SessionMode = .solo) {
        self.init(context: context)
        self.id = UUID()
        self.title = title
        self.createdAt = Date()
        self.lastPlayedAt = Date()
        self.mode = mode.rawValue
        self.currentSceneType = SceneType.exploration.rawValue
    }
    
    /// Computed property for session mode
    var sessionMode: SessionMode {
        get { SessionMode(rawValue: mode ?? "") ?? .solo }
        set { mode = newValue.rawValue }
    }
    
    /// Computed property for current scene type
    var sceneType: SceneType {
        get { SceneType(rawValue: currentSceneType ?? "") ?? .unknown }
        set { currentSceneType = newValue.rawValue }
    }
    
    /// Get all messages sorted by timestamp
    var sortedMessages: [Message] {
        let set = messages as? Set<Message> ?? []
        return set.sorted { $0.timestamp ?? Date() < $1.timestamp ?? Date() }
    }
    
    /// Get all dice rolls sorted by timestamp
    var sortedRolls: [DiceRoll] {
        let set = rolls as? Set<DiceRoll> ?? []
        return set.sorted { $0.timestamp ?? Date() < $1.timestamp ?? Date() }
    }
    
    /// Get all characters as an array
    var characterArray: [Character] {
        let set = characters as? Set<Character> ?? []
        return set.sorted { $0.name ?? "" < $1.name ?? "" }
    }
    
    /// Add a message to the session
    func addMessage(_ message: Message) {
        let currentMessages = messages?.mutableCopy() as? NSMutableSet ?? NSMutableSet()
        currentMessages.add(message)
        messages = currentMessages.copy() as? NSSet
    }
    
    /// Add a dice roll to the session
    func addRoll(_ roll: DiceRoll) {
        let currentRolls = rolls?.mutableCopy() as? NSMutableSet ?? NSMutableSet()
        currentRolls.add(roll)
        rolls = currentRolls.copy() as? NSSet
    }
    
    /// Add a character to the session
    func addCharacter(_ character: Character) {
        let currentCharacters = characters?.mutableCopy() as? NSMutableSet ?? NSMutableSet()
        currentCharacters.add(character)
        characters = currentCharacters.copy() as? NSSet
    }
    
    /// Update the last played timestamp
    func updateLastPlayed() {
        lastPlayedAt = Date()
    }
    
    /// Validate the session data
    func validate() throws {
        guard let title = title, !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.emptyTitle
        }
        
        guard let createdAt = createdAt else {
            throw ValidationError.missingCreationDate
        }
        
        guard let lastPlayedAt = lastPlayedAt else {
            throw ValidationError.missingLastPlayedDate
        }
        
        guard lastPlayedAt >= createdAt else {
            throw ValidationError.invalidDateRange
        }
    }
}

// MARK: - Validation Errors
enum ValidationError: LocalizedError {
    case emptyTitle
    case missingCreationDate
    case missingLastPlayedDate
    case invalidDateRange
    case invalidAbilityScore
    case invalidHitPoints
    case invalidLevel
    
    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Session title cannot be empty"
        case .missingCreationDate:
            return "Creation date is required"
        case .missingLastPlayedDate:
            return "Last played date is required"
        case .invalidDateRange:
            return "Last played date must be after creation date"
        case .invalidAbilityScore:
            return "Ability scores must be between 1 and 30"
        case .invalidHitPoints:
            return "Hit points cannot be negative"
        case .invalidLevel:
            return "Character level must be between 1 and 20"
        }
    }
}

// MARK: - Fetch Requests
extension GameSession {
    /// Fetch request for all sessions sorted by last played
    static func fetchRequestSortedByLastPlayed() -> NSFetchRequest<GameSession> {
        let request = NSFetchRequest<GameSession>(entityName: "GameSession")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GameSession.lastPlayedAt, ascending: false)]
        return request
    }
    
    /// Fetch request for active sessions (played in last 7 days)
    static func fetchRequestActiveSessions() -> NSFetchRequest<GameSession> {
        let request = NSFetchRequest<GameSession>(entityName: "GameSession")
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        request.predicate = NSPredicate(format: "lastPlayedAt >= %@", sevenDaysAgo as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GameSession.lastPlayedAt, ascending: false)]
        return request
    }
}
