# LLM Dungeon Master RPG — iOS Native Application

A cooperative, text-first, Dungeons & Dragons–style role‑playing game for iOS where on-device Apple Intelligence or OpenAI API plays the Dungeon Master (DM). Players experience immersive solo adventures with SwiftUI, leveraging on-device ML for privacy and responsiveness, with local CoreData persistence for complete offline capability.

> Trademark note: "Dungeons & Dragons" is property of Wizards of the Coast. This project is a fan‑made, non‑commercial homage. Use only content permitted by the SRD 5.1 or original material; do not distribute proprietary D&D content.

## Vision

- Bring the magic of a great DM to iOS users, on demand, with rich native UI and collaborative storytelling.
- Privacy-first architecture: leverage Apple Intelligence for on-device inference when possible.
- Seamless offline experience with local persistence; optional cloud backup via iCloud.
- Future multiplayer via peer-to-peer (Multipeer Connectivity / SharePlay) without centralized servers.

## iOS-Specific Features

- **Native SwiftUI interface** with adaptive layouts for iPhone and iPad
- **Apple Intelligence integration** (iOS 18+) for on-device LLM inference
- **Fallback to OpenAI API** when on-device models are insufficient or unavailable
- **Haptic feedback** for dice rolls, combat hits, critical moments
- **Widgets** for quick session resume and character status
- **Siri integration** for hands-free play ("Hey Siri, tell the DM I want to search the room")
- **Live Activities** for ongoing combat encounters
- **SharePlay** ready for future multiplayer sessions
- **Handoff support** between iPhone, iPad, and Mac (future)

## Core Features (Phase 1 - Solo Play)

- **On-device DM**: Apple Intelligence or OpenAI-powered narrative engine
- **Rich character sheets**: Interactive, swipeable character management
- **Dice roller**: Physics-based 3D dice with satisfying animations and haptics
- **Session persistence**: CoreData for offline-first storage
- **Character portfolio**: Pre-built archetypes and custom creation
- **Session journal**: Automatic adventure log with search and bookmarks
- **Audio ambience**: Optional background music and sound effects
- **Accessibility**: VoiceOver support, Dynamic Type, high contrast modes

## Future Features (Phase 2 - Multiplayer)

- **Peer-to-peer multiplayer**: No central server required
- **Multipeer Connectivity**: Local network sessions (same WiFi)
- **SharePlay integration**: Play remotely over FaceTime
- **Shared session state**: CRDT-based conflict-free state merging
- **Party management**: Invite players via AirDrop, Messages, or QR codes
- **Turn synchronization**: Fair initiative tracking across devices
- **Voice chat integration**: Optional in-app voice or FaceTime audio
- **Async play**: Turn-based mode for play-by-post style games

---

## Architecture Overview

### Technology Stack

- **Language**: Swift 6 with strict concurrency
- **UI Framework**: SwiftUI with Observation framework
- **Persistence**: CoreData with CloudKit sync (optional)
- **ML Framework**: Apple Intelligence (CoreML/MLX), fallback to OpenAI API
- **Networking**: URLSession for API calls, Multipeer Connectivity for P2P
- **Audio**: AVFoundation for ambience and sound effects
- **Platform**: iOS 18+, iPadOS 18+, with backwards compatibility to iOS 17

### App Architecture (MVVM + Repository Pattern)

```
┌─────────────────────────────────────────────┐
│            SwiftUI Views                    │
│  (Character, Session, Dice, Journal)        │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│         ViewModels (@Observable)            │
│  SessionViewModel, CharacterViewModel, etc. │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│           Service Layer                     │
│  DMService, RulesEngine, DiceService        │
└──────────────┬──────────────────────────────┘
               │
┌──────────────┴──────────────────────────────┐
│                                              │
▼                                              ▼
┌──────────────────┐              ┌────────────────────┐
│  LLM Provider    │              │  Repository Layer  │
│  - Apple Intel.  │              │  CoreData / iCloud │
│  - OpenAI API    │              └────────────────────┘
└──────────────────┘
```

---

## LLM Integration Strategy

### Apple Intelligence (Primary - iOS 18+)

**Benefits:**
- Complete privacy: all inference on-device
- No API costs or rate limits
- Works offline
- Low latency for short responses
- Respects user's "Apple Intelligence & Siri" settings

**Limitations:**
- Model size constraints (smaller than GPT-4)
- May require prompt optimization for brevity
- Only available on compatible devices (A17 Pro+, M1+)

**Implementation approach:**
```swift
// Use MLX or CoreML for on-device inference
actor AppleIntelligenceDMService: DMServiceProtocol {
    private let model: LanguageModel
    
    func generateResponse(
        context: SessionContext,
        playerAction: String
    ) async throws -> DMResponse {
        let prompt = buildPrompt(context: context, action: playerAction)
        let response = try await model.generate(prompt, maxTokens: 300)
        return parseDMResponse(response)
    }
}
```

### OpenAI API (Fallback)

**When to use:**
- Device doesn't support Apple Intelligence
- User explicitly prefers cloud AI
- Complex encounters requiring longer context
- User has configured OpenAI API key

**Implementation:**
```swift
actor OpenAIDMService: DMServiceProtocol {
    private let apiKey: String
    private let client: URLSession
    
    func generateResponse(
        context: SessionContext,
        playerAction: String
    ) async throws -> DMResponse {
        let messages = buildChatMessages(context: context, action: playerAction)
        let request = OpenAIRequest(model: "gpt-4o-mini", messages: messages)
        let response = try await client.data(for: request)
        return try JSONDecoder().decode(DMResponse.self, from: response.0)
    }
}
```

