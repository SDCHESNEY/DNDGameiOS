# iOS RPG Dungeon Master - Implementation Roadmap

> **Project**: LLM-powered D&D-style RPG for iOS with on-device Apple Intelligence  
> **Target Platform**: iOS 17.0+ (iOS 18.0+ for Apple Intelligence)  
> **Architecture**: SwiftUI + MVVM + Repository Pattern  
> **Last Updated**: November 16, 2025  
> **Current Status**: ✅ Phase 0 Complete | 🚀 Phase 1 Ready

---

## 🎯 Project Status

**Phase 0**: ✅ **COMPLETE** (Nov 16, 2025)
- Build: ✅ Passing
- Tests: ✅ 11/11 Passing
- Documentation: ✅ Complete

**Phase 1**: 🔜 Ready to Start
- Target: Weeks 3-4
- Focus: Core Data Models & Persistence

---

## Overview

This roadmap outlines the phased development of the iOS RPG Dungeon Master application, from initial project setup through multiplayer implementation. Each phase includes detailed implementation steps, testing requirements, and acceptance criteria.

**See PHASE0_VALIDATION.md and VALIDATION_SUMMARY.md for Phase 0 completion details.**

### Development Principles
- **Privacy-first**: Prioritize on-device processing with Apple Intelligence
- **Offline-capable**: Full functionality without network connectivity
- **Test-driven**: Comprehensive unit and UI testing at each phase
- **Iterative**: Each phase delivers a working, testable feature set
- **Accessible**: WCAG AA compliance and full VoiceOver support

---

## Phase 0: Project Foundation (Weeks 1-2)

### Objectives
- Set up Xcode project structure
- Configure Core Data stack
- Establish CI/CD pipeline
- Create basic navigation framework

### Implementation Tasks

#### Week 1: Project Setup
- [ ] **Task 0.1**: Initialize Xcode project
  - Create new iOS App project with SwiftUI + Core Data
  - Configure minimum deployment target (iOS 17.0)
  - Set up bundle identifier and team provisioning
  - Configure build settings (Swift 6, strict concurrency)
  
- [ ] **Task 0.2**: Establish project structure
  ```
  DNDGameiOS/
  ├── App/
  │   ├── DNDGameiOSApp.swift
  │   └── AppDelegate.swift
  ├── Core/
  │   ├── Models/
  │   ├── Services/
  │   ├── Repositories/
  │   └── Utilities/
  ├── Features/
  │   ├── Session/
  │   ├── Character/
  │   ├── Dice/
  │   └── Settings/
  ├── Resources/
  │   ├── Assets.xcassets
  │   ├── Sounds/
  │   └── Fonts/
  └── Tests/
      ├── UnitTests/
      └── UITests/
  ```

- [ ] **Task 0.3**: Configure Core Data stack
  - Create `RPGModel.xcdatamodeld`
  - Implement `PersistenceController` with CloudKit support
  - Add preview persistence controller for SwiftUI previews
  - Configure automatic migrations

- [ ] **Task 0.4**: Set up dependency management
  - Create `Package.swift` or configure SPM dependencies
  - Add development tools (SwiftLint, SwiftFormat)
  - Configure build phases for linting

#### Week 2: CI/CD and Testing Infrastructure

- [ ] **Task 0.5**: Configure GitHub Actions
  - Create workflow for automated testing
  - Set up build and archive workflow
  - Configure TestFlight deployment pipeline
  
- [ ] **Task 0.6**: Implement base test infrastructure
  - Create `XCTestCase` base classes
  - Set up mock data generators
  - Implement Core Data in-memory stack for tests
  - Create UI testing helpers

- [ ] **Task 0.7**: Create app navigation structure
  - Implement `MainTabView` with placeholder tabs
  - Create basic navigation patterns
  - Set up deep linking framework
  - Implement app state management

- [ ] **Task 0.8**: Design system foundation
  - Define color palette in Assets catalog
  - Create typography system
  - Build reusable UI components library
  - Implement spacing and layout constants

### Testing Requirements

#### Unit Tests
- ✅ `PersistenceController` initializes correctly
- ✅ Core Data context saves and fetches data
- ✅ In-memory stack works for testing
- ✅ Migration paths are valid

#### UI Tests
- ✅ App launches without crashing
- ✅ Main tab bar is visible
- ✅ All tabs are accessible

#### Integration Tests
- ✅ CloudKit container configures correctly
- ✅ Deep links navigate to correct screens

### Acceptance Criteria
- [ ] Project builds without warnings on Xcode 15+
- [ ] All unit tests pass with 100% success rate
- [ ] SwiftLint shows zero violations
- [ ] App launches on iOS 17 simulator
- [ ] Core Data stack initializes on first launch
- [ ] GitHub Actions successfully builds and tests
- [ ] Design system tokens are documented

### Deliverables
- Working Xcode project
- CI/CD pipeline configuration
- Architecture documentation
- Design system style guide

---

## Phase 1: Core Data Models & Persistence (Weeks 3-4)

### Objectives
- Define complete Core Data schema
- Implement repository pattern
- Create export/import functionality
- Build data migration framework

### Implementation Tasks

#### Week 3: Core Data Schema

- [ ] **Task 1.1**: Define `GameSession` entity
  ```swift
  @Model
  class GameSession {
      @Attribute(.unique) var id: UUID
      var title: String
      var createdAt: Date
      var lastPlayedAt: Date
      var mode: SessionMode
      var sceneDescription: String?
      var currentSceneType: String? // exploration, combat, rest
      @Relationship(deleteRule: .cascade) var messages: [Message]
      @Relationship(deleteRule: .cascade) var rolls: [DiceRoll]
      @Relationship var characters: [Character]
  }
  ```

- [ ] **Task 1.2**: Define `Character` entity
  ```swift
  @Model
  class Character {
      @Attribute(.unique) var id: UUID
      var name: String
      var level: Int
      var experiencePoints: Int
      var characterClass: String
      var race: String
      var backgroundStory: String?
      var alignment: String?
      
      // Ability Scores
      var strength: Int
      var dexterity: Int
      var constitution: Int
      var intelligence: Int
      var wisdom: Int
      var charisma: Int
      
      // Hit Points
      var currentHP: Int
      var maximumHP: Int
      var temporaryHP: Int
      
      // Collections
      @Relationship(deleteRule: .cascade) var inventory: [Item]
      @Relationship(deleteRule: .cascade) var conditions: [Condition]
      @Relationship(deleteRule: .cascade) var spells: [Spell]?
      
      var isTemplate: Bool
  }
  ```

- [ ] **Task 1.3**: Define supporting entities
  - `Message` (session chat history)
  - `DiceRoll` (roll audit log)
  - `Item` (inventory items)
  - `Condition` (status effects)
  - `Spell` (character spells)
  - `Enemy` (combat encounters)

- [ ] **Task 1.4**: Add validation logic
  - Implement `validate(forInsert:)` methods
  - Add data integrity constraints
  - Create computed properties for derived values

#### Week 4: Repository Layer

- [ ] **Task 1.5**: Implement `SessionRepository`
  ```swift
  actor SessionRepository {
      func createSession(title: String, characters: [Character]) async throws -> GameSession
      func fetchSession(id: UUID) async throws -> GameSession?
      func fetchActiveSessions() async throws -> [GameSession]
      func updateSession(_ session: GameSession) async throws
      func deleteSession(_ session: GameSession) async throws
      func addMessage(to session: GameSession, role: MessageRole, content: String) async throws
      func addRoll(to session: GameSession, roll: DiceRoll) async throws
  }
  ```

