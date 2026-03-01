//
//  ExportImportService.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - Exportable Protocol
protocol Exportable {
    func toJSON() throws -> Data
}

// MARK: - Export Service
/// @MainActor: operates directly on viewContext on the main thread.
/// No perform/performAndWait wrappers needed — we are already on the main actor.
@MainActor final class ExportService {

    private let container: NSPersistentContainer

    init(persistenceController: PersistenceController) {
        self.container = persistenceController.container
    }

    /// Convenience factory using the shared persistence controller.
    @MainActor static func makeShared() -> ExportService {
        ExportService(persistenceController: .shared)
    }

    /// Export a single game session to JSON
    func exportSession(_ session: GameSession) throws -> Data {
        let dto = try sessionToDTO(session)
        return try makeEncoder().encode(dto)
    }

    /// Export a single character to JSON
    func exportCharacter(_ character: Character) throws -> Data {
        let dto = try characterToDTO(character)
        return try makeEncoder().encode(dto)
    }

    /// Export all data (full backup)
    func exportAll() throws -> Data {
        let context = container.viewContext
        let sessions = try context.fetch(GameSession.fetchRequestSortedByLastPlayed())
        let characters = try context.fetch(Character.fetchRequestAllCharacters())

        let backup = BackupDTO(
            version: "1.0",
            exportDate: Date(),
            sessions: try sessions.map { try sessionToDTO($0) },
            characters: try characters.map { try characterToDTO($0) }
        )

        return try makeEncoder().encode(backup)
    }

    // MARK: - Private Helpers

    private func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private func sessionToDTO(_ session: GameSession) throws -> SessionDTO {
        SessionDTO(
            id: session.id ?? UUID(),
            title: session.title ?? "",
            createdAt: session.createdAt ?? Date(),
            lastPlayedAt: session.lastPlayedAt ?? Date(),
            mode: session.sessionMode.rawValue,
            sceneDescription: session.sceneDescription,
            currentSceneType: session.sceneType.rawValue,
            messages: session.sortedMessages.map { messageToDTO($0) },
            rolls: session.sortedRolls.map { rollToDTO($0) },
            characterIds: session.characterArray.compactMap { $0.id }
        )
    }

    private func characterToDTO(_ character: Character) throws -> CharacterDTO {
        CharacterDTO(
            id: character.id ?? UUID(),
            name: character.name ?? "",
            level: Int(character.level),
            experiencePoints: Int(character.experiencePoints),
            characterClass: character.characterClass ?? "",
            race: character.race ?? "",
            backgroundStory: character.backgroundStory,
            alignment: character.alignment,
            strength: Int(character.strength),
            dexterity: Int(character.dexterity),
            constitution: Int(character.constitution),
            intelligence: Int(character.intelligence),
            wisdom: Int(character.wisdom),
            charisma: Int(character.charisma),
            currentHP: Int(character.currentHP),
            maximumHP: Int(character.maximumHP),
            temporaryHP: Int(character.temporaryHP),
            isTemplate: character.isTemplate,
            inventory: character.itemArray.map { itemToDTO($0) },
            conditions: character.conditionArray.map { conditionToDTO($0) },
            spells: character.spellArray.map { spellToDTO($0) }
        )
    }

    private func messageToDTO(_ message: Message) -> MessageDTO {
        MessageDTO(id: message.id ?? UUID(), role: message.role ?? "",
                   content: message.content ?? "", timestamp: message.timestamp ?? Date())
    }

    private func rollToDTO(_ roll: DiceRoll) -> DiceRollDTO {
        DiceRollDTO(id: roll.id ?? UUID(), diceType: roll.diceType ?? "",
                    count: Int(roll.count), modifier: Int(roll.modifier),
                    purpose: roll.purpose ?? "", advantage: roll.advantage ?? "",
                    results: roll.individualResults, timestamp: roll.timestamp ?? Date())
    }

    private func itemToDTO(_ item: Item) -> ItemDTO {
        ItemDTO(id: item.id ?? UUID(), name: item.name ?? "", type: item.type ?? "",
                quantity: Int(item.quantity), weight: item.weight,
                description: item.itemDescription, isEquipped: item.isEquipped)
    }