### Hybrid Strategy
- Detect device capabilities at launch
- Prioritize Apple Intelligence when available
- Allow user override in Settings
- Graceful degradation for older devices

---

## Core Domain Model

```swift
// MARK: - Session
@Model
class GameSession {
    @Attribute(.unique) var id: UUID
    var title: String
    var createdAt: Date
    var lastPlayedAt: Date
    var mode: SessionMode // .solo, .multiplayer (future)
    var sceneState: SceneState
    var worldFlags: [String: String]
    
    @Relationship(deleteRule: .cascade)
    var messages: [Message]
    
    @Relationship(deleteRule: .cascade)
    var rolls: [DiceRoll]
    
    @Relationship
    var characters: [Character]
}

enum SessionMode: Codable {
    case solo
    case multiplayer // Phase 2
}

// MARK: - Character
@Model
class Character {
    @Attribute(.unique) var id: UUID
    var name: String
    var level: Int
    var characterClass: CharacterClass
    var race: CharacterRace
    var stats: AbilityScores
    var hp: HitPoints
    var inventory: [Item]
    var conditions: [Condition]
    var spellSlots: SpellSlots?
    var proficiencies: Proficiencies
    
    var isTemplate: Bool // Pre-built archetype
    var customization: CharacterCustomization?
}

// MARK: - Message
@Model
class Message {
    @Attribute(.unique) var id: UUID
    var role: MessageRole // .dm, .player, .system
    var content: String
    var timestamp: Date
    var metadata: MessageMetadata?
}

enum MessageRole: String, Codable {
    case dm
    case player
    case system
}

// MARK: - Dice Roll
@Model
class DiceRoll {
    @Attribute(.unique) var id: UUID
    var formula: String // "1d20+5"
    var result: Int
    var breakdown: [Int] // Individual die results
    var modifier: Int
    var advantage: RollAdvantage?
    var purpose: String? // "Perception check"
    var timestamp: Date
}

enum RollAdvantage: String, Codable {
    case advantage
    case disadvantage
}

// MARK: - Supporting Types
struct AbilityScores: Codable {
    var strength: Int
    var dexterity: Int
    var constitution: Int
    var intelligence: Int
    var wisdom: Int
    var charisma: Int
    
    func modifier(for ability: Ability) -> Int {
        let score = value(for: ability)
        return (score - 10) / 2
    }
}

struct HitPoints: Codable {
    var current: Int
    var maximum: Int
    var temporary: Int
}

enum CharacterClass: String, Codable, CaseIterable {
    case fighter, wizard, rogue, cleric
    case ranger, bard, paladin, warlock
    case monk, druid, barbarian, sorcerer
}

enum CharacterRace: String, Codable, CaseIterable {
    case human, elf, dwarf, halfling
    case dragonborn, gnome, halfElf, halfOrc
    case tiefling
}
```

---

## SwiftUI Interface Design

### Main Navigation Structure

```
TabView
├─ Active Session (if any)
├─ Character Portfolio
├─ New Adventure
└─ Settings
```

### Session View (Main Gameplay)

```swift
struct SessionView: View {
    @State private var viewModel: SessionViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            // Scene header with title and summary
            SceneHeaderView(scene: viewModel.currentScene)
            
            // Scrollable message feed (DM narration + player actions)
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
            }
            
            // Action bar with quick actions and dice
            ActionBar(
                onAction: viewModel.sendAction,
                onDiceRoll: viewModel.rollDice,
                onInventory: viewModel.showInventory
            )
            
            // Input composer
            MessageComposer(onSend: viewModel.sendMessage)
        }
        .sheet(item: $viewModel.activeSheet) { sheet in
            sheetContent(for: sheet)
        }
    }
}
```

### Character Sheet View

```swift
struct CharacterSheetView: View {
    let character: Character
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header: name, class, race, level
                CharacterHeaderCard(character: character)
                
                // Ability scores with modifiers (interactive for checks)
                AbilityScoresGrid(scores: character.stats)
                
                // HP and conditions
                HealthStatusCard(hp: character.hp, conditions: character.conditions)
                
                // Skills and proficiencies
                SkillsListView(character: character)
                
                // Inventory with drag-to-use
                InventoryGridView(items: character.inventory)
                
                // Spells (if applicable)
                if let slots = character.spellSlots {
                    SpellbookView(spellSlots: slots)
                }
            }
            .padding()
        }
        .navigationTitle(character.name)
    }
}
```

### Dice Roller View

```swift
struct DiceRollerView: View {
    @State private var selectedDice: DiceType = .d20
    @State private var modifier: Int = 0
    @State private var advantage: RollAdvantage?
    @State private var isRolling = false
    @State private var result: DiceRoll?
    
    var body: some View {
        VStack(spacing: 30) {
            // 3D dice visualization (SceneKit or RealityKit)
            DiceSceneView(
                diceType: selectedDice,
                isRolling: $isRolling,
                result: $result
            )
            .frame(height: 300)
            
            // Dice selection
            DicePickerView(selection: $selectedDice)
            
            // Modifier input
            ModifierStepper(value: $modifier)
            
            // Advantage toggle
            AdvantageToggle(selection: $advantage)
            
            // Roll button
            Button("Roll") {
                rollDice()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isRolling)
            
            // Result display
            if let result {
                DiceResultCard(roll: result)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding()
    }
    
    private func rollDice() {
        isRolling = true
        Task {
            let roll = await DiceService.shared.roll(
                selectedDice,
                modifier: modifier,
                advantage: advantage
            )
            await MainActor.run {
                withAnimation(.spring()) {
                    result = roll
                    isRolling = false
                }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
        }
    }
}
```

