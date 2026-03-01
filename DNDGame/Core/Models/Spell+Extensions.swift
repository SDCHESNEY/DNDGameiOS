//
//  Spell+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - SpellSchool Enum
enum SpellSchool: String, Codable, CaseIterable {
    case abjuration = "Abjuration"
    case conjuration = "Conjuration"
    case divination = "Divination"
    case enchantment = "Enchantment"
    case evocation = "Evocation"
    case illusion = "Illusion"
    case necromancy = "Necromancy"
    case transmutation = "Transmutation"
}

// MARK: - Spell Extension
extension Spell {
    
    /// Convenience initializer for creating a new spell
    convenience init(context: NSManagedObjectContext,
                    name: String,
                    level: Int,
                    school: SpellSchool,
                    castingTime: String = "1 action",
                    range: String = "Self",
                    duration: String = "Instantaneous",
                    description: String,
                    isPrepared: Bool = false,
                    character: Character? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.level = Int16(level)
        self.school = school.rawValue
        self.castingTime = castingTime
        self.range = range
        self.duration = duration
        self.spellDescription = description
        self.isPrepared = isPrepared
        self.character = character
    }
    
    /// Computed property for spell school
    var spellSchool: SpellSchool {
        get { SpellSchool(rawValue: school ?? "") ?? .evocation }
        set { school = newValue.rawValue }
    }
    
    /// Check if this is a cantrip
    var isCantrip: Bool {
        return level == 0
    }
    
    /// Get display level string (e.g., "Cantrip", "1st level", "2nd level")
    var levelString: String {
        if isCantrip {
            return "Cantrip"
        }
        
        let levelInt = Int(level)
        switch levelInt {
        case 1: return "1st level"
        case 2: return "2nd level"
        case 3: return "3rd level"
        default: return "\(levelInt)th level"
        }
    }
    
    /// Full spell title with level and school
    var fullTitle: String {
        return "\(name ?? "Unknown") (\(levelString) \(spellSchool.rawValue))"
    }
    
    /// Check if spell requires concentration
    var requiresConcentration: Bool {
        return duration?.lowercased().contains("concentration") ?? false
    }
}

// MARK: - Fetch Requests
extension Spell {
    /// Fetch request for spells of a character
    static func fetchRequest(for character: Character) -> NSFetchRequest<Spell> {
        let request = NSFetchRequest<Spell>(entityName: "Spell")
        request.predicate = NSPredicate(format: "character == %@", character)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Spell.level, ascending: true),
            NSSortDescriptor(keyPath: \Spell.name, ascending: true)
        ]
        return request
    }
    
    /// Fetch request for prepared spells of a character
    static func fetchRequestPrepared(for character: Character) -> NSFetchRequest<Spell> {
        let request = NSFetchRequest<Spell>(entityName: "Spell")
        request.predicate = NSPredicate(format: "character == %@ AND isPrepared == YES", character)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Spell.level, ascending: true),
            NSSortDescriptor(keyPath: \Spell.name, ascending: true)
        ]
        return request
    }
}