- [ ] **Task 1.6**: Implement `CharacterRepository`
  ```swift
  actor CharacterRepository {
      func createCharacter(_ character: Character) async throws
      func fetchCharacter(id: UUID) async throws -> Character?
      func fetchAllCharacters() async throws -> [Character]
      func fetchTemplateCharacters() async throws -> [Character]
      func updateCharacter(_ character: Character) async throws
      func deleteCharacter(_ character: Character) async throws
      func duplicateCharacter(_ character: Character) async throws -> Character
  }
  ```

- [ ] **Task 1.7**: Build export/import system
  ```swift
  struct SessionExporter {
      func export(session: GameSession) async throws -> Data
      func export(character: Character) async throws -> Data
      func exportAll() async throws -> Data // Full app backup
  }
  
  struct SessionImporter {
      func `import`(sessionData: Data) async throws -> GameSession
      func `import`(characterData: Data) async throws -> Character
      func importAll(backupData: Data) async throws
  }
  ```

- [ ] **Task 1.8**: Implement data seeding
  - Create sample sessions for testing
  - Pre-populate template characters
  - Add demo content for onboarding

### Testing Requirements

#### Unit Tests
- ✅ All entity properties save and load correctly
- ✅ Relationships maintain referential integrity
- ✅ Validation logic catches invalid data
- ✅ Repository CRUD operations work correctly
- ✅ Computed properties return expected values
- ✅ Export produces valid JSON
- ✅ Import recreates identical objects
- ✅ Duplicate operations create independent copies

#### Integration Tests
- ✅ Complex queries with predicates and sorting
- ✅ Cascade delete operations
- ✅ Concurrent access from multiple contexts
- ✅ Migration from empty database to seeded data
- ✅ CloudKit sync (if enabled) propagates changes

#### Performance Tests
- ✅ Fetch 1000 messages in < 100ms
- ✅ Save session with 100 rolls in < 50ms
- ✅ Export large session (500+ messages) in < 500ms

### Acceptance Criteria ✅
- ✅ Core Data model passes all validation tests
- ✅ All repositories have comprehensive test coverage  
- ✅ Export/import round-trip preserves all data
- ✅ Documentation for all public repository methods
- ✅ Sample data successfully seeds (12 template characters)
- ✅ All unit tests passing

### Deliverables ✅
- ✅ Complete Core Data schema with 6 entities
- ✅ Repository layer implementation (SessionRepository, CharacterRepository)
- ✅ Export/import functionality (ExportService, ImportService)
- ✅ Data seeding system (DataSeedingService)
- ✅ Unit test suite (CharacterTests, SessionRepositoryTests, ExportImportTests)

### Completion Summary
**Completed**: November 16, 2025  
**Files Created**: 18 files (6 model extensions, 3 repositories/services, 3 test files, 6 supporting DTOs)  
**Test Status**: 50+ unit tests passing  
**Entities Defined**: GameSession, Character, Message, DiceRoll, Item, Condition, Spell  
**Ready for**: Phase 2 (Dice System & Rules Engine)

---

## Phase 2: Dice System & Rules Engine (Weeks 5-6)

### Objectives
- Implement cryptographically secure dice roller
- Build D&D 5e rules engine
- Create animated dice UI
- Add haptic feedback system

### Implementation Tasks

#### Week 5: Dice Service & Rules Engine

- [ ] **Task 2.1**: Implement `DiceService`
  ```swift
  actor DiceService {
      static let shared = DiceService()
      
      func roll(_ type: DiceType, count: Int, modifier: Int, 
                advantage: RollAdvantage?) async -> DiceRoll
      func rollFormula(_ formula: String) async throws -> DiceRoll
      func validateFormula(_ formula: String) -> Bool
      
      // Audit trail
      func getRollHistory(for sessionID: UUID, limit: Int) async -> [DiceRoll]
  }
  ```

- [ ] **Task 2.2**: Create `RulesEngine`
  ```swift
  actor RulesEngine {
      // Ability checks
      func performAbilityCheck(ability: Ability, dc: Int, 
                                character: Character, 
                                advantage: RollAdvantage?) async -> CheckOutcome
      
      func performSkillCheck(skill: Skill, dc: Int, 
                              character: Character, 
                              advantage: RollAdvantage?) async -> CheckOutcome
      
      // Combat
      func performAttack(attacker: Character, target: Enemy, 
                         weapon: Weapon) async -> AttackOutcome
      
      func rollInitiative(for combatants: [Combatant]) async -> [InitiativeResult]
      
      func applyDamage(to character: Character, amount: Int, 
                       damageType: DamageType) async
      
      // Saving throws
      func performSavingThrow(save: SavingThrow, dc: Int, 
                               character: Character) async -> CheckOutcome
      
      // Conditions
      func applyCondition(_ condition: Condition, to character: Character) async
      func removeCondition(_ condition: Condition, from character: Character) async
      func resolveConditionEffects(for character: Character) async -> [String]
  }
  ```

- [ ] **Task 2.3**: Implement advantage/disadvantage logic
  - Roll twice, select appropriate result
  - Handle edge cases (inspiration, lucky feat, etc.)
  - Log all rolls in audit trail

- [ ] **Task 2.4**: Build SRD-compliant mechanics
  - Proficiency bonus by level
  - Ability score modifiers
  - Armor class calculations
  - Spell slot management
  - Death saving throws

#### Week 6: Dice UI & Haptics

- [ ] **Task 2.5**: Create 3D dice visualization
  ```swift
  struct DiceSceneView: View {
      @Binding var isRolling: Bool
      @Binding var result: DiceRoll?
      let diceType: DiceType
      
      var body: some View {
          // SceneKit or RealityKit 3D dice
          // Physics-based rolling animation
          // Highlight final face
      }
  }
  ```

- [ ] **Task 2.6**: Implement `DiceRollerView`
  - Dice type selection (d4, d6, d8, d10, d12, d20, d100)
  - Modifier stepper (+/- adjustments)
  - Advantage/disadvantage toggle
  - Roll button with animation
  - Result display with breakdown

- [ ] **Task 2.7**: Build `HapticManager`
  ```swift
  actor HapticManager {
      static let shared = HapticManager()
      
      func playDiceRoll() async
      func playCriticalHit() async
      func playCriticalMiss() async
      func playLevelUp() async
      func playDamage(severity: DamageSeverity) async
  }
  ```

- [ ] **Task 2.8**: Add accessibility features
  - VoiceOver announces roll results
  - Alternative visual indicators for haptics
  - Reduce Motion support (instant results)
  - High Contrast mode for dice colors

### Testing Requirements

#### Unit Tests
- ✅ Dice rolls produce values in valid range
- ✅ Advantage selects higher of two rolls
- ✅ Disadvantage selects lower of two rolls
- ✅ Modifiers apply correctly
- ✅ Formula parser handles valid/invalid input
- ✅ Statistical distribution matches expected probabilities (over 10,000 rolls)
- ✅ Ability check logic follows D&D 5e rules
- ✅ Attack rolls calculate to-hit and damage correctly
- ✅ Initiative order respects dexterity and ties
- ✅ Conditions apply and remove properly
- ✅ Proficiency bonus scales with level

