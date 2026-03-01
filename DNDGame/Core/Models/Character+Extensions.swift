//
//  Character+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - Character Class Enum
enum CharacterClass: String, Codable, CaseIterable {
    case fighter = "Fighter"
    case wizard = "Wizard"
    case cleric = "Cleric"
    case rogue = "Rogue"
    case ranger = "Ranger"
    case paladin = "Paladin"
    case barbarian = "Barbarian"
    case bard = "Bard"
    case druid = "Druid"
    case monk = "Monk"
    case sorcerer = "Sorcerer"
    case warlock = "Warlock"
}

// MARK: - Character Race Enum
enum CharacterRace: String, Codable, CaseIterable {
    case human = "Human"
    case elf = "Elf"
    case dwarf = "Dwarf"
    case halfling = "Halfling"
    case dragonborn = "Dragonborn"
    case gnome = "Gnome"
    case halfElf = "Half-Elf"
    case halfOrc = "Half-Orc"
    case tiefling = "Tiefling"
}

// MARK: - Alignment Enum
enum Alignment: String, Codable, CaseIterable {
    case lawfulGood = "Lawful Good"
    case neutralGood = "Neutral Good"
    case chaoticGood = "Chaotic Good"
    case lawfulNeutral = "Lawful Neutral"
    case trueNeutral = "True Neutral"
    case chaoticNeutral = "Chaotic Neutral"
    case lawfulEvil = "Lawful Evil"
    case neutralEvil = "Neutral Evil"
    case chaoticEvil = "Chaotic Evil"
}

// MARK: - Ability Enum
enum Ability: String, Codable, CaseIterable {
    case strength = "Strength"
    case dexterity = "Dexterity"
    case constitution = "Constitution"
    case intelligence = "Intelligence"
    case wisdom = "Wisdom"
    case charisma = "Charisma"
}

// MARK: - Character Extension
extension Character {
    
    /// Convenience initializer for creating a new character
    convenience init(context: NSManagedObjectContext, 
                    name: String,
                    characterClass: CharacterClass,
                    race: CharacterRace,
                    level: Int = 1,
                    isTemplate: Bool = false) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.characterClass = characterClass.rawValue
        self.race = race.rawValue
        self.level = Int16(level)
        self.experiencePoints = 0
        self.isTemplate = isTemplate
        
        // Default ability scores
        self.strength = 10
        self.dexterity = 10
        self.constitution = 10
        self.intelligence = 10
        self.wisdom = 10
        self.charisma = 10
        
        // Default HP
        self.maximumHP = Int16(calculateMaxHP(for: characterClass, level: level, constitution: 10))
        self.currentHP = self.maximumHP
        self.temporaryHP = 0
    }
    
    /// Computed properties for type-safe access
    var classType: CharacterClass {
        get { CharacterClass(rawValue: characterClass ?? "") ?? .fighter }
        set { characterClass = newValue.rawValue }
    }
    
    var raceType: CharacterRace {
        get { CharacterRace(rawValue: race ?? "") ?? .human }
        set { race = newValue.rawValue }
    }
    
    var alignmentType: Alignment? {
        get { 
            guard let alignment = alignment else { return nil }
            return Alignment(rawValue: alignment)
        }
        set { alignment = newValue?.rawValue }
    }
    
    // MARK: - Ability Score Modifiers
    
    func abilityModifier(for ability: Ability) -> Int {
        let score: Int
        switch ability {
        case .strength: score = Int(strength)
        case .dexterity: score = Int(dexterity)
        case .constitution: score = Int(constitution)
        case .intelligence: score = Int(intelligence)
        case .wisdom: score = Int(wisdom)
        case .charisma: score = Int(charisma)
        }
        return (score - 10) / 2
    }
    
    var strengthModifier: Int { abilityModifier(for: .strength) }
    var dexterityModifier: Int { abilityModifier(for: .dexterity) }
    var constitutionModifier: Int { abilityModifier(for: .constitution) }
    var intelligenceModifier: Int { abilityModifier(for: .intelligence) }
    var wisdomModifier: Int { abilityModifier(for: .wisdom) }
    var charismaModifier: Int { abilityModifier(for: .charisma) }
    
    // MARK: - Proficiency Bonus
    
    var proficiencyBonus: Int {
        let level = Int(self.level)
        return 2 + (level - 1) / 4
    }
    
    // MARK: - Armor Class (simplified)
    
    var armorClass: Int {
        // Base AC = 10 + Dexterity modifier
        // This is simplified; in a full implementation, consider armor and shields
        return 10 + dexterityModifier
    }
    
    // MARK: - Initiative
    
    var initiative: Int {
        return dexterityModifier
    }
    
    // MARK: - Hit Points
    
    var isAlive: Bool {
        return currentHP > 0
    }
    
    var isInjured: Bool {
        return currentHP < maximumHP
    }
    
    var hpPercentage: Double {
        guard maximumHP > 0 else { return 0 }
        return Double(currentHP) / Double(maximumHP)
    }
    
    func heal(amount: Int) {
        currentHP = min(currentHP + Int16(amount), maximumHP)
    }
    
    func takeDamage(amount: Int) {
        // First reduce temporary HP
        if temporaryHP > 0 {
            let tempDamage = min(Int(temporaryHP), amount)
            temporaryHP -= Int16(tempDamage)
            let remainingDamage = amount - tempDamage
            if remainingDamage > 0 {
                currentHP = max(0, currentHP - Int16(remainingDamage))
            }
        } else {
            currentHP = max(0, currentHP - Int16(amount))
        }
    }
    
    func addTemporaryHP(amount: Int) {
        // Temporary HP doesn't stack, you take the higher value
        temporaryHP = max(temporaryHP, Int16(amount))
    }
    
    func restoreToFull() {
        currentHP = maximumHP
        temporaryHP = 0
    }
    
    // MARK: - Experience and Leveling
    
    func addExperience(amount: Int) {
        experiencePoints += Int32(amount)
    }
    
    func canLevelUp() -> Bool {
        let currentLevel = Int(level)
        let xpForNextLevel = experiencePointsForLevel(currentLevel + 1)
        return experiencePoints >= xpForNextLevel && currentLevel < 20
    }
    
    func levelUp() {
        guard canLevelUp() else { return }
        level += 1
        
        // Increase max HP (simplified)
        let hpIncrease = calculateHPIncreaseOnLevelUp(for: classType, constitution: Int(constitution))
        maximumHP += Int16(hpIncrease)
        currentHP = maximumHP
    }
    
    // MARK: - Collections
    
    var itemArray: [Item] {
        let set = inventory as? Set<Item> ?? []
        return set.sorted { $0.name ?? "" < $1.name ?? "" }
    }
    
    var conditionArray: [Condition] {
        let set = conditions as? Set<Condition> ?? []
        return set.sorted { $0.name ?? "" < $1.name ?? "" }
    }
    
    var spellArray: [Spell] {
        let set = spells as? Set<Spell> ?? []
        return set.sorted { ($0.level, $0.name ?? "") < ($1.level, $1.name ?? "") }
    }
    
    // MARK: - Validation
    
    func validate() throws {
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.emptyTitle
        }
        
        // Validate ability scores (1-30 range)
        let scores = [strength, dexterity, constitution, intelligence, wisdom, charisma]
        guard scores.allSatisfy({ $0 >= 1 && $0 <= 30 }) else {
            throw ValidationError.invalidAbilityScore
        }
        
        // Validate HP
        guard currentHP >= 0, maximumHP > 0, temporaryHP >= 0 else {
            throw ValidationError.invalidHitPoints
        }
        
        // Validate level
        guard level >= 1 && level <= 20 else {
            throw ValidationError.invalidLevel
        }
    }
}

