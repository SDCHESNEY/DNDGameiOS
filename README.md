# DNDGame - iOS RPG Dungeon Master

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen)](https://github.com/yourusername/DNDGame)
[![Tests](https://img.shields.io/badge/tests-11%2F11%20passing-brightgreen)](https://github.com/yourusername/DNDGame)
[![Phase](https://img.shields.io/badge/phase-0%20complete-blue)](https://github.com/yourusername/DNDGame)
[![iOS](https://img.shields.io/badge/iOS-17.0%2B-blue)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-6-orange)](https://swift.org)

## Overview

A native iOS application providing an immersive D&D-style RPG experience powered by on-device Apple Intelligence or OpenAI API. This app brings the magic of a great Dungeon Master to your iPhone or iPad with privacy-first, offline-capable gameplay.

**Phase 0 (Project Foundation)** is now complete! ✅ The project has a solid architecture, comprehensive testing infrastructure, and is ready for Phase 1 development.

## 🚀 Current Status

**Last Updated**: November 16, 2025  
**Current Phase**: Phase 0 Complete ✅ | Phase 1 Ready to Start  
**Build**: ✅ Passing | **Tests**: ✅ 11/11 Passing | **Coverage**: TBD

### Quick Stats
- **Swift Files**: 21 (14 app + 7 test)
- **Lines of Code**: ~1,500
- **Test Coverage**: Unit tests + UI tests implemented
- **Documentation**: Complete (architecture, design system, validation)

## Phase 0 Completion Status ✅

### Completed Tasks

#### Week 1: Project Setup
- ✅ **Task 0.1**: Initialize Xcode project
  - iOS 17.0+ deployment target configured
  - SwiftUI + Core Data integration
  - Bundle identifier configured

- ✅ **Task 0.2**: Establish project structure
  - Created organized folder structure:
    - `App/` - Application entry point and navigation
    - `Core/Models/` - Core Data models
    - `Core/Services/` - Business logic services
    - `Core/Repositories/` - Data access layer (ready for Phase 1)
    - `Core/Utilities/` - Design system and helpers
    - `Features/` - Feature-specific modules (Session, Character, Dice, Settings)
    - `Resources/` - Assets, sounds, fonts
    - `DNDGameTests/` - Unit tests
    - `DNDGameUITests/` - UI tests

- ✅ **Task 0.3**: Configure Core Data stack
  - Implemented `PersistenceController` with optional CloudKit support
  - Added preview controller for SwiftUI previews
  - Configured automatic migrations and merge policies
  - In-memory store support for testing

- ✅ **Task 0.4**: Set up dependency management
  - Created `.swiftlint.yml` configuration
  - Configured CI/CD pipeline

#### Week 2: CI/CD and Testing Infrastructure

- ✅ **Task 0.5**: Configure GitHub Actions
  - Created `.github/workflows/ci.yml`
  - Automated build and test workflow
  - SwiftLint integration

- ✅ **Task 0.6**: Implement base test infrastructure
  - Created `BaseTestCase` for unit tests with Core Data utilities
  - Created `BaseUITestCase` for UI tests with helpers
  - Implemented Core Data in-memory stack for tests
  - Added 11 passing tests (5 unit + 6 UI)

- ✅ **Task 0.7**: Create app navigation structure
  - Implemented `MainTabView` with 4 tabs:
    - **Sessions** - Game session management
    - **Characters** - Character creation and management
    - **Dice Roller** - Dice rolling interface
    - **Settings** - App configuration
  - Created placeholder views for each feature
  - Set up AppDelegate for lifecycle management

- ✅ **Task 0.8**: Design system foundation
  - Created complete design system:
    - `ColorPalette.swift` - Color tokens with light/dark mode
    - `Typography.swift` - Text style hierarchy
    - `Spacing.swift` - Layout constants and corner radius
    - `PrimaryButton.swift` - Reusable button components
    - `CardView.swift` - Card container component
  - Full documentation in `docs/design-system.md`

## Architecture

### Technology Stack
- **Language**: Swift 6
- **UI Framework**: SwiftUI with Observation framework
- **Persistence**: Core Data with optional CloudKit sync
- **Testing**: XCTest (unit + UI tests)
- **CI/CD**: GitHub Actions
- **Code Quality**: SwiftLint

### Project Structure
```
DNDGame/
├── App/
│   ├── DNDGameApp.swift              # App entry point with AppDelegate
│   ├── AppDelegate.swift             # Lifecycle management
│   └── MainTabView.swift             # Main navigation (4 tabs)
├── Core/
│   ├── Models/
│   │   └── DNDGame.xcdatamodeld     # Core Data model
│   ├── Services/
│   │   └── Persistence.swift        # Core Data stack
│   ├── Repositories/                # Ready for Phase 1
│   └── Utilities/                   # Design system
│       ├── ColorPalette.swift       # Color tokens
│       ├── Typography.swift         # Text styles
│       ├── Spacing.swift            # Layout constants
│       ├── PrimaryButton.swift      # Button components
│       └── CardView.swift           # Card container
├── Features/
│   ├── Session/
│   │   └── SessionView.swift        # Game sessions (placeholder)
│   ├── Character/
│   │   └── CharacterView.swift      # Characters (placeholder)
│   ├── Dice/
│   │   └── DiceView.swift           # Dice roller (placeholder)
│   └── Settings/
│       └── SettingsView.swift       # App settings
├── Resources/
│   ├── Assets.xcassets              # Images and colors
│   ├── Sounds/                      # Sound effects (Phase 2)
│   └── Fonts/                       # Custom fonts (future)
├── DNDGameTests/
│   ├── BaseTestCase.swift           # Test utilities
│   ├── PersistenceControllerTests.swift
│   └── DNDGameTests.swift           # Original tests
└── DNDGameUITests/
    ├── BaseUITestCase.swift         # UI test utilities
    ├── MainTabViewUITests.swift     # Navigation tests
    ├── DNDGameUITests.swift         # Original UI tests
    └── DNDGameUITestsLaunchTests.swift
```

## Testing

### Running Tests

#### All Tests
```bash
xcodebuild test \
  -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

#### Unit Tests Only
```bash
xcodebuild test \
  -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:DNDGameTests
```

#### UI Tests Only
```bash
xcodebuild test \
  -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -only-testing:DNDGameUITests
```

#### SwiftLint
```bash
swiftlint lint
# Or with strict mode
swiftlint lint --strict
```

### Test Coverage ✅
- **Unit tests**: 5/5 passing
  - PersistenceController initialization
  - In-memory store verification
  - Context save operations
  - Background context creation
- **UI tests**: 6/6 passing
  - App launch verification
  - Tab bar visibility
  - All tabs accessibility
  - Navigation between tabs
  - Launch performance
  - Example tests
- **Total**: 11/11 tests passing (100%)

## Design System

Complete design system documentation available in `docs/design-system.md`.

### Colors (ColorPalette.swift)
- **Primary Colors**: Dark, Medium, Light purple tones
- **Accent Colors**: Gold, Red, Green, Blue
- **UI Colors**: Background Primary/Secondary, Text Primary/Secondary
- **Semantic Colors**: Success (Green), Warning (Orange), Error (Red), Info (Blue)
- Supports light and dark modes

### Typography (Typography.swift)
- **Headlines**: Large Title, Title 1-3
- **Body**: Body, Body Emphasized, Callout, Caption
- **Special**: Dice Roll (48pt), Stat Value (32pt)
- Uses SF Symbols and system fonts
- Full Dynamic Type support

### Spacing (Spacing.swift)
- **XXSmall**: 4pt
- **XSmall**: 8pt
- **Small**: 12pt
- **Medium**: 16pt
- **Large**: 24pt
- **XLarge**: 32pt
- **XXLarge**: 48pt

### Components
- **PrimaryButton**: Gold accent, full-width, loading state support
- **SecondaryButton**: Outline style for secondary actions
- **CardView**: Container with elevation and rounded corners

### Corner Radius
- Small: 4pt, Medium: 8pt, Large: 12pt, XLarge: 16pt, Circular: 50%

### Icon Sizes
- Small: 16pt, Medium: 24pt, Large: 32pt, XLarge: 48pt

## Continuous Integration

GitHub Actions workflow configured in `.github/workflows/ci.yml`:
1. Checkout code
2. Set up Xcode 15.4+
3. Install SwiftLint
4. Run SwiftLint with strict mode
5. Clean build project
6. Run unit tests
7. Upload test results as artifacts

**Status**: ✅ Configured and ready for GitHub push

## 📋 Next Steps: Phase 1

**Phase 1: Core Data Models & Persistence** (Weeks 3-4)

Will implement:
- Complete Core Data schema (GameSession, Character, Message, DiceRoll entities)
- Repository pattern for data access
- Character templates and archetypes
- Session persistence and history
- Export/import functionality
- Data migration framework

See `docs/roadmap.md` for complete Phase 1 details.

## 🛠 Requirements

- **Xcode**: 15.0+ (tested on 26.1)
- **iOS**: 17.0+ (iOS 18.0+ for Apple Intelligence)
- **Swift**: 6.0
- **macOS**: 14+ (for development)
- **SwiftLint**: Optional but recommended

## 🚀 Development

### Building the App
```bash
# Open project
open DNDGame.xcodeproj

# Or build from command line
xcodebuild -project DNDGame.xcodeproj -scheme DNDGame clean build
```

### Running the App
1. Open `DNDGame.xcodeproj` in Xcode
2. Select the DNDGame scheme
3. Choose iPhone or iPad simulator
4. Build and run (⌘R)

The app will launch with 4 tabs: Session, Character, Dice, and Settings (all placeholders ready for Phase 1).

### Code Style
- Follow SwiftLint rules defined in `.swiftlint.yml`
- Use design system constants from `Core/Utilities/`
- Write tests for all new functionality (TDD approach)
- Use `@Observable` for ViewModels (Swift 6 observation)
- Follow MVVM + Repository architecture pattern

### Adding New Features
1. Create feature module under `Features/`
2. Add ViewModel with `@Observable` macro
3. Create SwiftUI views
4. Add corresponding tests
5. Update navigation if needed
6. Document in architecture.md

## 📚 Documentation

Comprehensive documentation is available:

### Phase 0 Documentation
- **VALIDATION_SUMMARY.md** - Quick validation overview
- **PHASE0_VALIDATION.md** - Detailed validation report with test results
- **PHASE0_COMPLETE.md** - Integration guide and next steps
- **PHASE0_SUMMARY.md** - Full implementation summary
- **PHASE0_CHECKLIST.md** - Quick reference checklist
- **FILE_STRUCTURE.md** - Complete file organization reference

### Technical Documentation
- **docs/architecture.md** - System architecture and design patterns
- **docs/design-system.md** - UI/UX guidelines and component library
- **docs/roadmap.md** - Complete development roadmap (all phases)
- **docs/idea-ios.md** - Original project specification and vision

### Getting Started
1. Read `VALIDATION_SUMMARY.md` for Phase 0 overview
2. Review `docs/architecture.md` for system design
3. Check `docs/design-system.md` for UI guidelines
4. See `docs/roadmap.md` for Phase 1 tasks

## 🎉 Phase 0 Achievements

**Completion Date**: November 16, 2025

### What Was Built
- ✅ **21 Swift files** (14 app + 7 test)
- ✅ **Complete project structure** with organized folders
- ✅ **Design system** with reusable components
- ✅ **Testing infrastructure** with base classes and utilities
- ✅ **CI/CD pipeline** configured for GitHub Actions
- ✅ **Comprehensive documentation** (9 documents)

### Validation Results
- ✅ **Build**: SUCCESS (0 errors, 0 warnings)
- ✅ **Unit Tests**: 5/5 PASSING
- ✅ **UI Tests**: 6/6 PASSING
- ✅ **Total Tests**: 11/11 PASSING (100%)

### Issues Fixed During Validation
1. Added `import CoreData` to MainTabView.swift
2. Updated PersistenceControllerTests for file system synchronization
3. Moved test files to correct Xcode target directories

### Ready for Phase 1 ✅
All acceptance criteria met. Project foundation is solid and ready for feature development.

## 🤝 Contributing

When Phase 1 begins, contributions will follow:
1. Fork the repository
2. Create a feature branch
3. Write tests first (TDD)
4. Implement the feature
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This is a fan-made, non-commercial project for educational and personal use.

### Trademarks
"Dungeons & Dragons" and "D&D" are registered trademarks of Wizards of the Coast LLC. This project is not affiliated with, endorsed by, or sponsored by Wizards of the Coast.

### Game Content
This project uses only content permitted by the [System Reference Document (SRD) 5.1](https://dnd.wizards.com/resources/systems-reference-document) or original content. No proprietary D&D content is distributed.

### Privacy
This app prioritizes user privacy:
- On-device processing with Apple Intelligence when possible
- Optional cloud sync via iCloud (user controlled)
- No telemetry or tracking
- User data never leaves the device unless explicitly enabled

## 👨‍💻 Author

**Shawn Chesney** - 2025

## 🔗 Links

- **Documentation**: See `docs/` folder
- **Roadmap**: [docs/roadmap.md](docs/roadmap.md)
- **Architecture**: [docs/architecture.md](docs/architecture.md)
- **Design System**: [docs/design-system.md](docs/design-system.md)

---

**Status**: Phase 0 Complete ✅ | Ready for Phase 1 Development 🚀  
**Last Updated**: November 16, 2025