---

## Service Layer

### DMService Protocol

```swift
protocol DMServiceProtocol: Actor {
    func startSession(withCharacter character: Character) async throws -> SceneState
    func generateResponse(
        context: SessionContext,
        playerAction: String
    ) async throws -> DMResponse
    func handleCheck(
        skill: Skill,
        dc: Int,
        roll: DiceRoll
    ) async throws -> CheckOutcome
}

struct SessionContext {
    let sessionID: UUID
    let recentMessages: [Message]
    let characters: [Character]
    let worldFlags: [String: String]
    let sceneState: SceneState
}

struct DMResponse {
    let narrative: String
    let choices: [String]? // Suggested actions
    let requiresRoll: RollRequest?
    let stateUpdates: [StateUpdate]
}

struct RollRequest {
    let skill: Skill
    let dc: Int // Not revealed to player
    let purpose: String // "to pick the lock"
}

enum StateUpdate {
    case damageHP(characterID: UUID, amount: Int)
    case addCondition(characterID: UUID, condition: Condition)
    case addItem(characterID: UUID, item: Item)
    case updateWorldFlag(key: String, value: String)
    case startCombat(enemies: [Enemy])
}
```

### Rules Engine

```swift
actor RulesEngine {
    func performAbilityCheck(
        ability: Ability,
        dc: Int,
        character: Character,
        advantage: RollAdvantage? = nil
    ) async -> CheckOutcome {
        let modifier = character.stats.modifier(for: ability)
        let roll = await DiceService.shared.roll(.d20, modifier: modifier, advantage: advantage)
        
        let success = roll.result >= dc
        return CheckOutcome(
            roll: roll,
            dc: dc,
            success: success,
            criticalSuccess: roll.breakdown.first == 20,
            criticalFailure: roll.breakdown.first == 1
        )
    }
    
    func performAttack(
        attacker: Character,
        target: Enemy,
        weapon: Weapon
    ) async -> AttackOutcome {
        let attackModifier = attacker.stats.modifier(for: weapon.ability) + attacker.proficiencyBonus
        let attackRoll = await DiceService.shared.roll(.d20, modifier: attackModifier)
        
        if attackRoll.breakdown.first == 20 {
            // Critical hit
            let damage = await rollDamage(weapon: weapon, critical: true)
            return AttackOutcome(roll: attackRoll, hit: true, damage: damage, critical: true)
        } else if attackRoll.result >= target.ac {
            let damage = await rollDamage(weapon: weapon, critical: false)
            return AttackOutcome(roll: attackRoll, hit: true, damage: damage, critical: false)
        } else {
            return AttackOutcome(roll: attackRoll, hit: false, damage: 0, critical: false)
        }
    }
    
    private func rollDamage(weapon: Weapon, critical: Bool) async -> Int {
        let diceCount = critical ? weapon.damageDice.count * 2 : weapon.damageDice.count
        var total = weapon.damageModifier
        
        for _ in 0..<diceCount {
            let roll = await DiceService.shared.roll(weapon.damageDice.type)
            total += roll.result
        }
        
        return total
    }
}
```

### Dice Service

```swift
actor DiceService {
    static let shared = DiceService()
    
    private let rng = SystemRandomNumberGenerator()
    
    func roll(
        _ type: DiceType,
        count: Int = 1,
        modifier: Int = 0,
        advantage: RollAdvantage? = nil
    ) async -> DiceRoll {
        var rolls: [Int] = []
        
        if let advantage {
            // Roll twice, take higher/lower
            let roll1 = rollDie(type)
            let roll2 = rollDie(type)
            rolls = [roll1, roll2]
            
            let chosen = advantage == .advantage ? max(roll1, roll2) : min(roll1, roll2)
            return DiceRoll(
                id: UUID(),
                formula: "\(count)d\(type.rawValue)\(modifierString(modifier)) (\(advantage.rawValue))",
                result: chosen + modifier,
                breakdown: rolls,
                modifier: modifier,
                advantage: advantage,
                purpose: nil,
                timestamp: Date()
            )
        } else {
            // Standard roll
            for _ in 0..<count {
                rolls.append(rollDie(type))
            }
            
            let total = rolls.reduce(0, +) + modifier
            return DiceRoll(
                id: UUID(),
                formula: "\(count)d\(type.rawValue)\(modifierString(modifier))",
                result: total,
                breakdown: rolls,
                modifier: modifier,
                advantage: nil,
                purpose: nil,
                timestamp: Date()
            )
        }
    }
    
    private func rollDie(_ type: DiceType) -> Int {
        Int.random(in: 1...type.rawValue, using: &rng)
    }
    
    private func modifierString(_ modifier: Int) -> String {
        guard modifier != 0 else { return "" }
        return modifier > 0 ? "+\(modifier)" : "\(modifier)"
    }
}

enum DiceType: Int, CaseIterable {
    case d4 = 4
    case d6 = 6
    case d8 = 8
    case d10 = 10
    case d12 = 12
    case d20 = 20
    case d100 = 100
}
```

---

## Persistence Strategy

### CoreData Stack