// MARK: - Helper Functions

private func calculateMaxHP(for characterClass: CharacterClass, level: Int, constitution: Int) -> Int {
    let hitDie: Int
    switch characterClass {
    case .barbarian: hitDie = 12
    case .fighter, .paladin, .ranger: hitDie = 10
    case .bard, .cleric, .druid, .monk, .rogue, .warlock: hitDie = 8
    case .sorcerer, .wizard: hitDie = 6
    }
    
    let conModifier = (constitution - 10) / 2
    let firstLevelHP = hitDie + conModifier
    let additionalLevels = level - 1
    let averageRoll = (hitDie / 2) + 1
    let additionalHP = additionalLevels * (averageRoll + conModifier)
    
    return max(1, firstLevelHP + additionalHP)
}

private func calculateHPIncreaseOnLevelUp(for characterClass: CharacterClass, constitution: Int) -> Int {
    let hitDie: Int
    switch characterClass {
    case .barbarian: hitDie = 12
    case .fighter, .paladin, .ranger: hitDie = 10
    case .bard, .cleric, .druid, .monk, .rogue, .warlock: hitDie = 8
    case .sorcerer, .wizard: hitDie = 6
    }
    
    let conModifier = (constitution - 10) / 2
    let averageRoll = (hitDie / 2) + 1
    return max(1, averageRoll + conModifier)
}

private func experiencePointsForLevel(_ level: Int) -> Int32 {
    // D&D 5e XP thresholds
    let xpTable: [Int32] = [
        0, 0, 300, 900, 2700, 6500, 14000, 23000, 34000, 48000, 64000,
        85000, 100000, 120000, 140000, 165000, 195000, 225000, 265000, 305000, 355000
    ]
    guard level >= 1 && level <= 20 else { return 0 }
    return xpTable[level]
}

// MARK: - Fetch Requests
extension Character {
    /// Fetch request for all characters
    static func fetchRequestAllCharacters() -> NSFetchRequest<Character> {
        let request = NSFetchRequest<Character>(entityName: "Character")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Character.name, ascending: true)]
        return request
    }
    
    /// Fetch request for template characters
    static func fetchRequestTemplates() -> NSFetchRequest<Character> {
        let request = NSFetchRequest<Character>(entityName: "Character")
        request.predicate = NSPredicate(format: "isTemplate == YES")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Character.name, ascending: true)]
        return request
    }
    
    /// Fetch request for player characters (non-templates)
    static func fetchRequestPlayerCharacters() -> NSFetchRequest<Character> {
        let request = NSFetchRequest<Character>(entityName: "Character")
        request.predicate = NSPredicate(format: "isTemplate == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Character.name, ascending: true)]
        return request
    }
}
