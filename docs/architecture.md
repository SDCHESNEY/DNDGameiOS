# Architecture Documentation

## Overview

The DNDGame iOS application follows a clean architecture pattern combining MVVM (Model-View-ViewModel) with the Repository pattern. This approach ensures separation of concerns, testability, and maintainability.

## Architecture Layers

```
┌─────────────────────────────────────────────┐
│            SwiftUI Views                    │
│  (Session, Character, Dice, Settings)       │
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

## Project Structure

```
DNDGame/
├── App/                        # Application entry point
│   ├── DNDGameApp.swift       # Main app definition
│   ├── AppDelegate.swift      # App lifecycle hooks
│   └── MainTabView.swift      # Root navigation
│
├── Core/                       # Core business logic
│   ├── Models/                # Data models and entities
│   │   └── DNDGame.xcdatamodeld
│   ├── Services/              # Business logic services
│   │   └── Persistence.swift
│   ├── Repositories/          # Data access layer (future)
│   └── Utilities/             # Shared utilities
│       ├── ColorPalette.swift
│       ├── Typography.swift
│       ├── Spacing.swift
│       ├── PrimaryButton.swift
│       └── CardView.swift
│
├── Features/                   # Feature modules
│   ├── Session/               # Game session management
│   │   └── SessionView.swift
│   ├── Character/             # Character creation/management
│   │   └── CharacterView.swift
│   ├── Dice/                  # Dice rolling
│   │   └── DiceView.swift
│   └── Settings/              # App settings
│       └── SettingsView.swift
│
├── Resources/                  # Static resources
│   ├── Assets.xcassets        # Images and colors
│   ├── Sounds/                # Sound effects (future)
│   └── Fonts/                 # Custom fonts (future)
│
└── Tests/                      # Test suites
    ├── UnitTests/             # Unit tests
    │   ├── BaseTestCase.swift
    │   └── PersistenceControllerTests.swift
    └── UITests/               # UI tests
        ├── BaseUITestCase.swift
        └── MainTabViewUITests.swift
```

## Design Patterns

### MVVM (Model-View-ViewModel)

**View**
- SwiftUI views that display UI
- Subscribe to ViewModels using `@Observable`
- No business logic, only presentation

**ViewModel**
- Contains presentation logic
- Manages view state
- Coordinates between services and views
- Uses Swift's `@Observable` macro

**Model**
- Core Data entities
- Business domain models
- Pure Swift structs/classes

### Repository Pattern

Repositories abstract the data layer, providing a clean API for data operations:

```swift
protocol CharacterRepository {
    func fetchAll() async throws -> [Character]
    func fetch(id: UUID) async throws -> Character?
    func save(_ character: Character) async throws
    func delete(_ character: Character) async throws
}
```

Benefits:
- Testability: Easy to mock for unit tests
- Flexibility: Can swap data sources without changing business logic
- Single Responsibility: Separate data access from business logic

### Service Layer

Services encapsulate specific business logic:

```swift
protocol DMService {
    func generateResponse(
        context: SessionContext,
        playerAction: String
    ) async throws -> DMResponse
}

protocol DiceService {
    func roll(_ dice: DiceExpression) -> DiceRollResult
}

protocol RulesEngine {
    func calculateModifier(for abilityScore: Int) -> Int
    func checkSave(dc: Int, modifier: Int) -> Bool
}
```

## Data Flow

### Read Operation
1. View triggers action
2. ViewModel calls Service/Repository
3. Repository fetches from Core Data
4. Data flows back through layers
5. ViewModel updates @Published properties
6. View automatically re-renders

### Write Operation
1. View triggers action with data
2. ViewModel validates and prepares data
3. Service applies business logic
4. Repository saves to Core Data
5. Core Data triggers change notifications
6. ViewModel receives updates
7. View re-renders with new state

## Concurrency

### Swift Concurrency Model
- Use `async/await` for asynchronous operations
- Use `actor` for thread-safe state management
- ViewModels run on `@MainActor`
- Background operations use detached tasks

Example:
```swift
@MainActor
@Observable
class SessionViewModel {
    var messages: [Message] = []
    
    func sendMessage(_ text: String) async {
        do {
            let response = try await dmService.generateResponse(
                context: currentContext,
                playerAction: text
            )
            messages.append(response.message)
        } catch {
            // Handle error
        }
    }
}
```

## Dependency Injection

Use constructor injection for dependencies:

```swift
class SessionViewModel {
    private let dmService: DMService
    private let repository: SessionRepository
    
    init(
        dmService: DMService,
        repository: SessionRepository
    ) {
        self.dmService = dmService
        self.repository = repository
    }
}
```

Benefits:
- Testability: Easy to inject mocks
- Flexibility: Can swap implementations
- Clear dependencies: Explicit in constructor

## Testing Strategy

### Unit Tests
- Test ViewModels with mocked dependencies
- Test Services in isolation
- Test Repository implementations with in-memory Core Data
- Target: 80%+ code coverage

### Integration Tests
- Test data flow between layers
- Test Core Data migrations
- Test CloudKit synchronization (future)

### UI Tests
- Test critical user flows
- Test navigation and tab switching
- Test accessibility features
- Use Page Object pattern for maintainability

## Core Data

### Setup
- NSPersistentContainer with CloudKit support (optional)
- Automatic lightweight migrations enabled
- View context merges changes from parent automatically

### Best Practices
- Perform background operations on background contexts
- Save on background context, merge to view context
- Use batch operations for bulk changes
- Implement proper error handling

## Error Handling

### Strategy
```swift
enum AppError: LocalizedError {
    case persistence(underlying: Error)
    case network(underlying: Error)
    case llm(message: String)
    case validation(message: String)
    
    var errorDescription: String? {
        // User-friendly error messages
    }
}
```

### Best Practices
- Use typed errors over generic Error
- Provide user-friendly error messages
- Log errors for debugging
- Handle errors at appropriate layers

## Privacy & Security

### Principles
- On-device processing preferred (Apple Intelligence)
- API keys stored in Keychain
- No telemetry without explicit consent
- CloudKit for optional cloud sync only

### Implementation
- Use Keychain for sensitive data
- Encrypt user data at rest (Core Data encryption)
- Request minimal permissions
- Clear privacy policy

## Performance Considerations

### Optimization Strategies
- Lazy loading for large lists
- Pagination for history views
- Background context for heavy operations
- Debounce user input for search/filter
- Cache LLM responses when appropriate

### Monitoring
- Measure app launch time
- Track memory usage
- Monitor Core Data performance
- Profile with Instruments

## Future Architecture Enhancements

### Phase 2: Multiplayer
- CRDT-based state synchronization
- Multipeer Connectivity integration
- SharePlay support
- Conflict resolution strategies

### Phase 3: Advanced Features
- Widget framework integration
- Live Activities for combat
- Siri Shortcuts and Intents
- Handoff between devices

## References

- [Apple's App Architecture Guide](https://developer.apple.com/documentation/swift/adopting-swift-concurrency)
- [Core Data Best Practices](https://developer.apple.com/documentation/coredata)
- [SwiftUI Architecture](https://developer.apple.com/tutorials/swiftui)