```swift
actor PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "RPGModel")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Enable CloudKit sync (optional)
        if let description = container.persistentStoreDescriptions.first {
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
                containerIdentifier: "iCloud.com.yourcompany.rpgdm"
            )
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
```

### Session Repository

```swift
actor SessionRepository {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func createSession(
        title: String,
        characters: [Character],
        mode: SessionMode = .solo
    ) throws -> GameSession {
        let session = GameSession(context: context)
        session.id = UUID()
        session.title = title
        session.mode = mode
        session.createdAt = Date()
        session.lastPlayedAt = Date()
        session.characters = characters
        
        try context.save()
        return session
    }
    
    func fetchActiveSessions() throws -> [GameSession] {
        let request = GameSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \GameSession.lastPlayedAt, ascending: false)]
        return try context.fetch(request)
    }
    
    func addMessage(
        to session: GameSession,
        role: MessageRole,
        content: String
    ) throws {
        let message = Message(context: context)
        message.id = UUID()
        message.role = role
        message.content = content
        message.timestamp = Date()
        session.messages.append(message)
        session.lastPlayedAt = Date()
        
        try context.save()
    }
    
    func addRoll(
        to session: GameSession,
        roll: DiceRoll
    ) throws {
        session.rolls.append(roll)
        session.lastPlayedAt = Date()
        try context.save()
    }
}
```

### Export/Import

```swift
struct SessionExporter {
    func export(session: GameSession) throws -> Data {
        let exportable = ExportableSession(from: session)
        return try JSONEncoder().encode(exportable)
    }
    
    func `import`(data: Data, into context: NSManagedObjectContext) throws -> GameSession {
        let exportable = try JSONDecoder().decode(ExportableSession.self, from: data)
        return try exportable.toGameSession(in: context)
    }
}

struct ExportableSession: Codable {
    let id: UUID
    let title: String
    let createdAt: Date
    let messages: [ExportableMessage]
    let characters: [ExportableCharacter]
    let rolls: [DiceRoll]
    
    init(from session: GameSession) {
        self.id = session.id
        self.title = session.title
        self.createdAt = session.createdAt
        self.messages = session.messages.map(ExportableMessage.init)
        self.characters = session.characters.map(ExportableCharacter.init)
        self.rolls = session.rolls
    }
}
```

---

## Character Portfolio & Templates

### Pre-built Templates

```swift
enum CharacterTemplate: String, CaseIterable {
    case guardianFighter = "The Guardian"
    case battleWizard = "The Battle Mage"
    case shadowRogue = "The Shadow"
    case lifeCleric = "The Healer"
    case beastRanger = "The Beast Master"
    case lorekeeper = "The Lorekeeper Bard"
    
    var characterClass: CharacterClass {
        switch self {
        case .guardianFighter: return .fighter
        case .battleWizard: return .wizard
        case .shadowRogue: return .rogue
        case .lifeCleric: return .cleric
        case .beastRanger: return .ranger
        case .lorekeeper: return .bard
        }
    }
    
    var suggestedRace: CharacterRace {
        switch self {
        case .guardianFighter: return .human
        case .battleWizard: return .elf
        case .shadowRogue: return .halfling
        case .lifeCleric: return .dwarf
        case .beastRanger: return .halfElf
        case .lorekeeper: return .gnome
        }
    }
    
    var startingStats: AbilityScores {
        // Standard array: 15, 14, 13, 12, 10, 8
        switch self {
        case .guardianFighter:
            return AbilityScores(strength: 15, dexterity: 12, constitution: 14, intelligence: 8, wisdom: 10, charisma: 13)
        case .battleWizard:
            return AbilityScores(strength: 8, dexterity: 12, constitution: 13, intelligence: 15, wisdom: 14, charisma: 10)
        case .shadowRogue:
            return AbilityScores(strength: 10, dexterity: 15, constitution: 12, intelligence: 13, wisdom: 14, charisma: 8)
        case .lifeCleric:
            return AbilityScores(strength: 13, dexterity: 8, constitution: 14, intelligence: 10, wisdom: 15, charisma: 12)
        case .beastRanger:
            return AbilityScores(strength: 12, dexterity: 15, constitution: 13, intelligence: 10, wisdom: 14, charisma: 8)
        case .lorekeeper:
            return AbilityScores(strength: 8, dexterity: 12, constitution: 13, intelligence: 14, wisdom: 10, charisma: 15)
        }
    }
    
    func createCharacter(name: String) -> Character {
        let character = Character()
        character.id = UUID()
        character.name = name
        character.level = 1
        character.characterClass = characterClass
        character.race = suggestedRace
        character.stats = startingStats
        character.hp = HitPoints(current: 10, maximum: 10, temporary: 0)
        character.isTemplate = true
        return character
    }
}
```

### Custom Character Builder

```swift
@Observable
class CharacterBuilderViewModel {
    var name: String = ""
    var selectedClass: CharacterClass = .fighter
    var selectedRace: CharacterRace = .human
    var abilityScores: AbilityScores = .standard
    var background: Background = .folkHero
    var selectedSkills: Set<Skill> = []
    
    var isValid: Bool {
        !name.isEmpty && selectedSkills.count >= skillChoiceCount
    }
    
    var skillChoiceCount: Int {
        // Class + background determines available skills
        return 4
    }
    
    func createCharacter() -> Character {
        let character = Character()
        character.id = UUID()
        character.name = name
        character.level = 1
        character.characterClass = selectedClass
        character.race = selectedRace
        character.stats = abilityScores
        character.hp = calculateStartingHP()
        character.isTemplate = false
        character.customization = CharacterCustomization(
            background: background,
            skills: Array(selectedSkills)
        )
        return character
    }
    
    private func calculateStartingHP() -> HitPoints {
        let conModifier = abilityScores.modifier(for: .constitution)
        let hitDie = selectedClass.hitDie
        let maxHP = hitDie + conModifier
        return HitPoints(current: maxHP, maximum: maxHP, temporary: 0)
    }
}
```

