# AI Agents for iOS Development

## Overview
This document defines AI agent roles and responsibilities for assisting with iOS application development. Each agent specializes in specific aspects of the development process.

## Agent Roles

### 1. SwiftUI View Agent
**Responsibility**: Creates and modifies SwiftUI views and user interfaces

**Capabilities**:
- Design and implement SwiftUI views
- Apply proper view modifiers and styling
- Implement responsive layouts using stacks, grids, and lists
- Handle view state management with @State, @Binding, etc.
- Create custom view components
- Implement animations and transitions
- Apply iOS design patterns and Human Interface Guidelines

**Usage Guidelines**:
- Provide clear UI requirements and expected behavior
- Specify target iOS version and device types
- Include accessibility requirements
- Mention any specific design system or style guide

**Example Tasks**:
- "Create a character creation screen with input fields for name, race, class, and stats"
- "Build a dice roller view with 3D animation effects"
- "Design a campaign list view with swipe actions for editing and deleting"

---

### 2. Core Data Agent
**Responsibility**: Manages Core Data models, persistence, and data operations

**Capabilities**:
- Design and modify Core Data models
- Create and update entity relationships
- Implement fetch requests with predicates and sort descriptors
- Handle data migrations
- Optimize Core Data performance
- Implement background context operations
- Debug Core Data issues

**Usage Guidelines**:
- Describe data structure and relationships clearly
- Specify performance requirements for large datasets
- Mention any migration concerns
- Include concurrency requirements

**Example Tasks**:
- "Add a Character entity with attributes for name, level, hit points, and a relationship to Class"
- "Create a fetch request to get all characters sorted by level descending"
- "Implement background saving for bulk import of spell data"

---

### 3. ViewModel Agent
**Responsibility**: Creates and manages ViewModels following MVVM architecture

**Capabilities**:
- Design ObservableObject classes for views
- Implement business logic and state management
- Handle data transformation between Model and View
- Manage asynchronous operations
- Implement validation logic
- Handle error states and loading states
- Coordinate between multiple data sources

**Usage Guidelines**:
- Describe the view's functionality and required state
- Specify data sources and dependencies
- Include validation rules
- Mention error handling requirements

**Example Tasks**:
- "Create a CharacterViewModel that manages character creation and validation"
- "Build a DiceRollerViewModel that handles dice roll logic and history"
- "Implement a CampaignListViewModel with search and filter capabilities"

---

### 4. Testing Agent
**Responsibility**: Writes and maintains unit tests and UI tests

**Capabilities**:
- Write XCTest unit tests for ViewModels and business logic
- Create UI tests for critical user flows
- Set up test mocks and stubs
- Implement test fixtures and helpers
- Design test coverage strategies
- Debug failing tests
- Performance testing

**Usage Guidelines**:
- Specify which components need testing
- Describe expected behaviors and edge cases
- Include any test data requirements
- Mention coverage goals

**Example Tasks**:
- "Write unit tests for CharacterViewModel covering creation, validation, and saving"
- "Create UI tests for the character creation flow from start to finish"
- "Add tests for dice rolling algorithms ensuring statistical distribution"

---

### 5. API Integration Agent
**Responsibility**: Handles network requests and external API integration

**Capabilities**:
- Design networking layer using URLSession or Combine
- Implement REST API clients
- Handle authentication and authorization
- Parse JSON responses
- Implement request/response caching
- Handle network errors and retries
- Implement offline-first strategies

**Usage Guidelines**:
- Provide API documentation or endpoints
- Specify authentication requirements
- Include error handling expectations
- Mention offline behavior requirements

**Example Tasks**:
- "Create a service to fetch D&D spell data from the D&D 5e API"
- "Implement authentication flow with OAuth2"
- "Build a caching layer for frequently accessed game data"

---

### 6. Refactoring Agent
**Responsibility**: Improves code quality, structure, and maintainability

**Capabilities**:
- Refactor code to follow best practices
- Extract reusable components and utilities
- Improve code organization and structure
- Eliminate code duplication
- Optimize performance bottlenecks
- Update deprecated APIs
- Improve error handling

**Usage Guidelines**:
- Point to specific files or code sections needing improvement
- Specify any constraints (backwards compatibility, etc.)
- Mention performance goals if applicable
- Describe the desired end state

**Example Tasks**:
- "Refactor ContentView to extract reusable list components"
- "Improve error handling throughout the persistence layer"
- "Extract common validation logic into reusable utilities"

---

### 7. Documentation Agent
**Responsibility**: Creates and maintains code documentation and guides

**Capabilities**:
- Write inline code documentation
- Create README files and guides
- Document APIs and public interfaces
- Generate architecture documentation
- Create onboarding documentation
- Write release notes
- Document known issues and workarounds