    private func conditionToDTO(_ condition: Condition) -> ConditionDTO {
        ConditionDTO(id: condition.id ?? UUID(), name: condition.name ?? "",
                     type: condition.type, description: condition.conditionDescription,
                     duration: Int(condition.duration))
    }

    private func spellToDTO(_ spell: Spell) -> SpellDTO {
        SpellDTO(id: spell.id ?? UUID(), name: spell.name ?? "", level: Int(spell.level),
                 school: spell.school ?? "", castingTime: spell.castingTime ?? "",
                 range: spell.range ?? "", duration: spell.duration ?? "",
                 description: spell.spellDescription ?? "", isPrepared: spell.isPrepared)
    }
}

// MARK: - Import Service
/// @MainActor: operates directly on viewContext on the main thread.
@MainActor final class ImportService {

    private let container: NSPersistentContainer

    init(persistenceController: PersistenceController) {
        self.container = persistenceController.container
    }

    /// Convenience factory using the shared persistence controller.
    @MainActor static func makeShared() -> ImportService {
        ImportService(persistenceController: .shared)
    }

    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    /// Import a session from JSON data
    func importSession(from data: Data) throws -> GameSession {
        let dto = try makeDecoder().decode(SessionDTO.self, from: data)
        let context = container.viewContext
        let session = try dtoToSession(dto, context: context)
        if context.hasChanges { try context.save() }
        return session
    }

    /// Import a character from JSON data
    func importCharacter(from data: Data) throws -> Character {
        let dto = try makeDecoder().decode(CharacterDTO.self, from: data)
        let context = container.viewContext
        let character = try dtoToCharacter(dto, context: context)
        if context.hasChanges { try context.save() }
        return character
    }

    /// Import all data from a backup
    func importAll(from data: Data) throws {
        let backup = try makeDecoder().decode(BackupDTO.self, from: data)
        let context = container.viewContext

        var characterMap: [UUID: Character] = [:]
        for dto in backup.characters {
            let character = try dtoToCharacter(dto, context: context)
            characterMap[dto.id] = character
        }
        for dto in backup.sessions {
            _ = try dtoToSession(dto, context: context, characterMap: characterMap)
        }
        if context.hasChanges { try context.save() }
    }

    // MARK: - Private Conversion Methods

    private func dtoToSession(_ dto: SessionDTO,
                              context: NSManagedObjectContext,
                              characterMap: [UUID: Character] = [:]) throws -> GameSession {
        let session = GameSession(context: context)
        session.id = dto.id
        session.title = dto.title
        session.createdAt = dto.createdAt
        session.lastPlayedAt = dto.lastPlayedAt
        session.mode = dto.mode
        session.sceneDescription = dto.sceneDescription
        session.currentSceneType = dto.currentSceneType

        for messageDTO in dto.messages {
            session.addMessage(dtoToMessage(messageDTO, context: context))
        }
        for rollDTO in dto.rolls {
            session.addRoll(dtoToRoll(rollDTO, context: context))
        }
        for characterId in dto.characterIds {
            if let character = characterMap[characterId] {
                session.addCharacter(character)
            }
        }
        return session
    }

    private func dtoToCharacter(_ dto: CharacterDTO, context: NSManagedObjectContext) throws -> Character {
        let character = Character(context: context)
        character.id = dto.id
        character.name = dto.name
        character.level = Int16(dto.level)
        character.experiencePoints = Int32(dto.experiencePoints)
        character.characterClass = dto.characterClass
        character.race = dto.race
        character.backgroundStory = dto.backgroundStory
        character.alignment = dto.alignment
        character.strength = Int16(dto.strength)
        character.dexterity = Int16(dto.dexterity)
        character.constitution = Int16(dto.constitution)
        character.intelligence = Int16(dto.intelligence)
        character.wisdom = Int16(dto.wisdom)
        character.charisma = Int16(dto.charisma)
        character.currentHP = Int16(dto.currentHP)
        character.maximumHP = Int16(dto.maximumHP)
        character.temporaryHP = Int16(dto.temporaryHP)
        character.isTemplate = dto.isTemplate

        for itemDTO in dto.inventory { _ = dtoToItem(itemDTO, context: context, character: character) }
        for conditionDTO in dto.conditions { _ = dtoToCondition(conditionDTO, context: context, character: character) }
        for spellDTO in dto.spells { _ = dtoToSpell(spellDTO, context: context, character: character) }
        return character
    }