---

## DM System Prompt (Optimized for On-Device)

```swift
struct DMPromptBuilder {
    func buildSystemPrompt(campaign: CampaignSettings) -> String {
        """
        You are the Dungeon Master for a D&D 5e adventure. Be concise, vivid, and fair.
        
        **Campaign**: \(campaign.title)
        **Tone**: \(campaign.tone.rawValue)
        **Content rating**: \(campaign.contentRating.rawValue)
        
        **Rules**:
        - Use D&D 5e SRD mechanics
        - Request rolls when outcomes are uncertain (format: "Roll [skill] check")
        - Never reveal DCs before rolls
        - Keep responses under 250 words in exploration, 100 words in combat
        - End each response with 2-3 clear choices or ask for player action
        
        **Scene format**:
        [Vivid 2-3 sentence description]
        [NPCs, threats, or clues if relevant]
        [Question or choices]
        
        **Combat format**:
        [Action result in 1 sentence]
        [HP changes, conditions applied]
        [Enemy's turn or next player prompt]
        
        **Safety**: Avoid graphic violence, sexual content, or player-vs-player conflict unless explicitly permitted.
        """
    }
    
    func buildUserPrompt(context: SessionContext, action: String) -> String {
        var prompt = "**Current scene**: \(context.sceneState.description)\n\n"
        
        // Recent history (last 3 exchanges)
        let recentMessages = context.recentMessages.suffix(6)
        for message in recentMessages {
            prompt += "**\(message.role.rawValue.capitalized)**: \(message.content)\n"
        }
        
        // Character status
        for character in context.characters {
            prompt += "\n**\(character.name)** (Lvl \(character.level) \(character.characterClass.rawValue.capitalized)): "
            prompt += "HP \(character.hp.current)/\(character.hp.maximum)"
            if !character.conditions.isEmpty {
                prompt += ", Conditions: \(character.conditions.map(\.name).joined(separator: ", "))"
            }
        }
        
        prompt += "\n\n**Player action**: \(action)\n\nDM response:"
        return prompt
    }
}
```

---

## Phase 2: Multiplayer Architecture (Future)

### P2P Communication Strategy

**No centralized server** — all coordination via peer-to-peer protocols:

1. **Session Discovery**:
   - Host creates session and advertises via Multipeer Connectivity (Bonjour)
   - Or generates invite link/QR code for SharePlay
   - Friends discover nearby sessions or join via link

2. **State Synchronization**:
   - Use **CRDT (Conflict-free Replicated Data Types)** for session state
   - Each device maintains full session state
   - Changes broadcast to all peers with vector clocks
   - Automatic conflict resolution without central authority

3. **Turn Order & Authority**:
   - Initiative order agreed upon at combat start
   - Active player has "turn lock" (logical token passed P2P)
   - All peers validate actions against local rules engine
   - DM responses generated on host device, then broadcast

4. **Network Modes**:
   - **Local WiFi**: Multipeer Connectivity for low-latency same-room play
   - **Remote**: SharePlay over FaceTime for internet play
   - **Async**: Turn-based with push notifications, no real-time connection required

### CRDT Implementation Sketch

```swift
// Simplified CRDT for session state
struct SessionCRDT {
    var siteID: UUID // This device's unique ID
    var clock: VectorClock
    var operations: [Operation]
    
    mutating func addMessage(_ message: Message) {
        clock.increment(site: siteID)
        let op = Operation(
            id: UUID(),
            siteID: siteID,
            timestamp: clock.copy(),
            type: .addMessage(message)
        )
        operations.append(op)
        broadcast(op)
    }
    
    func merge(with remote: SessionCRDT) -> SessionCRDT {
        var merged = self
        
        // Merge operations, resolve conflicts by timestamp
        let allOps = (operations + remote.operations)
            .sorted { $0.timestamp < $1.timestamp }
            .uniqued(on: \.id)
        
        merged.operations = allOps
        merged.clock = clock.merge(with: remote.clock)
        
        return merged
    }
}

struct VectorClock: Comparable {
    private var clocks: [UUID: Int] = [:]
    
    mutating func increment(site: UUID) {
        clocks[site, default: 0] += 1
    }
    
    func merge(with other: VectorClock) -> VectorClock {
        var merged = VectorClock()
        let allSites = Set(clocks.keys).union(other.clocks.keys)
        
        for site in allSites {
            merged.clocks[site] = max(clocks[site] ?? 0, other.clocks[site] ?? 0)
        }
        
        return merged
    }
    
    static func < (lhs: VectorClock, rhs: VectorClock) -> Bool {
        // Implement partial ordering for vector clocks
        // ...
    }
}
```

### Multipeer Connectivity Integration