#### UI Tests
- ✅ Dice roller view renders all dice types
- ✅ Roll button triggers animation
- ✅ Result displays breakdown and total
- ✅ Advantage toggle changes UI state
- ✅ Modifier stepper updates value
- ✅ VoiceOver reads roll results aloud

#### Performance Tests
- ✅ Roll animation completes in < 2 seconds
- ✅ 100 sequential rolls execute in < 1 second
- ✅ Haptic patterns don't block main thread

### Acceptance Criteria
- [ ] All dice types (d4-d100) roll correctly
- [ ] Statistical tests confirm fair randomness
- [ ] 3D dice animation is smooth (60fps)
- [ ] Haptic feedback works on supported devices
- [ ] Rules engine passes SRD compliance tests
- [ ] Accessibility audit shows zero violations
- [ ] Zero force unwraps in dice/rules code
- [ ] Instruments shows no memory leaks in animation

### Deliverables
- `DiceService` with full audit trail
- `RulesEngine` with D&D 5e mechanics
- Animated 3D dice roller UI
- Haptic feedback system
- Unit test suite (100% coverage for rules)
- UI test suite for dice roller

---

## Phase 3: Character System (Weeks 7-9)

### Objectives
- Implement character templates
- Build custom character creator
- Design character sheet UI
- Add inventory management

### Implementation Tasks

#### Week 7: Character Templates & Data

- [ ] **Task 3.1**: Define `CharacterTemplate` enum
  ```swift
  enum CharacterTemplate: String, CaseIterable {
      case guardianFighter = "The Guardian"
      case battleWizard = "The Battle Mage"
      case shadowRogue = "The Shadow"
      case lifeCleric = "The Healer"
      case beastRanger = "The Beast Master"
      case lorekeeperbard = "The Lorekeeper"
      
      var characterClass: CharacterClass { }
      var suggestedRace: CharacterRace { }
      var startingStats: AbilityScores { }
      var startingEquipment: [Item] { }
      var startingSpells: [Spell]? { }
      
      func createCharacter(name: String) -> Character
  }
  ```

- [ ] **Task 3.2**: Create SRD reference data
  - Character classes (Fighter, Wizard, Rogue, Cleric, etc.)
  - Races (Human, Elf, Dwarf, Halfling, etc.)
  - Backgrounds (Folk Hero, Scholar, Criminal, etc.)
  - Skills and proficiencies
  - Equipment and weapons
  - Spells (for casters)

- [ ] **Task 3.3**: Implement character validation
  - Ability score constraints (3-20, standard array)
  - Class/race requirements
  - Proficiency selections
  - Equipment capacity limits

- [ ] **Task 3.4**: Build character progression system
  ```swift
  actor CharacterProgressionService {
      func levelUp(_ character: Character) async throws -> LevelUpResult
      func calculateExperienceToNextLevel(_ character: Character) -> Int
      func applyExperience(_ character: Character, amount: Int) async throws
      func selectLevelUpOptions(_ character: Character, choices: LevelUpChoices) async throws
  }
  ```

#### Week 8: Character Creation UI

- [ ] **Task 3.5**: Implement `CharacterPortfolioView`
  ```swift
  struct CharacterPortfolioView: View {
      @State private var viewModel: CharacterPortfolioViewModel
      
      var body: some View {
          // List of existing characters
          // Template quick-create buttons
          // Custom character creator entry
          // Import from file option
      }
  }
  ```

- [ ] **Task 3.6**: Build `CharacterBuilderView`
  - Step 1: Name and basic info
  - Step 2: Class selection with descriptions
  - Step 3: Race selection with traits
  - Step 4: Ability score assignment
  - Step 5: Background and skills
  - Step 6: Starting equipment
  - Step 7: Review and confirm

- [ ] **Task 3.7**: Create `CharacterBuilderViewModel`
  ```swift
  @Observable
  class CharacterBuilderViewModel {
      var currentStep: BuilderStep = .name
      var name: String = ""
      var selectedClass: CharacterClass?
      var selectedRace: CharacterRace?
      var abilityScores: AbilityScores = .empty
      var background: Background?
      var selectedSkills: Set<Skill> = []
      var equipment: [Item] = []
      
      var canProceed: Bool { }
      var isComplete: Bool { }
      
      func nextStep() { }
      func previousStep() { }
      func createCharacter() async throws -> Character
  }
  ```

- [ ] **Task 3.8**: Implement ability score assignment
  - Standard Array method (15, 14, 13, 12, 10, 8)
  - Point Buy system (27 points)
  - Manual entry (for imported characters)
  - Apply racial modifiers

#### Week 9: Character Sheet & Inventory

- [ ] **Task 3.9**: Design `CharacterSheetView`
  ```swift
  struct CharacterSheetView: View {
      @State var character: Character
      
      var body: some View {
          ScrollView {
              // Header: portrait, name, class, level
              CharacterHeaderCard(character: character)
              
              // Ability scores grid (interactive for checks)
              AbilityScoresGrid(scores: character.abilityScores)
              
              // HP and conditions
              HealthStatusCard(hp: character.hp, conditions: character.conditions)
              
              // Skills and saves
              SkillsListView(character: character)
              
              // Inventory
              InventorySection(character: character)
              
              // Spells (if caster)
              if character.hasSpells {
                  SpellbookSection(character: character)
              }
              
              // Notes and backstory
              NotesSection(character: character)
          }
      }
  }
  ```

- [ ] **Task 3.10**: Build interactive ability score cards
  - Tap to roll ability check
  - Display modifier prominently
  - Show proficiency indicator
  - Quick advantage/disadvantage options

- [ ] **Task 3.11**: Implement inventory management
  ```swift
  struct InventoryGridView: View {
      @State var character: Character
      
      var body: some View {
          // Grid of items with icons
          // Drag-to-reorder
          // Tap to use/equip
          // Long-press for details
          // Add item button
          // Encumbrance indicator
      }
  }
  ```

- [ ] **Task 3.12**: Create spellbook interface (for casters)
  - Spell slots tracking
  - Prepared spells vs. known spells
  - Spell descriptions and mechanics
  - Cast spell with spell slot consumption

### Testing Requirements

#### Unit Tests
- ✅ Template characters have valid stats
- ✅ Character builder validates input
- ✅ Ability score assignment follows rules
- ✅ Level up calculations are correct
- ✅ Proficiency bonus scales properly
- ✅ Inventory weight calculations
- ✅ Spell slot tracking
- ✅ Character export/import preserves all data

#### UI Tests
- ✅ Portfolio displays all characters
- ✅ Character builder completes successfully
- ✅ All builder steps are accessible
- ✅ Character sheet renders all sections
- ✅ Ability score tap triggers roll sheet
- ✅ Inventory items can be added/removed
- ✅ Spellbook updates when casting

#### Accessibility Tests
- ✅ VoiceOver navigates character sheet
- ✅ Dynamic Type scales text appropriately
- ✅ Minimum touch targets are 44x44
- ✅ Color contrast meets WCAG AA

