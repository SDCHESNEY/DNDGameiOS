//
//  CharacterRepository.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

/// Repository for managing character data operations
@MainActor final class CharacterRepository {
    
    private let persistenceController: PersistenceController
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    convenience init() {
        self.init(persistenceController: .shared)
    }
    
    // MARK: - Create
    
    /// Create a new character
    func createCharacter(name: String,
                        characterClass: CharacterClass,
                        race: CharacterRace,
                        level: Int = 1,
                        isTemplate: Bool = false,
                        abilityScores: (str: Int, dex: Int, con: Int, int: Int, wis: Int, cha: Int)? = nil) async throws -> Character {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let character = Character(
                context: context,
                name: name,
                characterClass: characterClass,
                race: race,
                level: level,
                isTemplate: isTemplate
            )
            
            // Set ability scores if provided
            if let scores = abilityScores {
                character.strength = Int16(scores.str)
                character.dexterity = Int16(scores.dex)
                character.constitution = Int16(scores.con)
                character.intelligence = Int16(scores.int)
                character.wisdom = Int16(scores.wis)
                character.charisma = Int16(scores.cha)
                
                // Recalculate max HP with constitution modifier
                let maxHP = self.calculateMaxHP(for: characterClass, level: level, constitution: scores.con)
                character.maximumHP = Int16(maxHP)
                character.currentHP = character.maximumHP
            }
            
            // Validate before saving
            try character.validate()
            
            // Save the context
            if context.hasChanges {
                try context.save()
            }
            
            return character
        }
    }
    
    // MARK: - Read
    
    /// Fetch a character by ID
    func fetchCharacter(id: UUID) async throws -> Character? {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = NSFetchRequest<Character>(entityName: "Character")
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            request.fetchLimit = 1
            
            let results = try context.fetch(request)
            return results.first
        }
    }
    
    /// Fetch all characters
    func fetchAllCharacters() async throws -> [Character] {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = Character.fetchRequestAllCharacters()
            return try context.fetch(request)
        }
    }
    
    /// Fetch template characters (pre-made archetypes)
    func fetchTemplateCharacters() async throws -> [Character] {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = Character.fetchRequestTemplates()
            return try context.fetch(request)
        }
    }
    
    /// Fetch player characters (non-templates)
    func fetchPlayerCharacters() async throws -> [Character] {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = Character.fetchRequestPlayerCharacters()
            return try context.fetch(request)
        }
    }
    
    /// Fetch characters by class
    func fetchCharacters(ofClass characterClass: CharacterClass) async throws -> [Character] {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = NSFetchRequest<Character>(entityName: "Character")
            request.predicate = NSPredicate(format: "characterClass == %@", characterClass.rawValue)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \Character.name, ascending: true)]
            return try context.fetch(request)
        }
    }
    
    /// Fetch characters by race
    func fetchCharacters(ofRace race: CharacterRace) async throws -> [Character] {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = NSFetchRequest<Character>(entityName: "Character")
            request.predicate = NSPredicate(format: "race == %@", race.rawValue)
            request.sortDescriptors = [NSSortDescriptor(keyPath: \Character.name, ascending: true)]
            return try context.fetch(request)
        }
    }
    
    // MARK: - Update
    
    /// Update a character
    func updateCharacter(_ character: Character) async throws {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            // Validate before saving
            try characterInContext.validate()
            // Save if there are changes
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    /// Level up a character
    func levelUpCharacter(_ character: Character) async throws {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            guard characterInContext.canLevelUp() else {
                throw RepositoryError.cannotLevelUp
            }
            characterInContext.levelUp()
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    // MARK: - Delete
    
    /// Delete a character
    func deleteCharacter(_ character: Character) async throws {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            context.delete(characterInContext)
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    // MARK: - Duplicate
    
    /// Duplicate a character (useful for templates)
    func duplicateCharacter(_ character: Character, newName: String? = nil) async throws -> Character {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        return try await context.perform {
            guard let source = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            // Create new character with same properties
            let duplicate = Character(context: context)
            duplicate.id = UUID()
            duplicate.name = newName ?? "\(source.name ?? "Unknown") (Copy)"
            duplicate.level = source.level
            duplicate.experiencePoints = source.experiencePoints
            duplicate.characterClass = source.characterClass
            duplicate.race = source.race
            duplicate.backgroundStory = source.backgroundStory
            duplicate.alignment = source.alignment
            // Copy ability scores
            duplicate.strength = source.strength
            duplicate.dexterity = source.dexterity
            duplicate.constitution = source.constitution
            duplicate.intelligence = source.intelligence
            duplicate.wisdom = source.wisdom
            duplicate.charisma = source.charisma
            // Copy hit points
            duplicate.currentHP = source.maximumHP // Start at full HP
            duplicate.maximumHP = source.maximumHP
            duplicate.temporaryHP = 0
            // Don't copy inventory, conditions, or spells - fresh start
            // Templates are never duplicates
            duplicate.isTemplate = false
            if context.hasChanges {
                try context.save()
            }
            return duplicate
        }
    }
    
    // MARK: - Inventory Management
    
    /// Add an item to character's inventory
    func addItem(to character: Character,
                name: String,
                type: ItemType = .misc,
                quantity: Int = 1,
                weight: Double = 0.0,
                description: String? = nil) async throws -> Item {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        return try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            let item = Item(
                context: context,
                name: name,
                type: type,
                quantity: quantity,
                weight: weight,
                description: description,
                character: characterInContext
            )
            if context.hasChanges {
                try context.save()
            }
            return item
        }
    }
    
    /// Remove an item from character's inventory
    func removeItem(_ item: Item) async throws {
        let context = persistenceController.container.viewContext
        let itemID = item.objectID

        try await context.perform {
            guard let itemInContext = try? context.existingObject(with: itemID) as? Item else {
                throw RepositoryError.invalidData
            }
            context.delete(itemInContext)
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    // MARK: - Condition Management
    
    /// Add a condition to a character
    func addCondition(to character: Character,
                     name: String,
                     type: ConditionType? = nil,
                     description: String? = nil,
                     duration: Int? = nil) async throws -> Condition {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        return try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            let condition = Condition(
                context: context,
                name: name,
                type: type,
                description: description,
                duration: duration,
                character: characterInContext
            )
            if context.hasChanges {
                try context.save()
            }
            return condition
        }
    }
    
    /// Remove a condition from a character
    func removeCondition(_ condition: Condition) async throws {
        let context = persistenceController.container.viewContext
        let conditionID = condition.objectID

        try await context.perform {
            guard let conditionInContext = try? context.existingObject(with: conditionID) as? Condition else {
                throw RepositoryError.invalidData
            }
            context.delete(conditionInContext)
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    // MARK: - Spell Management
    
    /// Add a spell to a character
    func addSpell(to character: Character,
                 name: String,
                 level: Int,
                 school: SpellSchool,
                 castingTime: String = "1 action",
                 range: String = "Self",
                 duration: String = "Instantaneous",
                 description: String,
                 isPrepared: Bool = false) async throws -> Spell {
        let context = persistenceController.container.viewContext
        let characterID = character.objectID

        return try await context.perform {
            guard let characterInContext = try? context.existingObject(with: characterID) as? Character else {
                throw RepositoryError.characterNotFound
            }
            let spell = Spell(
                context: context,
                name: name,
                level: level,
                school: school,
                castingTime: castingTime,
                range: range,
                duration: duration,
                description: description,
                isPrepared: isPrepared,
                character: characterInContext
            )
            if context.hasChanges {
                try context.save()
            }
            return spell
        }
    }
    
    /// Remove a spell from a character
    func removeSpell(_ spell: Spell) async throws {
        let context = persistenceController.container.viewContext
        let spellID = spell.objectID

        try await context.perform {
            guard let spellInContext = try? context.existingObject(with: spellID) as? Spell else {
                throw RepositoryError.invalidData
            }
            context.delete(spellInContext)
            if context.hasChanges {
                try context.save()
            }
        }
    }
    
    // MARK: - Batch Operations
    
    /// Delete all non-template characters
    func deleteAllPlayerCharacters() async throws {
        let context = persistenceController.container.viewContext
        
        try await context.perform {
            let request: NSFetchRequest<NSFetchRequestResult> = Character.fetchRequest()
            request.predicate = NSPredicate(format: "isTemplate == NO")
            let batchDelete = NSBatchDeleteRequest(fetchRequest: request)
            try context.execute(batchDelete)
            
            context.reset()
        }
    }
    
    /// Count total characters
    func countCharacters(includeTemplates: Bool = true) async throws -> Int {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            let request = NSFetchRequest<Character>(entityName: "Character")
            if !includeTemplates {
                request.predicate = NSPredicate(format: "isTemplate == NO")
            }
            return try context.count(for: request)
        }
    }
    
    // MARK: - Private Helpers
    
    nonisolated private func calculateMaxHP(for characterClass: CharacterClass, level: Int, constitution: Int) -> Int {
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
}

// MARK: - Repository Errors
enum RepositoryError: LocalizedError {
    case cannotLevelUp
    case characterNotFound
    case sessionNotFound
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .cannotLevelUp:
            return "Character cannot level up (insufficient XP or already at max level)"
        case .characterNotFound:
            return "Character not found"
        case .sessionNotFound:
            return "Session not found"
        case .invalidData:
            return "Invalid data provided"
        }
    }
}

