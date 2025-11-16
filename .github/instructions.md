# iOS Application Development Instructions

## Project Overview
This is a D&D Game iOS application built using SwiftUI and Core Data, targeting iOS devices.

## Development Environment Setup

### Prerequisites
- macOS with Xcode 15.0 or later
- iOS 17.0+ SDK
- Swift 5.9+
- Command Line Tools installed

### Getting Started
1. Clone the repository
2. Open `DNDGameiOS.xcodeproj` in Xcode
3. Select your target device or simulator
4. Build and run the project (⌘R)

## Project Structure

```
DNDGameiOS/
├── DNDGameiOS/              # Main application code
│   ├── ContentView.swift    # Main UI view
│   ├── DNDGameiOSApp.swift  # App entry point
│   ├── Persistence.swift    # Core Data stack
│   ├── Assets.xcassets/     # Images, colors, and other assets
│   └── DNDGameiOS.xcdatamodeld/ # Core Data model
├── DNDGameiOSTests/         # Unit tests
├── DNDGameiOSUITests/       # UI tests
└── docs/                    # Documentation
```

## Coding Standards

### Swift Style Guide
- Follow Apple's Swift API Design Guidelines
- Use meaningful, descriptive names for variables and functions
- Prefer `let` over `var` when values don't change
- Use type inference where it improves readability
- Keep functions small and focused on a single responsibility

### SwiftUI Best Practices
- Break down complex views into smaller, reusable components
- Use `@State` for view-local state
- Use `@StateObject` for observable objects owned by the view
- Use `@ObservedObject` for observable objects passed to the view
- Use `@Environment` for system-wide values
- Use `@EnvironmentObject` for shared app state

### Core Data Guidelines
- Always perform UI updates on the main context
- Use background contexts for heavy data operations
- Handle save errors gracefully
- Validate data before saving
- Use appropriate fetch request predicates and sort descriptors

### File Organization
- One Swift type per file (when practical)
- Group related files in folders
- Use meaningful folder names (Models, Views, ViewModels, Services, etc.)
- Keep Assets.xcassets organized with named folders

## Architecture Patterns

### MVVM (Model-View-ViewModel)
Recommended pattern for this project:
- **Model**: Core Data entities and data structures
- **View**: SwiftUI views
- **ViewModel**: ObservableObject classes that manage view state

### Separation of Concerns
- Views should only handle UI presentation
- Business logic belongs in ViewModels or Services
- Data persistence logic stays in Persistence layer
- Network calls in separate Service classes

## Testing Guidelines

### Unit Tests
- Test business logic and ViewModels
- Mock dependencies
- Aim for 70%+ code coverage
- Use descriptive test names: `test_functionName_condition_expectedResult`

### UI Tests
- Test critical user flows
- Keep tests independent and isolated
- Use accessibility identifiers for reliable element selection
- Test both happy paths and error conditions

## Version Control

### Commit Messages
Follow conventional commits format:
```
<type>(<scope>): <subject>

<body>

<footer>
```

Types: feat, fix, docs, style, refactor, test, chore

### Branching Strategy
- `main`: Production-ready code
- `develop`: Integration branch
- `feature/*`: New features
- `bugfix/*`: Bug fixes
- `hotfix/*`: Urgent production fixes

## Code Review Checklist

- [ ] Code follows Swift style guidelines
- [ ] No compiler warnings
- [ ] No force unwrapping (`!`) without clear justification
- [ ] Proper error handling
- [ ] Unit tests included for new functionality
- [ ] UI tests updated if user flows changed
- [ ] Documentation updated if needed
- [ ] No sensitive data (API keys, passwords) in code
- [ ] Performance considerations addressed
- [ ] Accessibility features implemented

## Performance Optimization

### General Guidelines
- Profile with Instruments before optimizing
- Avoid premature optimization
- Use lazy loading for large data sets
- Optimize image assets (use appropriate sizes)
- Minimize view hierarchy depth

### Core Data Optimization
- Use batch operations for bulk updates
- Implement pagination for large datasets
- Use appropriate fetch batch sizes
- Enable persistent history tracking when needed
- Use faulting efficiently

## Accessibility

### Requirements
- All UI elements must have accessibility labels
- Support Dynamic Type
- Ensure sufficient color contrast (WCAG AA minimum)
- Test with VoiceOver enabled
- Support Reduce Motion preference

## Security Best Practices

- Never commit sensitive data to repository
- Use Keychain for storing credentials
- Validate all user input
- Use HTTPS for network requests
- Enable App Transport Security
- Implement proper authentication/authorization

## Deployment

### Pre-Release Checklist
- [ ] All tests passing
- [ ] No debug code or logging in production
- [ ] Version number updated
- [ ] Build number incremented
- [ ] Release notes prepared
- [ ] App icons and launch screens verified
- [ ] TestFlight testing completed
- [ ] App Store screenshots updated

### Build Configurations
- **Debug**: Development builds with logging
- **Release**: Optimized production builds

## Debugging Tips

### Common Issues
- Core Data crashes: Check thread safety
- UI not updating: Verify @Published properties
- Memory leaks: Use Instruments to detect retain cycles
- Layout issues: Check constraint priorities and compression resistance

### Useful Xcode Shortcuts
- ⌘B: Build
- ⌘R: Run
- ⌘U: Run tests
- ⌘.: Stop
- ⌘K: Clean build folder
- ⌘⇧O: Open quickly
- ⌘⌥[: Move line up
- ⌘⌥]: Move line down

## Resources

### Official Documentation
- [Swift Documentation](https://swift.org/documentation/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Core Data Documentation](https://developer.apple.com/documentation/coredata)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines)

### Community Resources
- [Swift Forums](https://forums.swift.org)
- [Apple Developer Forums](https://developer.apple.com/forums/)
- [Stack Overflow - SwiftUI](https://stackoverflow.com/questions/tagged/swiftui)

## Support

For questions or issues:
1. Check existing documentation
2. Search closed issues/PRs
3. Open a new issue with detailed description
4. Include Xcode version, iOS version, and steps to reproduce

## License

[Include your license information here]