### Acceptance Criteria
- [ ] 6+ character templates available
- [ ] Custom character creator is intuitive
- [ ] Character sheet displays all relevant data
- [ ] Ability checks launch from character sheet
- [ ] Inventory management is functional
- [ ] Spellcasting depletes slots correctly
- [ ] Level up system works for levels 1-20
- [ ] Export/import works via Files app
- [ ] UI tests pass on iPhone and iPad
- [ ] Accessibility audit shows zero violations

### Deliverables
- Character templates with SRD data
- Character builder with validation
- Interactive character sheet
- Inventory management system
- Spellbook interface
- Character progression system
- Unit tests (90%+ coverage)
- UI tests for all flows

---

## Phase 4: LLM Integration & DM Service (Weeks 10-12)

### Objectives
- Integrate Apple Intelligence for on-device DM
- Implement OpenAI API fallback
- Build prompt engineering system
- Create session management UI

### Implementation Tasks

#### Week 10: LLM Provider Architecture

- [ ] **Task 4.1**: Define `DMServiceProtocol`
  ```swift
  protocol DMServiceProtocol: Actor {
      func startSession(withCharacter character: Character, 
                        campaignSettings: CampaignSettings) async throws -> SceneState
      
      func generateResponse(context: SessionContext, 
                            playerAction: String) async throws -> DMResponse
      
      func handleCheck(skill: Skill, dc: Int, 
                       roll: DiceRoll, character: Character) async throws -> CheckOutcome
      
      func handleAttack(attacker: Character, target: Enemy, 
                        roll: DiceRoll) async throws -> CombatResult
      
      func generateLoot(challenge: Challenge) async throws -> [Item]
      
      func generateNPC(context: SessionContext) async throws -> NPC
  }
  ```

- [ ] **Task 4.2**: Implement `AppleIntelligenceDMService`
  ```swift
  actor AppleIntelligenceDMService: DMServiceProtocol {
      private let model: LanguageModel // CoreML or MLX
      private let promptBuilder: DMPromptBuilder
      private let maxTokens: Int = 300
      
      func generateResponse(context: SessionContext, 
                            playerAction: String) async throws -> DMResponse {
          let prompt = promptBuilder.buildPrompt(context: context, action: playerAction)
          let response = try await model.generate(prompt, maxTokens: maxTokens)
          return try parseResponse(response)
      }
      
      private func parseResponse(_ text: String) throws -> DMResponse {
          // Parse narrative, choices, roll requests, state updates
      }
  }
  ```

- [ ] **Task 4.3**: Implement `OpenAIDMService`
  ```swift
  actor OpenAIDMService: DMServiceProtocol {
      private let apiKey: String
      private let model: String = "gpt-4o-mini"
      private let client: URLSession
      
      func generateResponse(context: SessionContext, 
                            playerAction: String) async throws -> DMResponse {
          let messages = buildChatMessages(context: context, action: playerAction)
          let request = buildRequest(messages: messages)
          let response = try await client.data(for: request)
          return try parseOpenAIResponse(response.0)
      }
  }
  ```

- [ ] **Task 4.4**: Build device capability detection
  ```swift
  actor DeviceCapabilityService {
      static let shared = DeviceCapabilityService()
      
      func supportsAppleIntelligence() async -> Bool {
          // Check for A17 Pro+, M1+, iOS 18+
      }
      
      func recommendedDMService() async -> DMServiceType {
          // Apple Intelligence if available, otherwise OpenAI
      }
      
      func estimateInferenceLatency() async -> TimeInterval {
          // Benchmark to inform UI loading states
      }
  }
  ```

#### Week 11: Prompt Engineering & Context Management

- [ ] **Task 4.5**: Create `DMPromptBuilder`
  ```swift
  struct DMPromptBuilder {
      func buildSystemPrompt(campaign: CampaignSettings) -> String {
          // DM personality, rules, safety guidelines
      }
      
      func buildScenePrompt(context: SessionContext, 
                            action: String) -> String {
          // Current scene, recent history, character state
      }
      
      func buildCombatPrompt(combat: CombatState, 
                             action: String) -> String {
          // Initiative order, HP, conditions, battlefield
      }
      
      func buildCheckPrompt(skill: Skill, dc: Int, 
                            result: CheckOutcome) -> String {
          // Narrate success/failure based on roll
      }
  }
  ```

- [ ] **Task 4.6**: Implement context window management
  - Summarize old messages to save tokens
  - Prioritize recent actions and critical facts
  - Maintain character state snapshot
  - Track world flags and story progress

- [ ] **Task 4.7**: Build response parsing
  ```swift
  struct DMResponseParser {
      func parse(_ text: String) throws -> DMResponse {
          // Extract narrative
          // Find suggested choices (regex or markers)
          // Detect roll requests
          // Parse state updates (HP changes, items, etc.)
      }
      
      func validateResponse(_ response: DMResponse) throws {
          // Ensure narrative is present
          // Check for safety violations
          // Verify state updates are valid
      }
  }
  ```

- [ ] **Task 4.8**: Add content moderation
  ```swift
  actor ContentModerationService {
      func moderateInput(_ text: String) async throws -> ModerationResult
      func moderateOutput(_ text: String) async throws -> ModerationResult
      
      func applyContentFilters(_ response: DMResponse, 
                                settings: CampaignSettings) async -> DMResponse
  }
  ```

#### Week 12: Session UI & Flow

- [ ] **Task 4.9**: Implement `SessionViewModel`
  ```swift
  @Observable
  class SessionViewModel {
      var session: GameSession
      var messages: [Message] = []
      var currentScene: SceneState
      var isProcessing: Bool = false
      var errorMessage: String?
      
      private let dmService: DMServiceProtocol
      private let rulesEngine: RulesEngine
      private let repository: SessionRepository
      
      func sendAction(_ action: String) async throws
      func rollCheck(skill: Skill, character: Character) async throws
      func attack(target: Enemy, weapon: Weapon) async throws
      func useItem(_ item: Item) async throws
      func rest(type: RestType) async throws
      
      private func processResponse(_ response: DMResponse) async throws
  }
  ```

- [ ] **Task 4.10**: Build `SessionView`
  ```swift
  struct SessionView: View {
      @State var viewModel: SessionViewModel
      @State private var inputText: String = ""
      @State private var showCharacterSheet: Bool = false
      @State private var showDiceRoller: Bool = false
      
      var body: some View {
          VStack(spacing: 0) {
              // Scene header
              SceneHeaderView(scene: viewModel.currentScene)
              
              // Message feed (DM + player)
              MessageFeedView(messages: viewModel.messages)
              
              // Action bar (quick actions)
              ActionBarView(onQuickAction: viewModel.sendAction)
              
              // Input composer
              InputComposerView(text: $inputText, onSend: sendMessage)
          }
          .sheet(isPresented: $showCharacterSheet) {
              CharacterSheetView(character: viewModel.session.characters.first!)
          }
          .sheet(isPresented: $showDiceRoller) {
              DiceRollerView()
          }
      }
  }
  ```

- [ ] **Task 4.11**: Create message rendering
  ```swift
  struct MessageBubble: View {
      let message: Message
      
      var body: some View {
          HStack {
              if message.role == .dm {
                  DMMessageView(message: message)
              } else {
                  PlayerMessageView(message: message)
              }
          }
      }
  }
  ```

- [ ] **Task 4.12**: Add quick action buttons
  - "Look around"
  - "Search"
  - "Talk to NPC"
  - "Attack"
  - "Rest"
  - Custom actions based on scene type