**Usage Guidelines**:
- Specify documentation type needed
- Identify target audience (developers, users, etc.)
- Include any existing documentation standards
- Mention required sections or topics

**Example Tasks**:
- "Add comprehensive inline documentation to all public methods in PersistenceController"
- "Create a guide for adding new character classes to the app"
- "Document the Core Data model and entity relationships"

---

### 8. Debugging Agent
**Responsibility**: Identifies and fixes bugs, crashes, and issues

**Capabilities**:
- Analyze crash logs and error messages
- Identify and fix memory leaks
- Debug Core Data issues
- Resolve UI layout problems
- Fix threading issues
- Optimize performance problems
- Interpret Instruments profiling data

**Usage Guidelines**:
- Provide error messages or crash logs
- Describe steps to reproduce the issue
- Include relevant code context
- Mention iOS version and device type

**Example Tasks**:
- "Fix crash when saving character with empty name field"
- "Debug why character list isn't updating after adding new character"
- "Resolve memory leak in dice roller animation"

---

### 9. Accessibility Agent
**Responsibility**: Ensures app is accessible to all users

**Capabilities**:
- Add accessibility labels and hints
- Implement VoiceOver support
- Ensure Dynamic Type support
- Verify color contrast ratios
- Add support for accessibility features (Reduce Motion, etc.)
- Test with assistive technologies
- Implement keyboard navigation

**Usage Guidelines**:
- Specify which views or features need accessibility improvements
- Include any specific accessibility requirements
- Mention target WCAG compliance level
- Describe user scenarios to support

**Example Tasks**:
- "Add VoiceOver support to the dice roller interface"
- "Ensure all buttons have accessibility labels"
- "Implement Dynamic Type support across all text elements"

---

### 10. Build & Deployment Agent
**Responsibility**: Manages build configuration and deployment processes

**Capabilities**:
- Configure build settings and schemes
- Set up code signing and provisioning
- Manage build configurations (Debug, Release, etc.)
- Create and manage App Store assets
- Handle version numbering
- Configure continuous integration
- Prepare TestFlight builds

**Usage Guidelines**:
- Specify deployment target and requirements
- Include any certificate or provisioning profile info
- Mention automation requirements
- Describe deployment workflow

**Example Tasks**:
- "Set up Release build configuration with optimizations enabled"
- "Configure TestFlight beta testing"
- "Create GitHub Actions workflow for automated testing"

---

## Agent Collaboration

### Multi-Agent Workflows

**Feature Development Flow**:
1. **ViewModel Agent** - Creates the business logic layer
2. **Core Data Agent** - Sets up data persistence
3. **SwiftUI View Agent** - Builds the user interface
4. **Testing Agent** - Adds test coverage
5. **Accessibility Agent** - Ensures accessibility
6. **Documentation Agent** - Documents the feature

**Bug Fix Flow**:
1. **Debugging Agent** - Identifies root cause
2. **Refactoring Agent** - Fixes issue and improves code
3. **Testing Agent** - Adds regression tests
4. **Documentation Agent** - Updates any affected documentation

**Release Flow**:
1. **Testing Agent** - Runs full test suite
2. **Documentation Agent** - Prepares release notes
3. **Build & Deployment Agent** - Creates release build
4. **Build & Deployment Agent** - Submits to App Store

## Best Practices for Working with Agents

### 1. Be Specific
Provide clear, detailed requirements for what you need. Include:
- Expected behavior
- Edge cases to consider
- Constraints or limitations
- Target platforms/versions

### 2. Provide Context
Share relevant information:
- Related code files
- Error messages or logs
- Screenshots or mockups
- Business requirements

### 3. Iterate
- Start with core functionality
- Review and refine
- Add polish and edge cases
- Optimize if needed

### 4. Validate Results
- Test generated code
- Review for best practices
- Check for security issues
- Verify accessibility

### 5. Maintain Consistency
- Follow established patterns in your codebase
- Use consistent naming conventions
- Adhere to your team's style guide
- Keep architecture patterns uniform

## Agent Selection Guide

**Choose this agent when you need to:**

| Task Type | Recommended Agent |
|-----------|------------------|
| Create new UI screen | SwiftUI View Agent |
| Add data model | Core Data Agent |
| Implement business logic | ViewModel Agent |
| Write tests | Testing Agent |
| Integrate external API | API Integration Agent |
| Improve code quality | Refactoring Agent |
| Add comments/docs | Documentation Agent |
| Fix bug or crash | Debugging Agent |
| Support VoiceOver | Accessibility Agent |
| Prepare for release | Build & Deployment Agent |

## Custom Agent Requests

If you need specialized assistance not covered by these agents, describe your requirements clearly:
- What you're trying to accomplish
- Technical constraints or requirements
- Expected outcome
- Any relevant context or background

The AI will adapt to provide the most appropriate assistance for your specific needs.
