//
//  Item+Extensions.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import Foundation
import CoreData

// MARK: - ItemType Enum
enum ItemType: String, Codable, CaseIterable {
    case weapon = "weapon"
    case armor = "armor"
    case potion = "potion"
    case scroll = "scroll"
    case tool = "tool"
    case treasure = "treasure"
    case misc = "misc"
}

// MARK: - Item Extension
extension Item {
    
    /// Convenience initializer for creating a new item
    convenience init(context: NSManagedObjectContext,
                    name: String,
                    type: ItemType = .misc,
                    quantity: Int = 1,
                    weight: Double = 0.0,
                    description: String? = nil,
                    character: Character? = nil) {
        self.init(context: context)
        self.id = UUID()
        self.name = name
        self.type = type.rawValue
        self.quantity = Int16(quantity)
        self.weight = weight
        self.itemDescription = description
        self.isEquipped = false
        self.character = character
    }
    
    /// Computed property for item type
    var itemType: ItemType {
        get { ItemType(rawValue: type ?? "") ?? .misc }
        set { type = newValue.rawValue }
    }
    
    /// Check if item is usable (potions, scrolls)
    var isUsable: Bool {
        return itemType == .potion || itemType == .scroll
    }
    
    /// Check if item is equipable (weapons, armor)
    var isEquipable: Bool {
        return itemType == .weapon || itemType == .armor
    }
    
    /// Total weight for all items in stack
    var totalWeight: Double {
        return weight * Double(quantity)
    }
    
    /// Increase quantity
    func increaseQuantity(by amount: Int = 1) {
        quantity += Int16(amount)
    }
    
    /// Decrease quantity (returns true if item should be removed)
    @discardableResult
    func decreaseQuantity(by amount: Int = 1) -> Bool {
        quantity -= Int16(amount)
        return quantity <= 0
    }
}

// MARK: - Fetch Requests
extension Item {
    /// Fetch request for items of a character
    static func fetchRequest(for character: Character) -> NSFetchRequest<Item> {
        let request = NSFetchRequest<Item>(entityName: "Item")
        request.predicate = NSPredicate(format: "character == %@", character)
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Item.type, ascending: true),
            NSSortDescriptor(keyPath: \Item.name, ascending: true)
        ]
        return request
    }
}
