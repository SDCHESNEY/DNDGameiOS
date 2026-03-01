//
//  Condition+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - ConditionType Enum
enum ConditionType: String, Codable, CaseIterable {
    case blinded = "Blinded"
    case charmed = "Charmed"
    case deafened = "Deafened"
    case frightened = "Frightened"
    case grappled = "Grappled"
    case incapacitated = "Incapacitated"
    case invisible = "Invisible"
    case paralyzed = "Paralyzed"
    case petrified = "Petrified"
    case poisoned = "Poisoned"
    case prone = "Prone"
    case restrained = "Restrained"
    case stunned = "Stunned"
    case unconscious = "Unconscious"
    case exhaustion = "Exhaustion"
    case custom = "Custom"
    
    var description: String {
        switch self {
        case .blinded: return "Cannot see. Automatically fails ability checks that require sight."
        case .charmed: return "Cannot attack the charmer or target them with harmful abilities."
        case .deafened: return "Cannot hear. Automatically fails ability checks that require hearing."
        case .frightened: return "Disadvantage on ability checks and attack rolls while source of fear is in sight."
        case .grappled: return "Speed becomes 0 and cannot benefit from bonuses to speed."
        case .incapacitated: return "Cannot take actions or reactions."
        case .invisible: return "Cannot be seen without special senses. Attacks have advantage."
        case .paralyzed: return "Incapacitated and cannot move or speak. Attack rolls against have advantage."
        case .petrified: return "Transformed into solid inanimate substance. Resistant to all damage."
        case .poisoned: return "Disadvantage on attack rolls and ability checks."
        case .prone: return "Disadvantage on attack rolls. Attacks within 5 feet have advantage."
        case .restrained: return "Speed becomes 0. Attacks have disadvantage. Attacks against have advantage."
        case .stunned: return "Incapacitated, cannot move, and can speak only falteringly."
        case .unconscious: return "Incapacitated, cannot move or speak, unaware of surroundings."
        case .exhaustion: return "Cumulative penalties to ability checks, speed, and hit points."
        case .custom: return "Custom condition"
        }
    }
}

// MARK: - Condition Extension
extension Condition {
    
    /// Convenience initializer for creating a new condition
    convenience init(context: NSManagedObjectContext,
                    name: String,
                    type: ConditionType? = nil,
                    description: String? = nil,
                    duration: Int? = nil,
                    character: Character? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.type = type?.rawValue
        self.conditionDescription = description ?? type?.description
        if let duration = duration {
            self.duration = Int16(duration)
        }
        self.character = character
    }
    
    /// Computed property for condition type
    var conditionType: ConditionType? {
        get {
            guard let type = type else { return nil }
            return ConditionType(rawValue: type)
        }
        set { type = newValue?.rawValue }
    }
    
    /// Check if condition has a duration
    var hasDuration: Bool {
        return duration > 0
    }
    
    /// Decrement duration (returns true if condition should be removed)
    @discardableResult
    func decrementDuration() -> Bool {
        guard duration > 0 else { return false }
        duration -= 1
        return duration <= 0
    }
    
    /// Check if condition is negative/debuff
    var isNegative: Bool {
        guard let conditionType = conditionType else { return true }
        return conditionType != .invisible // Most conditions are negative except invisible
    }
}

// MARK: - Fetch Requests
extension Condition {
    /// Fetch request for conditions of a character
    static func fetchRequest(for character: Character) -> NSFetchRequest<Condition> {
        let request = NSFetchRequest<Condition>(entityName: "Condition")
        request.predicate = NSPredicate(format: "character == %@", character)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Condition.name, ascending: true)]
        return request
    }
}
