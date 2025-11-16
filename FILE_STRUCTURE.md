# DNDGame - File Structure Reference

## Complete File Tree

```
DNDGame/
├── .github/
│   └── workflows/
│       └── ci.yml                          # GitHub Actions CI/CD pipeline
├── .swiftlint.yml                          # SwiftLint configuration
├── README.md                               # Project README
├── PHASE0_COMPLETE.md                      # Phase 0 completion guide
│
├── docs/
│   ├── idea-ios.md                         # Original project specification
│   ├── roadmap.md                          # Development roadmap
│   ├── architecture.md                     # Architecture documentation
│   └── design-system.md                    # Design system style guide
│
├── DNDGame/
│   ├── App/                                # Application layer
│   │   ├── DNDGameApp.swift               # Main app definition with AppDelegate
│   │   ├── AppDelegate.swift              # App lifecycle management
│   │   └── MainTabView.swift              # Root tab navigation (4 tabs)
│   │
│   ├── Core/                               # Core business logic
│   │   ├── Models/                        # Data models
│   │   │   └── DNDGame.xcdatamodeld/     # Core Data model
│   │   │       └── DNDGame.xcdatamodel/
│   │   │           └── contents
│   │   │
│   │   ├── Services/                      # Business services
│   │   │   └── Persistence.swift          # Core Data persistence controller
│   │   │
│   │   ├── Repositories/                  # Data access (Phase 1)
│   │   │   [Ready for implementation]
│   │   │
│   │   └── Utilities/                     # Shared utilities & design system
│   │       ├── ColorPalette.swift         # Color design tokens
│   │       ├── Typography.swift           # Typography system
│   │       ├── Spacing.swift              # Spacing & layout constants
│   │       ├── PrimaryButton.swift        # Button components
│   │       └── CardView.swift             # Card container component
│   │
│   ├── Features/                           # Feature modules
│   │   ├── Session/                       # Game session management
│   │   │   └── SessionView.swift          # Session list/detail view
│   │   │
│   │   ├── Character/                     # Character management
│   │   │   └── CharacterView.swift        # Character list/detail view
│   │   │
│   │   ├── Dice/                          # Dice rolling
│   │   │   └── DiceView.swift             # Dice roller interface
│   │   │
│   │   └── Settings/                      # App settings
│   │       └── SettingsView.swift         # Settings interface
│   │
│   ├── Resources/                          # Static resources
│   │   ├── Assets.xcassets/               # Images and colors
│   │   │   ├── Contents.json
│   │   │   ├── AccentColor.colorset/
│   │   │   └── AppIcon.appiconset/
│   │   ├── Sounds/                        # Sound effects (Phase 2)
│   │   └── Fonts/                         # Custom fonts (future)
│   │
│   └── ContentView.swift                   # [Legacy - can be removed]
│
├── Tests/
│   ├── UnitTests/                          # Unit test suite
│   │   ├── BaseTestCase.swift             # Base test class with utilities
│   │   └── PersistenceControllerTests.swift  # Persistence tests
│   │
│   └── UITests/                            # UI test suite
│       ├── BaseUITestCase.swift           # Base UI test class
│       └── MainTabViewUITests.swift       # Tab navigation tests
│
├── DNDGameTests/                           # Xcode-generated test target
│   └── DNDGameTests.swift                 # [Original test file]
│
├── DNDGameUITests/                         # Xcode-generated UI test target
│   ├── DNDGameUITests.swift               # [Original UI test file]
│   └── DNDGameUITestsLaunchTests.swift    # [Original launch test]
│
└── DNDGame.xcodeproj/                      # Xcode project
    ├── project.pbxproj
    └── project.xcworkspace/
```

## File Count Summary

### Implemented Files (Phase 0)
- **App Layer**: 3 files
- **Core Layer**: 7 files (1 data model + 1 service + 5 utilities)
- **Feature Views**: 4 files (Session, Character, Dice, Settings)
- **Tests**: 4 files (2 unit + 2 UI test files)
- **Documentation**: 4 files (architecture, design system, roadmap, idea)
- **Configuration**: 2 files (SwiftLint, GitHub Actions)

**Total New Files**: 24 files + directory structure

### Legacy Files (To Keep for Now)
- ContentView.swift (can be removed after Xcode integration)
- DNDGameTests.swift (original test file)
- DNDGameUITests.swift (original UI test file)
- DNDGameUITestsLaunchTests.swift (original launch test)

## Key Files by Purpose

### App Entry Points
- `App/DNDGameApp.swift` - SwiftUI app definition
- `App/AppDelegate.swift` - UIKit lifecycle hooks
- `App/MainTabView.swift` - Root navigation

### Design System
- `Core/Utilities/ColorPalette.swift` - Color tokens
- `Core/Utilities/Typography.swift` - Text styles
- `Core/Utilities/Spacing.swift` - Layout constants
- `Core/Utilities/PrimaryButton.swift` - Button components
- `Core/Utilities/CardView.swift` - Card component

### Data Layer
- `Core/Models/DNDGame.xcdatamodeld` - Core Data schema
- `Core/Services/Persistence.swift` - Data persistence

### Feature Modules
Each feature has its own directory under `Features/`:
- Session - Game sessions
- Character - Character management
- Dice - Dice rolling
- Settings - App configuration

### Testing Infrastructure
- `Tests/UnitTests/BaseTestCase.swift` - Test utilities
- `Tests/UITests/BaseUITestCase.swift` - UI test utilities

### Documentation
- `docs/architecture.md` - System architecture
- `docs/design-system.md` - UI/UX guidelines
- `docs/roadmap.md` - Development phases
- `PHASE0_COMPLETE.md` - Implementation status

### CI/CD
- `.github/workflows/ci.yml` - Automated testing
- `.swiftlint.yml` - Code style enforcement

## Next Steps

1. **Add files to Xcode project** (see PHASE0_COMPLETE.md)
2. **Verify build** (⌘B)
3. **Run tests** (⌘U)
4. **Commit to Git**
   ```bash
   git add .
   git commit -m "Phase 0: Project foundation complete"
   ```
5. **Begin Phase 1**: Core Data models and repositories

## Phase 1 Preview

Files to be created in Phase 1:
- `Core/Models/GameSession+CoreData.swift`
- `Core/Models/Character+CoreData.swift`
- `Core/Models/Message+CoreData.swift`
- `Core/Models/DiceRoll+CoreData.swift`
- `Core/Repositories/SessionRepository.swift`
- `Core/Repositories/CharacterRepository.swift`
- Plus corresponding tests

## Maintenance Notes

### Adding New Features
1. Create directory under `Features/`
2. Add View, ViewModel, and related files
3. Update MainTabView if adding new tab
4. Create corresponding tests

### Adding New Utilities
1. Add to `Core/Utilities/`
2. Follow existing naming conventions
3. Include SwiftUI previews
4. Document in design-system.md

### Adding New Services
1. Add to `Core/Services/`
2. Create protocol-based interface
3. Provide mock implementation for tests
4. Document in architecture.md