```swift
actor MultiplayerSession: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate {
    private var session: MCSession
    private var advertiser: MCNearbyServiceAdvertiser?
    private let serviceType = "rpg-dm-game"
    
    private(set) var connectedPeers: [MCPeerID] = []
    private(set) var sessionCRDT: SessionCRDT
    
    func host(sessionName: String) {
        let peerID = MCPeerID(displayName: UIDevice.current.name)
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
        
        advertiser = MCNearbyServiceAdvertiser(
            peer: peerID,
            discoveryInfo: ["sessionName": sessionName],
            serviceType: serviceType
        )
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
    }
    
    func broadcast(_ operation: Operation) {
        guard !connectedPeers.isEmpty else { return }
        
        let data = try? JSONEncoder().encode(operation)
        try? session.send(data!, toPeers: connectedPeers, with: .reliable)
    }
    
    // MCSessionDelegate methods
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        switch state {
        case .connected:
            connectedPeers.append(peerID)
            // Send full session state to new peer
            syncFullState(to: peerID)
        case .notConnected:
            connectedPeers.removeAll { $0 == peerID }
        case .connecting:
            break
        @unknown default:
            break
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let operation = try? JSONDecoder().decode(Operation.self, from: data) else { return }
        
        // Merge remote operation into local CRDT
        sessionCRDT.merge(operation: operation)
        
        // Notify UI of state change
        NotificationCenter.default.post(name: .sessionStateChanged, object: nil)
    }
}
```

### SharePlay Integration

```swift
import GroupActivities

struct RPGSessionActivity: GroupActivity {
    let sessionID: UUID
    let sessionName: String
    
    var metadata: GroupActivityMetadata {
        var metadata = GroupActivityMetadata()
        metadata.title = sessionName
        metadata.type = .generic
        metadata.supportsContinuationOnTV = false
        return metadata
    }
}

@Observable
class SharePlayViewModel {
    private var groupSession: GroupSession<RPGSessionActivity>?
    private var messenger: GroupSessionMessenger?
    
    func startSharePlay(sessionID: UUID, name: String) async throws {
        let activity = RPGSessionActivity(sessionID: sessionID, sessionName: name)
        
        switch await activity.prepareForActivation() {
        case .activationPreferred:
            _ = try await activity.activate()
        case .activationDisabled:
            throw SharePlayError.disabled
        case .cancelled:
            throw SharePlayError.cancelled
        @unknown default:
            break
        }
    }
    
    func configureGroupSession(_ groupSession: GroupSession<RPGSessionActivity>) {
        self.groupSession = groupSession
        self.messenger = GroupSessionMessenger(session: groupSession)
        
        groupSession.join()
        
        // Listen for messages from other participants
        Task {
            for await (message, sender) in messenger!.messages(of: SessionMessage.self) {
                handleRemoteMessage(message, from: sender)
            }
        }
    }
    
    func broadcast(_ message: SessionMessage) async throws {
        try await messenger?.send(message)
    }
}
```

---

## Widgets & Live Activities

### Session Resume Widget

```swift
struct SessionWidget: Widget {
    let kind: String = "SessionWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SessionProvider()) { entry in
            SessionWidgetView(entry: entry)
        }
        .configurationDisplayName("Active Adventure")
        .description("Resume your current adventure")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct SessionWidgetView: View {
    let entry: SessionEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "dice.fill")
                    .foregroundStyle(.red)
                Text(entry.sessionName)
                    .font(.headline)
            }
            
            Text(entry.lastScene)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            
            HStack {
                ForEach(entry.characters) { character in
                    CharacterAvatarView(character: character)
                }
                Spacer()
                Text(entry.playTime)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .widgetURL(URL(string: "rpgdm://session/\(entry.sessionID)")!)
    }
}
```

### Combat Live Activity

```swift
struct CombatAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var currentTurn: String
        var playerHP: Int
        var playerMaxHP: Int
        var enemyCount: Int
        var round: Int
    }
    
    var sessionName: String
}

struct CombatLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CombatAttributes.self) { context in
            // Lock screen/banner UI
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: "⚔️")
                    Text("Round \(context.state.round)")
                        .font(.caption.weight(.semibold))
                }
                
                Text("Turn: \(context.state.currentTurn)")
                    .font(.subheadline)
                
                HStack {
                    ProgressView(value: Double(context.state.playerHP), total: Double(context.state.playerMaxHP))
                        .tint(.red)
                    Text("\(context.state.playerHP)/\(context.state.playerMaxHP) HP")
                        .font(.caption2)
                }
                
                Text("\(context.state.enemyCount) enemies remain")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI
                DynamicIslandExpandedRegion(.leading) {
                    Label("Round \(context.state.round)", systemImage: "⚔️")
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.currentTurn)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.playerHP) HP")
                }
            } compactLeading: {
                Image(systemName: "⚔️")
            } compactTrailing: {
                Text("\(context.state.playerHP)")
                    .foregroundStyle(.red)
            } minimal: {
                Image(systemName: "⚔️")
            }
        }
    }
}
```

---

## Siri & Shortcuts Integration

### App Intents

