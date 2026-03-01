//
//  DiceRoll+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - DiceType Enum
enum DiceType: String, Codable, CaseIterable {
    case d4 = "d4"
    case d6 = "d6"
    case d8 = "d8"
    case d10 = "d10"
    case d12 = "d12"
    case d20 = "d20"
    case d100 = "d100"
    
    var sides: Int {
        switch self {
        case .d4: return 4
        case .d6: return 6
        case .d8: return 8
        case .d10: return 10
        case .d12: return 12
        case .d20: return 20
        case .d100: return 100
        }
    }
}

// MARK: - RollAdvantage Enum
enum RollAdvantage: String, Codable {
    case none = "none"
    case advantage = "advantage"
    case disadvantage = "disadvantage"
}

// MARK: - RollPurpose Enum
enum RollPurpose: String, Codable {
    case attack = "attack"
    case damage = "damage"
    case abilityCheck = "ability_check"
    case savingThrow = "saving_throw"
    case initiative = "initiative"
    case skill = "skill"
    case custom = "custom"
}

// MARK: - DiceRoll Extension
extension DiceRoll {
    
    /// Convenience initializer for creating a new dice roll
    convenience init(context: NSManagedObjectContext,
                    diceType: DiceType,
                    count: Int = 1,
                    modifier: Int = 0,
                    purpose: RollPurpose = .custom,
                    advantage: RollAdvantage = .none,
                    results: [Int],
                    session: GameSession? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.diceType = diceType.rawValue
        self.count = Int16(count)
        self.modifier = Int16(modifier)
        self.purpose = purpose.rawValue
        self.advantage = advantage.rawValue
        self.results = results.map { Int16($0) }
        self.timestamp = Date()
        self.session = session
    }
    
    /// Computed properties for type-safe access
    var dice: DiceType {
        get { DiceType(rawValue: diceType ?? "") ?? .d20 }
        set { diceType = newValue.rawValue }
    }
    
    var rollPurpose: RollPurpose {
        get { RollPurpose(rawValue: purpose ?? "") ?? .custom }
        set { purpose = newValue.rawValue }
    }
    
    var rollAdvantage: RollAdvantage {
        get { RollAdvantage(rawValue: advantage ?? "") ?? .none }
        set { advantage = newValue.rawValue }
    }
    
    /// Get individual die results
    var individualResults: [Int] {
        guard let results = results else { return [] }
        return results.map { Int($0) }
    }
    
    /// Calculate total of all dice
    var diceTotal: Int {
        return individualResults.reduce(0, +)
    }
    
    /// Calculate final total including modifier
    var total: Int {
        return diceTotal + Int(modifier)
    }
    
    /// Check if this was a critical hit (nat 20 on d20)
    var isCritical: Bool {
        return dice == .d20 && individualResults.contains(20)
    }
    
    /// Check if this was a critical fail (nat 1 on d20)
    var isCriticalFail: Bool {
        return dice == .d20 && individualResults.contains(1)
    }
    
    /// Formatted display string (e.g., "2d6+3 = 11")
    var displayString: String {
        let diceStr = "\(count)\(dice.rawValue)"
        let modStr = modifier == 0 ? "" : (modifier > 0 ? "+\(modifier)" : "\(modifier)")
        return "\(diceStr)\(modStr) = \(total)"
    }
    
    /// Detailed breakdown string (e.g., "2d6+3: [4, 5] +3 = 12")
    var detailedString: String {
        let diceStr = "\(count)\(dice.rawValue)"
        let modStr = modifier == 0 ? "" : (modifier > 0 ? "+\(modifier)" : "\(modifier)")
        let resultsStr = "[\(individualResults.map(String.init).joined(separator: ", "))]"
        let modDisplay = modifier == 0 ? "" : " \(modifier > 0 ? "+" : "")\(modifier)"
        return "\(diceStr)\(modStr): \(resultsStr)\(modDisplay) = \(total)"
    }
    
    /// Formula string (e.g., "2d6+3")
    var formula: String {
        let diceStr = "\(count)\(dice.rawValue)"
        if modifier == 0 {
            return diceStr
        } else if modifier > 0 {
            return "\(diceStr)+\(modifier)"
        } else {
            return "\(diceStr)\(modifier)"
        }
    }
}

// MARK: - Fetch Requests
extension DiceRoll {
    /// Fetch request for rolls in a session
    static func fetchRequest(for session: GameSession, limit: Int? = nil) -> NSFetchRequest<DiceRoll> {
        let request = NSFetchRequest<DiceRoll>(entityName: "DiceRoll")
        request.predicate = NSPredicate(format: "session == %@", session)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DiceRoll.timestamp, ascending: false)]
        if let limit = limit {
            request.fetchLimit = limit
        }
        return request
    }
    
    /// Fetch request for recent rolls
    static func fetchRequestRecent(limit: Int = 20) -> NSFetchRequest<DiceRoll> {
        let request = NSFetchRequest<DiceRoll>(entityName: "DiceRoll")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DiceRoll.timestamp, ascending: false)]
        request.fetchLimit = limit
        return request
    }
}
