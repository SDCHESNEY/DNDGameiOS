# Core Data Model Setup Guide

**File**: `DNDGame.xcdatamodeld`  
**Location**: `DNDGame/Core/Models/`  

---

## Overview

This guide provides the exact Core Data entity definitions needed to support all Phase 1 code. Open the `.xcdatamodeld` file in Xcode and add these entities using the model editor.

---

## Entity: GameSession

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| title | String | No | - | No |
| createdAt | Date | No | - | No |
| lastPlayedAt | Date | No | - | Yes |
| mode | String | No | "solo" | No |
| sceneDescription | String | Yes | - | No |
| currentSceneType | String | No | "exploration" | No |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| messages | Message | session | To Many | Cascade |
| rolls | DiceRoll | session | To Many | Cascade |
| characters | Character | sessions | To Many | Nullify |

### Constraints
- **Unique Constraints**: id

---

## Entity: Character

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| name | String | No | - | Yes |
| level | Integer 16 | No | 1 | No |
| experiencePoints | Integer 32 | No | 0 | No |
| characterClass | String | No | - | No |
| race | String | No | - | No |
| backgroundStory | String | Yes | - | No |
| alignment | String | Yes | - | No |
| strength | Integer 16 | No | 10 | No |
| dexterity | Integer 16 | No | 10 | No |
| constitution | Integer 16 | No | 10 | No |
| intelligence | Integer 16 | No | 10 | No |
| wisdom | Integer 16 | No | 10 | No |
| charisma | Integer 16 | No | 10 | No |
| currentHP | Integer 16 | No | 10 | No |
| maximumHP | Integer 16 | No | 10 | No |
| temporaryHP | Integer 16 | No | 0 | No |
| isTemplate | Boolean | No | NO | Yes |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| sessions | GameSession | characters | To Many | Nullify |
| inventory | Item | character | To Many | Cascade |
| conditions | Condition | character | To Many | Cascade |
| spells | Spell | character | To Many | Cascade |

### Constraints
- **Unique Constraints**: id

---

## Entity: Message

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| role | String | No | - | No |
| content | String | No | - | No |
| timestamp | Date | No | - | Yes |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| session | GameSession | messages | To One | Nullify |

### Constraints
- **Unique Constraints**: id

---

## Entity: DiceRoll

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| diceType | String | No | - | No |
| count | Integer 16 | No | 1 | No |
| modifier | Integer 16 | No | 0 | No |
| purpose | String | No | "custom" | No |
| advantage | String | No | "none" | No |
| results | Transformable (Array) | No | - | No |
| timestamp | Date | No | - | Yes |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| session | GameSession | rolls | To One | Nullify |

### Constraints
- **Unique Constraints**: id

### Transformable Configuration
- **Custom Class**: `NSArray`
- **Value Transformer**: `NSSecureUnarchiveFromDataTransformer`
- **Allows External Storage**: No

---

## Entity: Item

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| name | String | No | - | No |
| type | String | No | "misc" | No |
| quantity | Integer 16 | No | 1 | No |
| weight | Double | No | 0.0 | No |
| itemDescription | String | Yes | - | No |
| isEquipped | Boolean | No | NO | No |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| character | Character | inventory | To One | Nullify |

### Constraints
- **Unique Constraints**: id

---

## Entity: Condition

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| name | String | No | - | No |
| type | String | Yes | - | No |
| conditionDescription | String | Yes | - | No |
| duration | Integer 16 | No | 0 | No |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| character | Character | conditions | To One | Nullify |

### Constraints
- **Unique Constraints**: id

---

## Entity: Spell

### Attributes
| Name | Type | Optional | Default | Indexed |
|------|------|----------|---------|---------|
| id | UUID | No | - | Yes |
| name | String | No | - | No |
| level | Integer 16 | No | 0 | No |
| school | String | No | - | No |
| castingTime | String | No | "1 action" | No |
| range | String | No | "Self" | No |
| duration | String | No | "Instantaneous" | No |
| spellDescription | String | No | - | No |
| isPrepared | Boolean | No | NO | No |

### Relationships
| Name | Destination | Inverse | Type | Delete Rule |
|------|-------------|---------|------|-------------|
| character | Character | spells | To One | Nullify |

### Constraints
- **Unique Constraints**: id

---

## Step-by-Step Instructions

### 1. Open the Model Editor
```bash
# In Xcode:
1. Navigate to DNDGame/Core/Models/DNDGame.xcdatamodeld
2. Click on the file to open the model editor
```

### 2. Add Each Entity
For each entity above:
1. Click "Add Entity" (+ button at bottom)
2. Name the entity exactly as shown
3. Add all attributes with correct types
4. Set Optional/Default/Indexed as specified
5. Add all relationships
6. Set relationship delete rules
7. Add unique constraints on `id` field

### 3. Configure Transformable Attribute (DiceRoll.results)
1. Select the `results` attribute in DiceRoll entity
2. In the Data Model Inspector (right panel):
   - Type: Transformable
   - Custom Class: NSArray
   - Value Transformer Name: NSSecureUnarchiveFromDataTransformer
   - Allows External Storage: NO

### 4. Verify Relationships
Double-check all relationship inverses are correctly set:
- GameSession.messages ↔ Message.session
- GameSession.rolls ↔ DiceRoll.session
- GameSession.characters ↔ Character.sessions
- Character.inventory ↔ Item.character
- Character.conditions ↔ Condition.character
- Character.spells ↔ Spell.character

### 5. Save and Build
1. Save the model file (⌘S)
2. Clean build folder (⌘⇧K)
3. Build project (⌘B)
4. Run tests (⌘U)

---

## Validation Checklist

After adding entities, verify:

- [ ] All 7 entities created
- [ ] All attributes have correct types
- [ ] All relationships configured with inverses
- [ ] Delete rules set correctly (Cascade vs Nullify)
- [ ] Unique constraints on all `id` fields
- [ ] Transformable attribute configured for DiceRoll.results
- [ ] Project builds without errors
- [ ] Tests run and pass

---

## Common Issues

### Issue: "Cannot find type 'GameSession' in scope"
**Solution**: The Core Data model generates entity classes automatically. Make sure the model file is saved and the project is built.

### Issue: "Relationship inverse not set"
**Solution**: Each relationship must have an inverse. Check that both sides of the relationship are configured.

### Issue: "Entity attributes don't match extensions"
**Solution**: Ensure attribute names in the model EXACTLY match those used in the extension files (case-sensitive).

### Issue: "Transformable attribute doesn't work"
**Solution**: Make sure to set the Value Transformer to `NSSecureUnarchiveFromDataTransformer` for the `results` array in DiceRoll.

---

## Model Generation

Xcode will automatically generate:
- `GameSession+CoreDataClass.swift`
- `GameSession+CoreDataProperties.swift`
- (and similar for all other entities)

These are in the DerivedData folder. Our extension files add business logic on top of these.

---

## Testing

Once the model is set up, run the test suite:

```bash
xcodebuild test \
  -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

Expected: 65+ tests passing ✅

---

## Reference Files

The following extension files depend on these entities:
- `GameSession+Extensions.swift` → GameSession entity
- `Character+Extensions.swift` → Character entity
- `Message+Extensions.swift` → Message entity
- `DiceRoll+Extensions.swift` → DiceRoll entity
- `Item+Extensions.swift` → Item entity
- `Condition+Extensions.swift` → Condition entity
- `Spell+Extensions.swift` → Spell entity

---

**Last Updated**: November 16, 2025  
**Status**: Ready for implementation in Xcode