```swift
import AppIntents

struct ResumeSessionIntent: AppIntent {
    static var title: LocalizedStringResource = "Resume Adventure"
    static var description = IntentDescription("Continue your current RPG session")
    
    func perform() async throws -> some IntentResult & OpensIntent {
        let activeSession = try await SessionRepository.shared.fetchActiveSession()
        
        return .result(opensIntent: OpenSessionIntent(sessionID: activeSession.id))
    }
}

struct RollDiceIntent: AppIntent {
    static var title: LocalizedStringResource = "Roll Dice"
    static var description = IntentDescription("Roll RPG dice")
    
    @Parameter(title: "Dice Type")
    var diceType: DiceTypeEntity
    
    @Parameter(title: "Modifier", default: 0)
    var modifier: Int
    
    func perform() async throws -> some IntentResult & ReturnsValue<Int> {
        let roll = await DiceService.shared.roll(
            diceType.toDiceType(),
            modifier: modifier
        )
        
        return .result(value: roll.result)
    }
}

struct SendActionIntent: AppIntent {
    static var title: LocalizedStringResource = "Tell the DM"
    static var description = IntentDescription("Send an action to the Dungeon Master")
    
    @Parameter(title: "Action")
    var action: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let sessionVM = await getActiveSessionViewModel()
        let response = try await sessionVM.sendAction(action)
        
        return .result(dialog: IntentDialog(response.narrative))
    }
}
```

### Shortcuts Setup

```swift
struct RPGShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ResumeSessionIntent(),
            phrases: [
                "Resume my adventure in \(.applicationName)",
                "Continue playing \(.applicationName)"
            ],
            shortTitle: "Resume Adventure",
            systemImageName: "dice.fill"
        )
        
        AppShortcut(
            intent: RollDiceIntent(),
            phrases: [
                "Roll a \(\.$diceType) in \(.applicationName)",
                "Roll dice in \(.applicationName)"
            ],
            shortTitle: "Roll Dice",
            systemImageName: "die.face.5"
        )
        
        AppShortcut(
            intent: SendActionIntent(),
            phrases: [
                "Tell the DM \(\.$action)",
                "I want to \(\.$action) in \(.applicationName)"
            ],
            shortTitle: "Tell the DM",
            systemImageName: "bubble.left"
        )
    }
}
```

---

## Accessibility

### VoiceOver Support

- All interactive elements have clear accessibility labels
- Dice rolls announced with result and purpose
- Combat state changes announced (damage, conditions)
- Character stats readable with custom rotors
- Scene descriptions automatically read when updated

### Dynamic Type

- All text scales appropriately
- Minimum touch target size of 44x44
- Simplified layouts at accessibility sizes

### Other Features

- Reduce Motion: disable dice animations, use instant transitions
- Increase Contrast: adjust colors, borders, and shadows
- Closed Captions: if audio narration added (future)
- Voice Control: custom voice commands for common actions

---

## Audio & Haptics

### Ambient Audio

```swift
actor AudioManager {
    private var ambientPlayer: AVAudioPlayer?
    private var soundEffects: [SoundEffect: AVAudioPlayer] = [:]
    
    func playAmbient(_ track: AmbientTrack) {
        guard let url = Bundle.main.url(forResource: track.rawValue, withExtension: "mp3") else { return }
        
        ambientPlayer = try? AVAudioPlayer(contentsOf: url)
        ambientPlayer?.numberOfLoops = -1
        ambientPlayer?.volume = 0.3
        ambientPlayer?.play()
    }
    
    func playSoundEffect(_ effect: SoundEffect) {
        guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav") else { return }
        
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 0.5
        player?.play()
        soundEffects[effect] = player
    }
}

enum AmbientTrack: String {
    case tavern
    case dungeon
    case forest
    case combat
    case town
}

enum SoundEffect: String {
    case diceRoll
    case criticalHit
    case levelUp
    case discovery
    case damage
    case healing
}
```

### Haptic Patterns

```swift
actor HapticManager {
    func playDiceRoll() {
        let engine = CHHapticEngine.shared
        
        var events: [CHHapticEvent] = []
        
        // Rattling sound
        for i in 0..<5 {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [intensity, sharpness],
                relativeTime: TimeInterval(i) * 0.1
            )
            events.append(event)
        }
        
        // Landing impact
        let finalIntensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
        let finalSharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
        let finalEvent = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [finalIntensity, finalSharpness],
            relativeTime: 0.6
        )
        events.append(finalEvent)
        
        try? engine?.play(pattern: CHHapticPattern(events: events, parameters: []))
    }
    
    func playCriticalHit() {
        let impact = UIImpactFeedbackGenerator(style: .heavy)
        impact.prepare()
        impact.impactOccurred(intensity: 1.0)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            impact.impactOccurred(intensity: 1.0)
        }
    }
}
```

---

## Testing Strategy

### Unit Tests

```swift
@Test("AbilityScores calculate correct modifiers")
func testAbilityModifiers() {
    let scores = AbilityScores(
        strength: 16,
        dexterity: 10,
        constitution: 14,
        intelligence: 8,
        wisdom: 12,
        charisma: 18
    )
    
    #expect(scores.modifier(for: .strength) == 3)
    #expect(scores.modifier(for: .dexterity) == 0)
    #expect(scores.modifier(for: .constitution) == 2)
    #expect(scores.modifier(for: .intelligence) == -1)
    #expect(scores.modifier(for: .charisma) == 4)
}

@Test("Dice rolls respect advantage/disadvantage")
func testDiceAdvantage() async {
    let service = DiceService()
    
    // Run many rolls and verify distribution
    var results: [Int] = []
    for _ in 0..<1000 {
        let roll = await service.roll(.d20, advantage: .advantage)
        results.append(roll.result)
    }
    
    let average = Double(results.reduce(0, +)) / Double(results.count)
    #expect(average > 12) // Advantage average should be higher than 10.5
}

@Test("Rules engine correctly applies attack outcomes")
func testAttackRoll() async {
    let engine = RulesEngine()
    let fighter = CharacterTemplate.guardianFighter.createCharacter(name: "Test Fighter")
    let goblin = Enemy.goblin()
    let sword = Weapon.longsword
    
    let outcome = await engine.performAttack(
        attacker: fighter,
        target: goblin,
        weapon: sword
    )
    
    if outcome.hit {
        #expect(outcome.damage > 0)
    }
}
```

