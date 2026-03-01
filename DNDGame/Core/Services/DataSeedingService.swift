//
//  DataSeedingService.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

/// Service for seeding initial data and template characters
actor DataSeedingService {
    
    private let persistenceController: PersistenceController
    private var characterRepository: CharacterRepository?
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
    }
    
    /// Create a default service using the shared PersistenceController
    static func makeDefault() async -> DataSeedingService {
        let shared = await MainActor.run { PersistenceController.shared }
        return DataSeedingService(persistenceController: shared)
    }
    
    private func getCharacterRepository() async -> CharacterRepository {
        if let repo = characterRepository { return repo }
        // CharacterRepository (or its initializer) appears to be main-actor isolated.
        // Ensure initialization happens on the main actor to satisfy isolation.
        let repo = await MainActor.run { CharacterRepository(persistenceController: persistenceController) }
        characterRepository = repo
        return repo
    }
    
    // MARK: - Main Seeding Method
    
    /// Seed all initial data if needed
    func seedDataIfNeeded() async throws {
        let hasSeededKey = "HasSeededInitialData"
        let hasSeeded = UserDefaults.standard.bool(forKey: hasSeededKey)
        
        guard !hasSeeded else {
            print("Data already seeded, skipping...")
            return
        }
        
        print("Seeding initial data...")
        
        try await seedTemplateCharacters()
        
        UserDefaults.standard.set(true, forKey: hasSeededKey)
        print("Data seeding complete!")
    }
    
    /// Force reseed (useful for development/testing)
    func forceReseed() async throws {
        UserDefaults.standard.set(false, forKey: "HasSeededInitialData")
        try await seedDataIfNeeded()
    }
    
    // MARK: - Template Characters
    
    private func seedTemplateCharacters() async throws {
        print("Creating template characters...")
        
        let characterRepository = await getCharacterRepository()
        
        // Fighter Template
        _ = try await characterRepository.createCharacter(
            name: "Sturdy Fighter",
            characterClass: .fighter,
            race: .human,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 16, dex: 13, con: 14, int: 10, wis: 12, cha: 8)
        )
        
        // Wizard Template
        _ = try await characterRepository.createCharacter(
            name: "Wise Wizard",
            characterClass: .wizard,
            race: .elf,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 8, dex: 14, con: 12, int: 16, wis: 13, cha: 10)
        )
        
        // Cleric Template
        _ = try await characterRepository.createCharacter(
            name: "Devout Cleric",
            characterClass: .cleric,
            race: .dwarf,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 14, dex: 10, con: 14, int: 11, wis: 16, cha: 12)
        )
        
        // Rogue Template
        _ = try await characterRepository.createCharacter(
            name: "Sneaky Rogue",
            characterClass: .rogue,
            race: .halfling,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 10, dex: 16, con: 12, int: 13, wis: 11, cha: 14)
        )
        
        // Barbarian Template
        _ = try await characterRepository.createCharacter(
            name: "Mighty Barbarian",
            characterClass: .barbarian,
            race: .halfOrc,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 16, dex: 14, con: 15, int: 8, wis: 11, cha: 10)
        )
        
        // Ranger Template
        _ = try await characterRepository.createCharacter(
            name: "Swift Ranger",
            characterClass: .ranger,
            race: .elf,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 13, dex: 16, con: 12, int: 11, wis: 14, cha: 10)
        )
        
        // Paladin Template
        _ = try await characterRepository.createCharacter(
            name: "Noble Paladin",
            characterClass: .paladin,
            race: .human,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 15, dex: 10, con: 13, int: 10, wis: 12, cha: 16)
        )
        
        // Bard Template
        _ = try await characterRepository.createCharacter(
            name: "Charming Bard",
            characterClass: .bard,
            race: .halfElf,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 10, dex: 14, con: 12, int: 11, wis: 10, cha: 16)
        )
        
        // Druid Template
        _ = try await characterRepository.createCharacter(
            name: "Nature's Druid",
            characterClass: .druid,
            race: .human,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 10, dex: 12, con: 14, int: 11, wis: 16, cha: 13)
        )
        
        // Monk Template
        _ = try await characterRepository.createCharacter(
            name: "Disciplined Monk",
            characterClass: .monk,
            race: .human,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 13, dex: 16, con: 14, int: 10, wis: 15, cha: 8)
        )
        
        // Sorcerer Template
        _ = try await characterRepository.createCharacter(
            name: "Powerful Sorcerer",
            characterClass: .sorcerer,
            race: .dragonborn,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 10, dex: 13, con: 14, int: 12, wis: 11, cha: 16)
        )
        
        // Warlock Template
        _ = try await characterRepository.createCharacter(
            name: "Mysterious Warlock",
            characterClass: .warlock,
            race: .tiefling,
            level: 1,
            isTemplate: true,
            abilityScores: (str: 8, dex: 14, con: 13, int: 12, wis: 11, cha: 16)
        )
        
        print("Created 12 template characters")
    }
    
    // MARK: - Demo Session
    
    /// Create a demo session with sample data
    func createDemoSession() async throws -> GameSession {
        let context = persistenceController.container.viewContext
        
        return try await context.perform {
            // Create a demo character
            let hero = Character(
                context: context,
                name: "Demo Hero",
                characterClass: .fighter,
                race: .human,
                level: 3,
                isTemplate: false
            )
            hero.strength = 16
            hero.dexterity = 14
            hero.constitution = 15
            hero.intelligence = 10
            hero.wisdom = 12
            hero.charisma = 11
            hero.currentHP = 25
            hero.maximumHP = 28
            hero.experiencePoints = 900
            
            // Add some items
            let sword = Item(
                context: context,
                name: "Longsword",
                type: .weapon,
                quantity: 1,
                weight: 3.0,
                description: "A well-crafted longsword",
                character: hero
            )
            sword.isEquipped = true
            
            _ = Item(
                context: context,
                name: "Healing Potion",
                type: .potion,
                quantity: 2,
                weight: 0.5,
                description: "Restores 2d4+2 hit points",
                character: hero
            )
            
            // Create demo session
            let session = GameSession(
                context: context,
                title: "Demo Adventure",
                mode: .solo
            )
            session.sceneDescription = "You stand at the entrance of a mysterious dungeon. Ancient stone walls are covered in moss, and a faint light glimmers from deep within."
            session.sceneType = .exploration
            session.addCharacter(hero)
            
            // Add some demo messages
            let systemMsg = Message(
                context: context,
                role: .system,
                content: "Adventure begins!",
                session: session
            )
            session.addMessage(systemMsg)
            
            let dmMsg = Message(
                context: context,
                role: .dungeonMaster,
                content: "Welcome, brave adventurer! You have arrived at the entrance of the Lost Tomb. Legends speak of great treasures hidden within, but also of terrible dangers. What would you like to do?",
                session: session
            )
            session.addMessage(dmMsg)
            
            let playerMsg = Message(
                context: context,
                role: .player,
                content: "I light a torch and carefully enter the dungeon, checking for traps.",
                session: session
            )
            session.addMessage(playerMsg)
            
            // Add a demo dice roll
            let roll = DiceRoll(
                context: context,
                diceType: .d20,
                count: 1,
                modifier: 3,
                purpose: .skill,
                advantage: .none,
                results: [15],
                session: session
            )
            session.addRoll(roll)
            
            if context.hasChanges {
                try context.save()
            }
            
            return session
        }
    }
}

