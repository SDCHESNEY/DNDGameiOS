//
//  CharacterTests.swift
//  DNDGameTests
//
//  Created by Shawn Chesney on 11/16/25.
//

import XCTest
import CoreData
@testable import DNDGame

final class CharacterTests: BaseTestCase {
    
    var repository: CharacterRepository!
    
    override func setUp() async throws {
        try await super.setUp()
        repository = CharacterRepository(persistenceController: persistenceController)
    }
    
    override func tearDown() async throws {
        repository = nil
        try await super.tearDown()
    }
    
    // MARK: - Creation Tests
    
    func testCreateCharacter() async throws {
        // When
        let character = try await repository.createCharacter(
            name: "Test Hero",
            characterClass: .fighter,
            race: .human,
            level: 1
        )
        
        // Then
        XCTAssertNotNil(character.id)
        XCTAssertEqual(character.name, "Test Hero")
        XCTAssertEqual(character.classType, .fighter)
        XCTAssertEqual(character.raceType, .human)
        XCTAssertEqual(character.level, 1)
        XCTAssertFalse(character.isTemplate)
    }
    
    func testCreateCharacterWithCustomAbilityScores() async throws {
        // When
        let character = try await repository.createCharacter(
            name: "Strong Fighter",
            characterClass: .fighter,
            race: .dwarf,
            level: 1,
            abilityScores: (str: 18, dex: 14, con: 16, int: 10, wis: 12, cha: 8)
        )
        
        // Then
        XCTAssertEqual(character.strength, 18)
        XCTAssertEqual(character.dexterity, 14)
        XCTAssertEqual(character.constitution, 16)
        XCTAssertEqual(character.strengthModifier, 4)
        XCTAssertEqual(character.dexterityModifier, 2)
        XCTAssertEqual(character.constitutionModifier, 3)
    }
    
    func testCreateTemplateCharacter() async throws {
        // When
        let character = try await repository.createCharacter(
            name: "Template Wizard",
            characterClass: .wizard,
            race: .elf,
            level: 1,
            isTemplate: true
        )
        
        // Then
        XCTAssertTrue(character.isTemplate)
    }
    
    // MARK: - Ability Score Tests
    
    func testAbilityModifiers() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        
        // When
        character.strength = 16
        character.dexterity = 10
        character.constitution = 8
        