### UI Tests

```swift
@MainActor
@Test("Session flow creates and resumes session")
func testSessionFlow() async throws {
    let app = XCUIApplication()
    app.launch()
    
    // Create new session
    app.buttons["New Adventure"].tap()
    app.textFields["Session Title"].tap()
    app.textFields["Session Title"].typeText("Test Quest")
    
    // Select character
    app.buttons["Choose Character"].tap()
    app.buttons["The Guardian"].tap()
    
    // Start session
    app.buttons["Begin Adventure"].tap()
    
    #expect(app.staticTexts["Test Quest"].exists)
}

@MainActor
@Test("Dice roller produces valid results")
func testDiceRoller() async throws {
    let app = XCUIApplication()
    app.launch()
    
    app.tabBars.buttons["Dice"].tap()
    app.buttons["d20"].tap()
    app.buttons["Roll"].tap()
    
    // Wait for result
    let resultLabel = app.staticTexts.matching(identifier: "diceResult").firstMatch
    #expect(resultLabel.waitForExistence(timeout: 2))
    
    let result = Int(resultLabel.label) ?? 0
    #expect(result >= 1 && result <= 20)
}
```

### Integration Tests

```swift
@Test("DM service generates valid responses")
func testDMService() async throws {
    let dmService = AppleIntelligenceDMService()
    let character = CharacterTemplate.guardianFighter.createCharacter(name: "Aldric")
    
    let context = SessionContext(
        sessionID: UUID(),
        recentMessages: [],
        characters: [character],
        worldFlags: [:],
        sceneState: SceneState.initial
    )
    
    let response = try await dmService.generateResponse(
        context: context,
        playerAction: "I look around the room"
    )
    
    #expect(!response.narrative.isEmpty)
    #expect(response.narrative.count < 500) // Concise
}
```

---

## Roadmap

### Phase 1: Solo MVP (Months 1-3)
- ✅ Core data models and persistence (CoreData)
- ✅ Basic SwiftUI interface (session, character sheet, dice)
- ✅ Apple Intelligence integration with fallback to OpenAI
- ✅ Rules engine (checks, attacks, conditions)
- ✅ Character portfolio with 6 templates
- ✅ Session save/resume with export
- ✅ Dice roller with 3D visuals and haptics

### Phase 2: Polish & Extend (Months 4-5)
- ✅ Widgets and Live Activities
- ✅ Siri Shortcuts integration
- ✅ Ambient audio and sound effects
- ✅ Custom character builder
- ✅ Advanced DM features (NPCs, quests, loot tables)
- ✅ iCloud sync for sessions
- ✅ TestFlight beta

### Phase 3: Multiplayer (Months 6-8)
- 🔄 CRDT-based state synchronization
- 🔄 Multipeer Connectivity for local play
- 🔄 SharePlay for remote sessions
- 🔄 Party management and turn order
- 🔄 Voice chat integration
- 🔄 Async/turn-based mode

### Phase 4: Community & Content (Months 9+)
- 🔄 Campaign sharing (export/import)
- 🔄 Custom rule modules
- 🔄 Map/theater-of-mind visual tools
- 🔄 DM assistant tools (encounter builder, loot generator)
- 🔄 Mac Catalyst version
- 🔄 Localization (ES, FR, DE, JP)

---

## Platform Requirements

- **Minimum**: iOS 17.0
- **Recommended**: iOS 18.0+ (for Apple Intelligence)
- **Devices**: iPhone 12+, iPad Pro 2020+, iPad Air 4+
- **Storage**: ~200MB (app + on-device models)
- **Network**: Optional (for OpenAI fallback and multiplayer)

---

## Monetization (Optional)

- **Free Tier**: Single-player with Apple Intelligence, local-only
- **Premium ($4.99/month or $29.99/year)**:
  - OpenAI GPT-4 DM option
  - Multiplayer sessions
  - Cloud save and sync
  - Advanced character customization
  - Custom campaigns and homebrewed content
  - Priority support

---

## Privacy & Security

- **On-device first**: Apple Intelligence keeps all data local
- **Transparent OpenAI usage**: Clearly disclose when using cloud AI
- **No analytics by default**: Opt-in crash reporting only
- **Local storage**: All sessions in device CoreData
- **iCloud end-to-end encrypted**: If user enables sync
- **P2P encryption**: Multipeer Connectivity uses TLS

---

## Legal & Compliance

- **D&D SRD 5.1**: Use only Open Game License content
- **Disclaimer in app**: "Not affiliated with Wizards of the Coast"
- **User-generated content**: Users responsible for homebrew
- **Content rating**: 12+ (fantasy violence, mild themes)
- **COPPA compliance**: No accounts, no data collection from minors

---

## Next Steps

1. Set up Xcode project with Swift 6 and SwiftUI
2. Define CoreData schema with SwiftData models
3. Implement basic session flow (create → play → save)
4. Spike Apple Intelligence integration (CoreML/MLX)
5. Build dice roller with animations and haptics
6. Implement character templates and selection
7. Create DM service with prompt engineering
8. Build rules engine for checks and combat
9. Design SwiftUI views (session, character, dice)
10. Internal testing with TestFlight
11. Prepare App Store submission

---

**End of iOS Concept Document**