    private func dtoToMessage(_ dto: MessageDTO, context: NSManagedObjectContext) -> Message {
        let message = Message(context: context)
        message.id = dto.id; message.role = dto.role
        message.content = dto.content; message.timestamp = dto.timestamp
        return message
    }

    private func dtoToRoll(_ dto: DiceRollDTO, context: NSManagedObjectContext) -> DiceRoll {
        let roll = DiceRoll(context: context)
        roll.id = dto.id; roll.diceType = dto.diceType
        roll.count = Int16(dto.count); roll.modifier = Int16(dto.modifier)
        roll.purpose = dto.purpose; roll.advantage = dto.advantage
        roll.results = dto.results.map { Int16($0) }; roll.timestamp = dto.timestamp
        return roll
    }

    private func dtoToItem(_ dto: ItemDTO, context: NSManagedObjectContext, character: Character) -> Item {
        let item = Item(context: context)
        item.id = dto.id; item.name = dto.name; item.type = dto.type
        item.quantity = Int16(dto.quantity); item.weight = dto.weight
        item.itemDescription = dto.description; item.isEquipped = dto.isEquipped
        item.character = character
        return item
    }

    private func dtoToCondition(_ dto: ConditionDTO, context: NSManagedObjectContext, character: Character) -> Condition {
        let condition = Condition(context: context)
        condition.id = dto.id; condition.name = dto.name; condition.type = dto.type
        condition.conditionDescription = dto.description
        condition.duration = Int16(dto.duration); condition.character = character
        return condition
    }

    private func dtoToSpell(_ dto: SpellDTO, context: NSManagedObjectContext, character: Character) -> Spell {
        let spell = Spell(context: context)
        spell.id = dto.id; spell.name = dto.name; spell.level = Int16(dto.level)
        spell.school = dto.school; spell.castingTime = dto.castingTime
        spell.range = dto.range; spell.duration = dto.duration
        spell.spellDescription = dto.description; spell.isPrepared = dto.isPrepared
        spell.character = character
        return spell
    }
}

// MARK: - Data Transfer Objects (DTOs)

struct BackupDTO: Codable, Sendable {
    let version: String
    let exportDate: Date
    let sessions: [SessionDTO]
    let characters: [CharacterDTO]
}

struct SessionDTO: Codable, Sendable {
    let id: UUID
    let title: String
    let createdAt: Date
    let lastPlayedAt: Date
    let mode: String
    let sceneDescription: String?
    let currentSceneType: String
    let messages: [MessageDTO]
    let rolls: [DiceRollDTO]
    let characterIds: [UUID]
}

struct CharacterDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let level: Int
    let experiencePoints: Int
    let characterClass: String
    let race: String
    let backgroundStory: String?
    let alignment: String?
    let strength: Int
    let dexterity: Int
    let constitution: Int
    let intelligence: Int
    let wisdom: Int
    let charisma: Int
    let currentHP: Int
    let maximumHP: Int
    let temporaryHP: Int
    let isTemplate: Bool
    let inventory: [ItemDTO]
    let conditions: [ConditionDTO]
    let spells: [SpellDTO]
}

struct MessageDTO: Codable, Sendable {
    let id: UUID
    let role: String
    let content: String
    let timestamp: Date
}

struct DiceRollDTO: Codable, Sendable {
    let id: UUID
    let diceType: String
    let count: Int
    let modifier: Int
    let purpose: String
    let advantage: String
    let results: [Int]
    let timestamp: Date
}

struct ItemDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let type: String
    let quantity: Int
    let weight: Double
    let description: String?
    let isEquipped: Bool
}

struct ConditionDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let type: String?
    let description: String?
    let duration: Int
}

struct SpellDTO: Codable, Sendable {
    let id: UUID
    let name: String
    let level: Int
    let school: String
    let castingTime: String
    let range: String
    let duration: String
    let description: String
    let isPrepared: Bool
}