        // Then
        XCTAssertEqual(character.strengthModifier, 3)
        XCTAssertEqual(character.dexterityModifier, 0)
        XCTAssertEqual(character.constitutionModifier, -1)
    }
    
    func testProficiencyBonus() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        
        // When/Then
        character.level = 1
        XCTAssertEqual(character.proficiencyBonus, 2)
        
        character.level = 5
        XCTAssertEqual(character.proficiencyBonus, 3)
        
        character.level = 9
        XCTAssertEqual(character.proficiencyBonus, 4)
        
        character.level = 13
        XCTAssertEqual(character.proficiencyBonus, 5)
        
        character.level = 17
        XCTAssertEqual(character.proficiencyBonus, 6)
    }
    
    func testArmorClass() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .rogue,
            race: .halfling
        )
        
        // When
        character.dexterity = 16
        
        // Then
        XCTAssertEqual(character.armorClass, 13) // 10 + 3 (dex modifier)
    }
    
    // MARK: - Hit Points Tests
    
    func testHealCharacter() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 10
        character.maximumHP = 20
        
        // When
        character.heal(amount: 5)
        
        // Then
        XCTAssertEqual(character.currentHP, 15)
    }
    
    func testHealCannotExceedMaxHP() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 18
        character.maximumHP = 20
        
        // When
        character.heal(amount: 10)
        
        // Then
        XCTAssertEqual(character.currentHP, 20)
    }
    
    func testTakeDamage() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 20
        character.maximumHP = 20
        
        // When
        character.takeDamage(amount: 8)
        
        // Then
        XCTAssertEqual(character.currentHP, 12)
        XCTAssertTrue(character.isInjured)
        XCTAssertTrue(character.isAlive)
    }
    
    func testTakeDamageWithTemporaryHP() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 20
        character.maximumHP = 20
        character.temporaryHP = 5
        
        // When
        character.takeDamage(amount: 8)
        
        // Then
        XCTAssertEqual(character.temporaryHP, 0)
        XCTAssertEqual(character.currentHP, 17)
    }
    
    func testDamageCannotGoBelowZero() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 5
        character.maximumHP = 20
        
        // When
        character.takeDamage(amount: 10)
        
        // Then
        XCTAssertEqual(character.currentHP, 0)
        XCTAssertFalse(character.isAlive)
    }
    
    func testTemporaryHPDoesntStack() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.temporaryHP = 5
        
        // When
        character.addTemporaryHP(amount: 3)
        
        // Then
        XCTAssertEqual(character.temporaryHP, 5) // Takes the higher value
        
        // When
        character.addTemporaryHP(amount: 8)
        
        // Then
        XCTAssertEqual(character.temporaryHP, 8)
    }
    
    func testHPPercentage() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = 15
        character.maximumHP = 30
        
        // Then
        XCTAssertEqual(character.hpPercentage, 0.5, accuracy: 0.01)
    }
    
    // MARK: - Leveling Tests
    
    func testAddExperience() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.experiencePoints = 0
        
        // When
        character.addExperience(amount: 500)
        
        // Then
        XCTAssertEqual(character.experiencePoints, 500)
    }
    
    func testCanLevelUp() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.level = 1
        character.experiencePoints = 100
        
        // Then
        XCTAssertFalse(character.canLevelUp())
        
        // When
        character.experiencePoints = 300 // Level 2 threshold
        
        // Then
        XCTAssertTrue(character.canLevelUp())
    }
    
    func testLevelUp() {
        // Given
        let character = Character(
            context: testContext,
            name: "Test",
            characterClass: .fighter,
            race: .human
        )
        character.level = 1
        character.experiencePoints = 300
        character.constitution = 14
        let oldMaxHP = character.maximumHP
        
        // When
        character.levelUp()
        
        // Then
        XCTAssertEqual(character.level, 2)
        XCTAssertGreaterThan(character.maximumHP, oldMaxHP)
        XCTAssertEqual(character.currentHP, character.maximumHP) // Full HP after level up
    }
    
    // MARK: - Repository Tests
    
    func testFetchAllCharacters() async throws {
        // Given
        _ = try await repository.createCharacter(
            name: "Hero 1",
            characterClass: .fighter,
            race: .human
        )
        _ = try await repository.createCharacter(
            name: "Hero 2",
            characterClass: .wizard,
            race: .elf
        )
        
        // When
        let characters = try await repository.fetchAllCharacters()
        
        // Then
        XCTAssertEqual(characters.count, 2)
    }
    
    func testFetchCharacterById() async throws {
        // Given
        let created = try await repository.createCharacter(
            name: "Find Me",
            characterClass: .rogue,
            race: .halfling
        )
        let id = created.id!
        
        // When
        let fetched = try await repository.fetchCharacter(id: id)
        
        // Then
        XCTAssertNotNil(fetched)
        XCTAssertEqual(fetched?.name, "Find Me")
    }
    
    func testFetchTemplateCharacters() async throws {
        // Given
        _ = try await repository.createCharacter(
            name: "Template",
            characterClass: .fighter,
            race: .human,
            isTemplate: true
        )
        _ = try await repository.createCharacter(
            name: "Player",
            characterClass: .wizard,
            race: .elf,
            isTemplate: false
        )
        
        // When
        let templates = try await repository.fetchTemplateCharacters()
        
        // Then
        XCTAssertEqual(templates.count, 1)
        XCTAssertEqual(templates.first?.name, "Template")
    }
    
    func testDuplicateCharacter() async throws {
        // Given
        let original = try await repository.createCharacter(
            name: "Original",
            characterClass: .fighter,
            race: .human,
            level: 5,
            abilityScores: (str: 16, dex: 14, con: 15, int: 10, wis: 12, cha: 8)
        )
        
        // When
        let duplicate = try await repository.duplicateCharacter(original, newName: "Copy")
        
        // Then
        XCTAssertNotEqual(duplicate.id, original.id)
        XCTAssertEqual(duplicate.name, "Copy")
        XCTAssertEqual(duplicate.level, original.level)
        XCTAssertEqual(duplicate.strength, original.strength)
        XCTAssertEqual(duplicate.currentHP, original.maximumHP) // Full HP
        XCTAssertFalse(duplicate.isTemplate)
    }
    
    func testDeleteCharacter() async throws {
        // Given
        let character = try await repository.createCharacter(
            name: "To Delete",
            characterClass: .fighter,
            race: .human
        )
        let id = character.id!
        
        // When
        try await repository.deleteCharacter(character)
        let fetched = try await repository.fetchCharacter(id: id)
        
        // Then
        XCTAssertNil(fetched)
    }
    
    func testCountCharacters() async throws {
        // Given
        _ = try await repository.createCharacter(
            name: "Hero 1",
            characterClass: .fighter,
            race: .human
        )
        _ = try await repository.createCharacter(
            name: "Hero 2",
            characterClass: .wizard,
            race: .elf,
            isTemplate: true
        )
        
        // When
        let allCount = try await repository.countCharacters(includeTemplates: true)
        let playerCount = try await repository.countCharacters(includeTemplates: false)
        
        // Then
        XCTAssertEqual(allCount, 2)
        XCTAssertEqual(playerCount, 1)
    }
    
    // MARK: - Validation Tests
    
    func testValidateThrowsErrorForInvalidAbilityScore() async throws {
        // Given
        let character = Character(
            context: testContext,
            name: "Invalid",
            characterClass: .fighter,
            race: .human
        )
        character.strength = 50 // Invalid
        
        // Then
        do {
            try character.validate()
            XCTFail("Should have thrown ValidationError.invalidAbilityScore")
        } catch let error as ValidationError {
            XCTAssertEqual(error, .invalidAbilityScore)
        }
    }
    
    func testValidateThrowsErrorForInvalidHP() async throws {
        // Given
        let character = Character(
            context: testContext,
            name: "Invalid",
            characterClass: .fighter,
            race: .human
        )
        character.currentHP = -5 // Invalid
        
        // Then
        do {
            try character.validate()
            XCTFail("Should have thrown ValidationError.invalidHitPoints")
        } catch let error as ValidationError {
            XCTAssertEqual(error, .invalidHitPoints)
        }
    }
    
    func testValidateThrowsErrorForInvalidLevel() async throws {
        // Given
        let character = Character(
            context: testContext,
            name: "Invalid",
            characterClass: .fighter,
            race: .human
        )
        character.level = 25 // Invalid
        
        // Then
        do {
            try character.validate()
            XCTFail("Should have thrown ValidationError.invalidLevel")
        } catch let error as ValidationError {
            XCTAssertEqual(error, .invalidLevel)
        }
    }
}