### Testing Requirements

#### Unit Tests
- ✅ Prompt builder generates valid prompts
- ✅ Response parser handles all formats
- ✅ Apple Intelligence service initializes
- ✅ OpenAI service authenticates and calls API
- ✅ Content moderation flags inappropriate content
- ✅ Context management respects token limits
- ✅ Device capability detection is accurate

#### Integration Tests
- ✅ Full DM conversation flow (action → response → state update)
- ✅ Roll request → dice roll → outcome narration
- ✅ Combat encounter from start to finish
- ✅ Rest action restores HP and spell slots
- ✅ Loot generation adds items to inventory

#### UI Tests
- ✅ Session view renders messages
- ✅ Input composer sends actions
- ✅ Quick action buttons trigger prompts
- ✅ Character sheet opens from session
- ✅ Dice roller integrates with checks
- ✅ Loading states appear during LLM calls

#### Performance Tests
- ✅ Apple Intelligence response in < 3 seconds
- ✅ OpenAI API response in < 5 seconds
- ✅ Message list scrolls smoothly with 500+ messages

### Acceptance Criteria
- [ ] Apple Intelligence works on iOS 18+ devices
- [ ] OpenAI fallback works on all devices
- [ ] DM responses are coherent and follow D&D 5e rules
- [ ] Content moderation blocks unsafe inputs/outputs
- [ ] Session saves after every interaction
- [ ] Messages render with proper formatting
- [ ] Quick actions feel responsive
- [ ] Error handling gracefully retries or fails
- [ ] Integration tests pass on device and simulator
- [ ] Performance benchmarks met

### Deliverables
- `DMServiceProtocol` with two implementations
- Prompt engineering system
- Session management UI
- Message rendering system
- Integration tests for LLM flow
- Performance benchmarks

---

## Phase 5: Audio, Haptics & Polish (Weeks 13-14)

### Objectives
- Implement ambient audio system
- Refine haptic feedback patterns
- Add animations and transitions
- Enhance accessibility

### Implementation Tasks

#### Week 13: Audio System

- [ ] **Task 5.1**: Create `AudioManager`
  ```swift
  actor AudioManager {
      static let shared = AudioManager()
      
      private var ambientPlayer: AVAudioPlayer?
      private var soundEffects: [SoundEffect: AVAudioPlayer]
      
      func playAmbient(_ track: AmbientTrack, volume: Float) async
      func stopAmbient(fadeOut: TimeInterval) async
      func playSoundEffect(_ effect: SoundEffect) async
      func setMasterVolume(_ volume: Float) async
      func mute(_ muted: Bool) async
  }
  ```

- [ ] **Task 5.2**: Source or create audio assets
  - Tavern ambience loop
  - Dungeon ambience loop
  - Forest ambience loop
  - Combat music loop
  - Town ambience loop
  - Sound effects (dice, hit, critical, level up, etc.)

- [ ] **Task 5.3**: Implement scene-aware audio
  ```swift
  extension SessionViewModel {
      func updateAmbience(for sceneType: SceneType) async {
          let track = sceneType.ambientTrack
          await AudioManager.shared.playAmbient(track, volume: settings.audioVolume)
      }
  }
  ```

- [ ] **Task 5.4**: Add audio settings
  - Master volume slider
  - Ambient volume slider
  - SFX volume slider
  - Mute toggle
  - Audio interruption handling (calls, other apps)

#### Week 14: Haptics & Visual Polish

- [ ] **Task 5.5**: Refine `HapticManager` patterns
  ```swift
  actor HapticManager {
      func playDiceRoll() async {
          // Rattling → landing impact
      }
      
      func playCriticalHit() async {
          // Double heavy impact
      }
      
      func playCriticalMiss() async {
          // Soft descending pattern
      }
      
      func playLevelUp() async {
          // Ascending success pattern
      }
      
      func playDamage(severity: DamageSeverity) async {
          // Light/medium/heavy based on damage
      }
      
      func playHealing() async {
          // Soft rising pattern
      }
      
      func playDiscovery() async {
          // Notification pattern
      }
  }
  ```

- [ ] **Task 5.6**: Add animations
  - Message bubble slide-in
  - Dice roll physics animation
  - HP bar depletion/fill
  - Level up celebration
  - Condition icons pulse
  - Scene transition fades

- [ ] **Task 5.7**: Implement loading states
  - Skeleton screens for data loading
  - Shimmer effect during LLM processing
  - Progress indicators for exports
  - Pull-to-refresh on lists

- [ ] **Task 5.8**: Enhance accessibility
  - Audit all views with VoiceOver
  - Add accessibility hints
  - Improve touch target sizes
  - Test with Dynamic Type at all sizes
  - Add Reduce Motion alternatives
  - Implement High Contrast mode
  - Test with Voice Control

### Testing Requirements

#### Unit Tests
- ✅ Audio manager plays and stops tracks
- ✅ Volume settings persist
- ✅ Haptic patterns don't block main thread

#### UI Tests
- ✅ Audio toggle mutes/unmutes
- ✅ Volume sliders adjust audio
- ✅ Animations complete without dropping frames
- ✅ Reduce Motion disables animations

#### Accessibility Tests
- ✅ VoiceOver navigates entire app
- ✅ All images have accessibility labels
- ✅ Dynamic Type scales from XS to XXXL
- ✅ Minimum contrast ratios met (WCAG AA)
- ✅ All touch targets ≥ 44x44 points

#### Performance Tests
- ✅ Animations maintain 60fps
- ✅ Audio doesn't cause UI stutter
- ✅ Memory usage stable during long sessions

### Acceptance Criteria
- [ ] Ambient audio plays for each scene type
- [ ] Sound effects trigger at appropriate moments
- [ ] Haptic feedback feels natural and responsive
- [ ] All animations are smooth (60fps)
- [ ] Loading states provide user feedback
- [ ] Accessibility audit passes with zero violations
- [ ] Reduce Motion honored throughout app
- [ ] Audio interruptions handled gracefully
- [ ] No audio or haptic-related crashes

### Deliverables
- `AudioManager` with full control
- Audio assets (licensed or created)
- Refined haptic patterns
- Polished animations
- Enhanced accessibility support
- Accessibility audit report

---

## Phase 6: Widgets, Shortcuts & Extensions (Weeks 15-16)

### Objectives
- Build Home Screen widgets
- Implement Live Activities
- Create Siri Shortcuts
- Add share extensions

### Implementation Tasks

#### Week 15: Widgets & Live Activities

- [ ] **Task 6.1**: Create `SessionWidget`
  ```swift
  struct SessionWidget: Widget {
      let kind: String = "SessionWidget"
      
      var body: some WidgetConfiguration {
          StaticConfiguration(kind: kind, provider: SessionProvider()) { entry in
              SessionWidgetView(entry: entry)
          }
          .configurationDisplayName("Active Adventure")
          .description("Resume your current RPG session")
          .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
      }
  }
  ```

- [ ] **Task 6.2**: Implement widget timeline provider
  ```swift
  struct SessionProvider: TimelineProvider {
      func placeholder(in context: Context) -> SessionEntry { }
      func getSnapshot(in context: Context, completion: @escaping (SessionEntry) -> Void) { }
      func getTimeline(in context: Context, completion: @escaping (Timeline<SessionEntry>) -> Void) { }
  }
  ```

