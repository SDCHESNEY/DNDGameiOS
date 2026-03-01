//
//  Message+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - MessageRole Enum
enum MessageRole: String, Codable {
    case system = "system"
    case dungeonMaster = "dungeon_master"
    case player = "player"
    case narrator = "narrator"
}

// MARK: - Message Extension
extension Message {
    
    /// Convenience initializer for creating a new message
    convenience init(context: NSManagedObjectContext,
                    role: MessageRole,
                    content: String,
                    session: GameSession? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.role = role.rawValue
        self.content = content
        self.timestamp = Date()
        self.session = session
    }
    
    /// Computed property for message role
    var messageRole: MessageRole {
        get { MessageRole(rawValue: role ?? "") ?? .system }
        set { role = newValue.rawValue }
    }
    
    /// Check if this is a DM message
    var isDungeonMaster: Bool {
        return messageRole == .dungeonMaster || messageRole == .narrator
    }
    
    /// Check if this is a player message
    var isPlayer: Bool {
        return messageRole == .player
    }
    
    /// Check if this is a system message
    var isSystem: Bool {
        return messageRole == .system
    }
    
    /// Formatted timestamp for display
    var formattedTimestamp: String {
        guard let timestamp = timestamp else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}

// MARK: - Fetch Requests
extension Message {
    /// Fetch request for messages in a session
    static func fetchRequest(for session: GameSession) -> NSFetchRequest<Message> {
        let request = NSFetchRequest<Message>(entityName: "Message")
        request.predicate = NSPredicate(format: "session == %@", session)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Message.timestamp, ascending: true)]
        return request
    }
}