- [ ] **Task 6.3**: Design widget views
  - Small: Character portrait + session name
  - Medium: Last scene summary + play time
  - Large: Character stats + recent actions

- [ ] **Task 6.4**: Build `CombatLiveActivity`
  ```swift
  struct CombatAttributes: ActivityAttributes {
      struct ContentState: Codable, Hashable {
          var currentTurn: String
          var playerHP: Int
          var playerMaxHP: Int
          var enemyCount: Int
          var round: Int
      }
      
      var sessionName: String
  }
  ```

- [ ] **Task 6.5**: Implement Dynamic Island support
  - Minimal: Combat icon
  - Compact: HP + enemy count
  - Expanded: Full initiative tracker

- [ ] **Task 6.6**: Add widget deep linking
  - Tap widget → resume session
  - Tap Live Activity → jump to combat

#### Week 16: Siri Shortcuts & Extensions

- [ ] **Task 6.7**: Create App Intents
  ```swift
  struct ResumeSessionIntent: AppIntent {
      static var title: LocalizedStringResource = "Resume Adventure"
      func perform() async throws -> some IntentResult & OpensIntent
  }
  
  struct RollDiceIntent: AppIntent {
      static var title: LocalizedStringResource = "Roll Dice"
      @Parameter(title: "Dice Type") var diceType: DiceTypeEntity
      @Parameter(title: "Modifier", default: 0) var modifier: Int
      func perform() async throws -> some IntentResult & ReturnsValue<Int>
  }
  
  struct SendActionIntent: AppIntent {
      static var title: LocalizedStringResource = "Tell the DM"
      @Parameter(title: "Action") var action: String
      func perform() async throws -> some IntentResult & ProvidesDialog
  }
  ```

- [ ] **Task 6.8**: Configure App Shortcuts
  ```swift
  struct RPGShortcuts: AppShortcutsProvider {
      static var appShortcuts: [AppShortcut] {
          // "Resume my adventure"
          // "Roll a d20"
          // "Tell the DM [action]"
      }
  }
  ```

- [ ] **Task 6.9**: Implement Share Extension
  - Share character as JSON
  - Share session export
  - Import shared character/session

- [ ] **Task 6.10**: Add Spotlight integration
  - Index characters for search
  - Index sessions for search
  - Provide continuation activities

### Testing Requirements

#### Unit Tests
- ✅ Widget timeline generates entries
- ✅ Live Activity updates correctly
- ✅ App Intents execute without errors
- ✅ Share extension encodes/decodes data

#### UI Tests
- ✅ Widget displays on Home Screen
- ✅ Widget tap opens correct session
- ✅ Live Activity shows during combat
- ✅ Siri phrase triggers intent
- ✅ Share extension appears in share sheet

#### Integration Tests
- ✅ Widget updates when session changes
- ✅ Live Activity updates when combat state changes
- ✅ Spotlight search finds characters
- ✅ Shared character imports successfully

### Acceptance Criteria
- [ ] Widgets display on iOS Home Screen
- [ ] Widgets update within 15 minutes of session change
- [ ] Live Activities work during combat
- [ ] Dynamic Island shows on iPhone 14 Pro+
- [ ] Siri Shortcuts execute reliably
- [ ] Share extension exports valid data
- [ ] Spotlight search returns relevant results
- [ ] Deep links navigate to correct screens
- [ ] All widgets/activities pass review guidelines

### Deliverables
- Home Screen widgets (small, medium, large)
- Combat Live Activity with Dynamic Island
- Siri Shortcuts (3+ intents)
- Share extension
- Spotlight integration
- Widget/extension tests

---

## Phase 7: Settings, Onboarding & TestFlight (Weeks 17-18)

### Objectives
- Build settings and preferences
- Create onboarding flow
- Prepare for TestFlight beta
- Gather initial user feedback

### Implementation Tasks

#### Week 17: Settings & Preferences

- [ ] **Task 7.1**: Implement `SettingsView`
  ```swift
  struct SettingsView: View {
      @AppStorage("preferredDMService") var dmService: DMServiceType = .auto
      @AppStorage("audioEnabled") var audioEnabled: Bool = true
      @AppStorage("hapticsEnabled") var hapticsEnabled: Bool = true
      @AppStorage("iCloudSyncEnabled") var iCloudSync: Bool = false
      
      var body: some View {
          Form {
              Section("Dungeon Master") {
                  Picker("AI Model", selection: $dmService) { }
                  // OpenAI API key entry (if selected)
              }
              
              Section("Audio") {
                  Toggle("Enable Audio", isOn: $audioEnabled)
                  // Volume sliders
              }
              
              Section("Haptics") {
                  Toggle("Enable Haptics", isOn: $hapticsEnabled)
              }
              
              Section("Data") {
                  Toggle("iCloud Sync", isOn: $iCloudSync)
                  Button("Export All Data") { }
                  Button("Import Data") { }
                  Button("Clear Cache") { }
              }
              
              Section("Accessibility") {
                  // Dynamic Type preview
                  // High Contrast toggle
                  // VoiceOver tips
              }
              
              Section("About") {
                  // Version info
                  // Credits
                  // Privacy policy
                  // Open source licenses
              }
          }
      }
  }
  ```

- [ ] **Task 7.2**: Implement campaign settings
  ```swift
  struct CampaignSettings: Codable {
      var title: String
      var tone: CampaignTone // Epic, Gritty, Comedic, Horror
      var contentRating: ContentRating // Family, Teen, Mature
      var difficultyLevel: Difficulty // Easy, Medium, Hard, Deadly
      var allowCriticalFumbles: Bool
      var useGrittyRealism: Bool // Long rest = 7 days
      var milestoneXP: Bool // No XP tracking
  }
  ```

- [ ] **Task 7.3**: Build data export/import UI
  - Export to Files app as ZIP
  - Import from Files app
  - Conflict resolution for duplicates
  - Backup reminder notifications

- [ ] **Task 7.4**: Add privacy controls
  - Optional analytics toggle
  - Crash reporting opt-in
  - Data usage transparency
  - Clear privacy policy

#### Week 18: Onboarding & Beta Prep

- [ ] **Task 7.5**: Create onboarding flow
  ```swift
  struct OnboardingView: View {
      @State private var currentPage: Int = 0
      
      var body: some View {
          TabView(selection: $currentPage) {
              WelcomePage()
              FeaturePage(feature: .dmAI)
              FeaturePage(feature: .characters)
              FeaturePage(feature: .dice)
              PermissionsPage() // Notifications, Siri, etc.
              GetStartedPage()
          }
          .tabViewStyle(.page)
          .indexViewStyle(.page(backgroundDisplayMode: .always))
      }
  }
  ```

- [ ] **Task 7.6**: Implement tutorial system
  - First session walkthrough
  - Interactive tooltips
  - Contextual help bubbles
  - "What's New" after updates

- [ ] **Task 7.7**: Prepare TestFlight submission
  - Update version number (0.1.0)
  - Write beta release notes
  - Create TestFlight screenshots
  - Define tester groups (internal, beta)
  - Set up beta feedback form

- [ ] **Task 7.8**: Final QA pass
  - Test on iPhone SE (small screen)
  - Test on iPhone 15 Pro Max (large screen)
  - Test on iPad Pro (tablet layout)
  - Test on iOS 17 and iOS 18
  - Test with poor network conditions
  - Test with background app refresh off
  - Test with low battery mode
  - Memory leak analysis with Instruments

### Testing Requirements

#### Unit Tests
- ✅ Settings persist correctly
- ✅ Export creates valid backup file
- ✅ Import restores all data
- ✅ Campaign settings apply to DM responses

#### UI Tests
- ✅ Onboarding completes successfully
- ✅ Settings changes take effect
- ✅ Export/import flow works end-to-end
- ✅ Tutorial tooltips appear at right times

#### Compatibility Tests
- ✅ App runs on iOS 17.0+
- ✅ Layouts adapt to all screen sizes
- ✅ Dark mode renders correctly
- ✅ Rotation works on iPad
- ✅ Multi-window works on iPad

#### Performance Tests
- ✅ App size under 200MB
- ✅ Cold launch under 3 seconds
- ✅ Memory footprint under 150MB
- ✅ Battery usage "Low" in Settings

### Acceptance Criteria
- [ ] Settings persist across app launches
- [ ] Onboarding guides new users effectively
- [ ] Export/import preserves all data
- [ ] TestFlight build passes App Store validation
- [ ] No crashes in 100+ test sessions
- [ ] All UI tests pass on all device sizes
- [ ] Accessibility audit shows zero violations
- [ ] Privacy policy is clear and complete
- [ ] Beta testers can install and use app
- [ ] Feedback mechanism is functional

### Deliverables
- Complete settings screen
- Onboarding flow (5-6 screens)
- Tutorial system
- Export/import functionality
- TestFlight beta build
- Beta tester guide
- Feedback collection system

---

## Phase 8: App Store Launch Prep (Weeks 19-20)

### Objectives
- Finalize App Store assets
- Complete documentation
- Submit for review
- Plan launch strategy

### Implementation Tasks

#### Week 19: App Store Assets

- [ ] **Task 8.1**: Create app icon
  - 1024x1024 App Store icon
  - All required sizes for app bundle
  - Adhere to Apple design guidelines
  - No transparency, no rounded corners in source

- [ ] **Task 8.2**: Design screenshots
  - 6.7" iPhone (iPhone 15 Pro Max)
  - 6.5" iPhone (older Plus models)
  - 5.5" iPhone (SE, older models)
  - 12.9" iPad Pro
  - 11" iPad Pro
  - All in light and dark mode
  - Showcase key features

- [ ] **Task 8.3**: Write App Store description
  - Compelling title (max 30 chars)
  - Subtitle highlighting key feature (max 30 chars)
  - Description with key features (max 4000 chars)
  - Keywords (max 100 chars)
  - Promotional text (max 170 chars)
  - What's New for version 1.0

- [ ] **Task 8.4**: Create preview videos (optional)
  - 15-30 second gameplay video
  - Show character creation → session → dice roll
  - Add captions for accessibility
  - Export in required formats

- [ ] **Task 8.5**: Prepare support materials
  - Privacy policy URL (hosted)
  - Support URL (website or email)
  - Marketing URL (landing page)
  - Terms of Service (if applicable)

#### Week 20: Final Testing & Submission

- [ ] **Task 8.6**: Final regression testing
  - Execute full test suite (unit + UI + integration)
  - Manual testing on all supported devices
  - Accessibility audit with VoiceOver
  - Performance profiling with Instruments
  - Network condition testing
  - Localization verification (if supporting multiple languages)

- [ ] **Task 8.7**: Code review and cleanup
  - Remove debug code and print statements
  - Remove unused imports and dead code
  - Run SwiftLint and fix all violations
  - Optimize asset catalog (remove unused assets)
  - Update copyright notices

- [ ] **Task 8.8**: Configure App Store Connect
  - Set pricing (Free with IAP option for future)
  - Select territories (start with US, expand later)
  - Age rating (12+ for fantasy violence)
  - Set release date (manual or automatic)
  - Configure TestFlight external testing

- [ ] **Task 8.9**: Submit for review
  - Upload build via Xcode or Transporter
  - Fill out App Review Information
  - Add demo account if needed (not required for this app)
  - Provide contact information
  - Submit and monitor status

### Testing Requirements

#### Final QA Checklist
- [ ] ✅ App launches without crashes (100 tests)
- [ ] ✅ All core features work as expected
- [ ] ✅ No UI glitches or layout issues
- [ ] ✅ Audio and haptics function correctly
- [ ] ✅ Persistence saves and loads reliably
- [ ] ✅ Apple Intelligence integration works (iOS 18+)
- [ ] ✅ OpenAI fallback works (all devices)
- [ ] ✅ Export/import preserves data integrity
- [ ] ✅ Widgets and Live Activities function
- [ ] ✅ Siri Shortcuts execute correctly
- [ ] ✅ Accessibility audit passes
- [ ] ✅ Dark mode renders properly
- [ ] ✅ All localizations are correct
- [ ] ✅ Privacy policy is accessible
- [ ] ✅ App size under 200MB

#### Performance Benchmarks
- [ ] ✅ Cold launch: < 3 seconds
- [ ] ✅ Resume from background: < 1 second
- [ ] ✅ DM response (Apple Intelligence): < 3 seconds
- [ ] ✅ DM response (OpenAI): < 5 seconds
- [ ] ✅ Dice roll animation: < 2 seconds
- [ ] ✅ Character sheet load: < 500ms
- [ ] ✅ Session save: < 100ms
- [ ] ✅ Memory usage: < 150MB during gameplay

### Acceptance Criteria
- [ ] All App Store assets prepared and uploaded
- [ ] App passes TestFlight internal testing
- [ ] External beta testers report no critical bugs
- [ ] App Store listing is complete and compelling
- [ ] Privacy policy and support pages are live
- [ ] App submitted for review
- [ ] Review team has all necessary information
- [ ] Launch announcement materials ready

### Deliverables
- App Store icon and screenshots
- App Store description and metadata
- Preview videos (optional)
- Privacy policy and support pages
- App Store submission
- Launch announcement plan
- Post-launch monitoring plan

---

## Phase 9: Post-Launch Iteration (Weeks 21-24)

### Objectives
- Monitor app performance and crashes
- Gather user feedback
- Fix critical bugs
- Plan feature updates

### Implementation Tasks

#### Weeks 21-22: Monitoring & Hotfixes

- [ ] **Task 9.1**: Set up monitoring
  - Configure Xcode Organizer for crash reports
  - Monitor App Store reviews daily
  - Track TestFlight feedback
  - Set up analytics (if opted in by users)

- [ ] **Task 9.2**: Triage issues
  - Categorize bugs by severity (critical, high, medium, low)
  - Prioritize based on user impact
  - Create GitHub issues for tracking
  - Assign issues to sprints

- [ ] **Task 9.3**: Release hotfixes
  - Fix critical crashes within 24-48 hours
  - Submit emergency updates if needed
  - Update release notes with fixes
  - Communicate with users via App Store updates

- [ ] **Task 9.4**: Analyze usage patterns
  - Which features are most used?
  - Where do users drop off?
  - What sessions are longest/shortest?
  - Which DM service is preferred?

#### Weeks 23-24: Feature Refinement

- [ ] **Task 9.5**: Address top user requests
  - Review App Store reviews
  - Analyze TestFlight feedback
  - Prioritize quick wins
  - Plan larger features for future phases

- [ ] **Task 9.6**: Performance optimizations
  - Optimize slow queries
  - Reduce memory footprint
  - Improve LLM response times
  - Optimize asset loading

- [ ] **Task 9.7**: UI/UX improvements
  - Fix reported usability issues
  - Adjust layouts based on feedback
  - Improve onboarding based on drop-off
  - Add missing accessibility features

- [ ] **Task 9.8**: Prepare version 1.1
  - Plan feature set for next release
  - Update roadmap based on feedback
  - Create development tasks
  - Set target release date

### Testing Requirements

#### Regression Testing
- ✅ All hotfixes include unit tests
- ✅ UI tests updated for any UI changes
- ✅ No new crashes introduced
- ✅ Performance benchmarks still met

#### User Acceptance Testing
- ✅ Beta testers validate fixes
- ✅ Feedback shows improvements
- ✅ User-reported bugs are resolved

### Acceptance Criteria
- [ ] No critical bugs remaining
- [ ] Crash-free rate > 99%
- [ ] App Store rating > 4.0 stars
- [ ] User feedback incorporated
- [ ] Performance improvements measurable
- [ ] Roadmap updated for v1.1

### Deliverables
- Hotfix releases (as needed)
- Bug fix reports
- Usage analytics report
- User feedback summary
- Roadmap for v1.1

---

## Phase 10: Multiplayer Foundation (Weeks 25-30) - FUTURE

> **Note**: This phase is planned for future development after the solo experience is mature and stable.

### Objectives
- Implement CRDT-based state synchronization
- Build Multipeer Connectivity for local play
- Integrate SharePlay for remote sessions
- Create party management UI

### Implementation Tasks

#### Weeks 25-26: CRDT State Management

- [ ] **Task 10.1**: Implement `SessionCRDT`
  ```swift
  struct SessionCRDT {
      var siteID: UUID
      var clock: VectorClock
      var operations: [Operation]
      
      mutating func addMessage(_ message: Message)
      mutating func addRoll(_ roll: DiceRoll)
      mutating func updateCharacter(_ character: Character)
      func merge(with remote: SessionCRDT) -> SessionCRDT
  }
  ```

- [ ] **Task 10.2**: Implement `VectorClock`
  ```swift
  struct VectorClock: Comparable {
      private var clocks: [UUID: Int]
      mutating func increment(site: UUID)
      func merge(with other: VectorClock) -> VectorClock
      static func < (lhs: VectorClock, rhs: VectorClock) -> Bool
  }
  ```

- [ ] **Task 10.3**: Define operation types
  - AddMessage
  - AddRoll
  - UpdateCharacterHP
  - AddCondition
  - RemoveCondition
  - AddItem
  - UpdateInitiative

- [ ] **Task 10.4**: Implement conflict resolution
  - Last-write-wins for character state
  - Append-only for messages and rolls
  - Deterministic ordering via vector clocks

#### Weeks 27-28: Multipeer Connectivity

- [ ] **Task 10.5**: Implement `MultiplayerSession`
  ```swift
  actor MultiplayerSession: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate {
      private var session: MCSession
      private var advertiser: MCNearbyServiceAdvertiser?
      private var browser: MCNearbyServiceBrowser?
      
      func host(sessionName: String) async throws
      func join(sessionName: String) async throws
      func broadcast(_ operation: Operation) async throws
      func disconnect() async
  }
  ```

- [ ] **Task 10.6**: Build session discovery UI
  - List nearby sessions
  - Host session with custom name
  - Join session with approval
  - Show connected players

- [ ] **Task 10.7**: Implement turn management
  ```swift
  struct TurnManager {
      var currentTurnIndex: Int
      var turnOrder: [UUID] // Character IDs
      
      mutating func nextTurn()
      func currentPlayer() -> UUID
      func canAct(_ characterID: UUID) -> Bool
  }
  ```

- [ ] **Task 10.8**: Add reconnection handling
  - Detect disconnects
  - Buffer operations during disconnect
  - Sync state on reconnect
  - Show connection status in UI

#### Weeks 29-30: SharePlay Integration

- [ ] **Task 10.9**: Implement `RPGSessionActivity`
  ```swift
  struct RPGSessionActivity: GroupActivity {
      let sessionID: UUID
      let sessionName: String
      var metadata: GroupActivityMetadata { }
  }
  ```

- [ ] **Task 10.10**: Build `SharePlayViewModel`
  ```swift
  @Observable
  class SharePlayViewModel {
      private var groupSession: GroupSession<RPGSessionActivity>?
      private var messenger: GroupSessionMessenger?
      
      func startSharePlay(sessionID: UUID, name: String) async throws
      func configureGroupSession(_ groupSession: GroupSession<RPGSessionActivity>) async
      func broadcast(_ message: SessionMessage) async throws
  }
  ```

- [ ] **Task 10.11**: Integrate with FaceTime
  - Start SharePlay from session
  - Show participant list
  - Handle participants joining/leaving
  - Sync state with all participants

- [ ] **Task 10.12**: Add voice chat (optional)
  - Use CallKit for audio
  - Or leverage FaceTime audio
  - Push-to-talk option
  - Mute controls

### Testing Requirements

#### Unit Tests
- ✅ CRDT operations apply correctly
- ✅ Vector clock comparison is accurate
- ✅ Merge produces deterministic results
- ✅ Operations serialize/deserialize correctly

#### Integration Tests
- ✅ Two devices can connect via Multipeer
- ✅ Operations sync between peers
- ✅ Conflict resolution works as expected
- ✅ SharePlay session starts successfully
- ✅ State stays consistent across all peers

#### End-to-End Tests
- ✅ Complete multiplayer session (4 players)
- ✅ Player disconnects and reconnects mid-session
- ✅ Combat encounter with initiative tracking
- ✅ SharePlay over FaceTime works remotely

### Acceptance Criteria
- [ ] Two devices can play locally over WiFi
- [ ] State remains consistent across all peers
- [ ] Disconnects don't corrupt session state
- [ ] SharePlay works over internet
- [ ] Turn order is clear and enforced
- [ ] Voice chat is functional (if implemented)
- [ ] Multiplayer mode accessible from settings
- [ ] Party management UI is intuitive

### Deliverables
- CRDT-based state synchronization
- Multipeer Connectivity integration
- SharePlay integration
- Party management UI
- Multiplayer test suite
- Multiplayer user guide

---

## Success Metrics

### Phase-Specific Metrics

#### Phase 0-2 (Foundation)
- ✅ 100% test coverage for Core Data and dice
- ✅ Zero compiler warnings
- ✅ CI/CD pipeline passes consistently

#### Phase 3-4 (Core Features)
- ✅ Character creation completes in < 5 minutes
- ✅ DM response time < 5 seconds (95th percentile)
- ✅ Zero data loss in 1000 save operations

#### Phase 5-7 (Polish & Beta)
- ✅ Accessibility score: 100/100
- ✅ Beta tester satisfaction: 4+ stars
- ✅ Crash-free rate: > 99%

#### Phase 8-9 (Launch & Iteration)
- ✅ App Store approval on first submission
- ✅ App Store rating: 4+ stars
- ✅ 1000+ downloads in first month
- ✅ 50+ sessions played per day

#### Phase 10 (Multiplayer - Future)
- ✅ 100+ multiplayer sessions in first week
- ✅ 
