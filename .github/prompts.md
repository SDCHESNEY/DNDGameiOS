# AI Prompts for iOS Development

## Overview
This document contains effective prompt templates and examples for working with AI assistants on iOS development tasks. Use these as starting points and customize them for your specific needs.

---

## SwiftUI View Prompts

### Creating New Views

**Basic View Creation**:
```
Create a SwiftUI view called [ViewName] that displays [description].
Include [specific UI elements] and handle [user interactions].
Target iOS [version] and support [device types].
```

**Example**:
```
Create a SwiftUI view called CharacterSheetView that displays a D&D character's information.
Include sections for basic info (name, race, class), ability scores, and equipment.
Target iOS 17 and support all iPhone sizes.
```

**Complex View with State**:
```
Build a [ViewName] that:
- Displays [data description]
- Allows users to [actions]
- Updates when [conditions]
- Shows [loading/error states]
- Uses [specific SwiftUI components]
Apply [styling/theming requirements]
```

**Example**:
```
Build a SpellbookView that:
- Displays a list of spells grouped by level
- Allows users to search and filter spells
- Updates when new spells are added
- Shows loading spinner while fetching and error message if fetch fails
- Uses LazyVStack for performance with large lists
Apply dark mode compatible styling with custom accent color
```

### Modifying Existing Views

**Adding Features**:
```
Update [ViewName] to add [feature description].
Maintain existing [functionality] and ensure [compatibility].
```

**Example**:
```
Update ContentView to add a tab bar navigation with three tabs: Characters, Campaigns, and Settings.
Maintain existing character list functionality and ensure backward compatibility with saved data.
```

**Improving Layout**:
```
Refactor the layout of [ViewName] to:
- [layout improvement 1]
- [layout improvement 2]
- Support [device orientations/sizes]
Ensure accessibility is maintained
```

---

## Core Data Prompts

### Model Design

**Creating Entities**:
```
Create a Core Data entity called [EntityName] with:
- Attributes: [list attributes with types]
- Relationships: [describe relationships]
- Validation rules: [any constraints]
Generate the NSManagedObject subclass
```

**Example**:
```
Create a Core Data entity called Character with:
- Attributes: name (String), level (Int16), experiencePoints (Int32), createdDate (Date)
- Relationships: characterClass (to-one with CharacterClass), campaigns (to-many with Campaign)
- Validation rules: name is required and max 50 characters, level is 1-20
Generate the NSManagedObject subclass
```

### Data Operations

**Fetch Requests**:
```
Create a fetch request for [EntityName] that:
- Filters by [conditions]
- Sorts by [criteria]
- Limits to [number] results
- Includes [relationship prefetching if needed]
```

**Example**:
```
Create a fetch request for Character that:
- Filters by characters with level >= 5
- Sorts by name ascending
- Limits to 20 results
- Prefetches the characterClass relationship
```

**Complex Operations**:
```
Implement a [operation name] function that:
- Performs [data operation] on [entity]
- Uses [main/background] context
- Handles errors by [error handling strategy]
- Validates [data constraints]
```

---

## ViewModel Prompts

### Creating ViewModels

**Basic ViewModel**:
```
Create a ViewModel for [ViewName] that:
- Manages state for [state properties]
- Implements functions for [operations]
- Publishes changes for [properties]
- Handles [data sources]
```

**Example**:
```
Create a ViewModel for CharacterCreationView that:
- Manages state for name, selectedClass, and abilityScores
- Implements functions for saving, validating, and resetting
- Publishes changes for all form fields
- Handles Core Data persistence
```

**Advanced ViewModel**:
```
Build a [ViewModelName] that:
- Fetches data from [sources]
- Implements [business logic]
- Handles [async operations]
- Manages [loading/error states]
- Provides [computed properties]
- Implements [search/filter logic]
```

---

## Testing Prompts

### Unit Tests

**Testing ViewModels**:
```
Write unit tests for [ViewModelName] that cover:
- [function name]: test [scenarios]
- [function name]: test [edge cases]
- [property name]: verify [behavior]
Mock [dependencies] as needed
```

**Example**:
```
Write unit tests for CharacterViewModel that cover:
- createCharacter: test successful creation and validation failures
- updateLevel: test level increase with experience gain
- deleteCharacter: verify cleanup and cascading deletes
Mock the Core Data context
```

### UI Tests

**Testing User Flows**:
```
Create UI tests for [flow description] that:
1. [step 1]
2. [step 2]
3. [step 3]
Verify [expected results]
Test both success and failure paths
```

**Example**:
```
Create UI tests for character creation flow that:
1. Launch app and tap "New Character" button
2. Fill in name, select class, and roll ability scores
3. Tap "Save" button
Verify character appears in character list
Test validation by submitting with empty name
```

---

## Refactoring Prompts

### Code Improvement

**Extract Components**:
```
Refactor [FileName] by extracting:
- [component 1]: used for [purpose]
- [component 2]: used for [purpose]
Ensure reusability and maintain existing functionality
```

**Example**:
```
Refactor ContentView by extracting:
- CharacterListRow: used for displaying individual character cells
- EmptyStateView: used for showing "no characters" message
Ensure reusability across different list views and maintain existing functionality
```

**Improve Structure**:
```
Reorganize [FileName/folder] to:
- Separate [concerns]
- Follow [pattern/architecture]
- Improve [specific aspect]
Maintain backwards compatibility
```

---

## API Integration Prompts

### Network Layer

**Creating API Client**:
```
Create an API client for [API name] that:
- Fetches [data types]
- Supports [HTTP methods]
- Handles [authentication]
- Parses responses to [model types]
- Implements error handling for [error types]
Use [URLSession/Combine/async-await]
```

**Example**:
```
Create an API client for D&D 5e API that:
- Fetches spells, monsters, and equipment
- Supports GET requests
- No authentication required
- Parses JSON responses to Spell, Monster, and Equipment models
- Implements error handling for network errors and invalid JSON
Use async-await with URLSession
```

---

## Debugging Prompts

### Problem Solving

**Investigating Issues**:
```
Debug the following issue in [FileName]:
[Describe the problem]
Error message: [paste error]
Steps to reproduce:
1. [step 1]
2. [step 2]
Expected: [expected behavior]
Actual: [actual behavior]
```

**Example**:
```
Debug the following issue in CharacterListView:
Characters aren't appearing after being created
Error message: None visible in console
Steps to reproduce:
1. Create new character
2. Navigate back to character list
Expected: New character appears in list
Actual: List is empty or doesn't update
```

**Performance Issues**:
```
Analyze and fix performance issues in [FileName/feature]:
- Symptom: [what's slow]
- Occurs when: [conditions]
- Profiling shows: [instruments data if available]
Optimize for [specific metric]
```

---

## Documentation Prompts

### Code Documentation

**Adding Comments**:
```
Add comprehensive documentation to [FileName] including:
- Class/struct overview
- Function documentation with parameters and return values
- Complex logic explanations
- Usage examples where helpful
Follow Swift documentation standards
```

**Creating Guides**:
```
Create a [guide type] for [topic] that explains:
- [section 1]
- [section 2]
- [section 3]
Include code examples and best practices
Target audience: [audience description]
```

---

## Accessibility Prompts

### Improving Accessibility

**Adding Accessibility Support**:
```
Enhance accessibility for [ViewName] by:
- Adding labels for [UI elements]
- Implementing VoiceOver support for [interactions]
- Ensuring Dynamic Type support
- Testing with [accessibility features]
Verify WCAG [level] compliance
```

**Example**:
```
Enhance accessibility for DiceRollerView by:
- Adding labels for all dice buttons and result display
- Implementing VoiceOver support for roll animations and results
- Ensuring Dynamic Type support for all text
- Testing with VoiceOver and Reduce Motion enabled
Verify WCAG AA compliance
```

---

## Build & Deployment Prompts

### Configuration

**Setting Up Builds**:
```
Configure [build type] for:
- Target: [iOS version]
- Devices: [device types]
- Signing: [certificate info]
- Optimizations: [optimization settings]
- Build number: [version]
```

---

## Advanced Prompts

### Architectural Design

**Planning Features**:
```
Design the architecture for [feature name] that:
- Supports [requirements]
- Integrates with [existing systems]
- Follows [architectural pattern]
- Scales to [scale requirements]
- Handles [edge cases]
Provide:
- Component breakdown
- Data flow diagram (in text)
- File structure recommendation
- Key considerations
```

### Migration

**Updating Core Data Models**:
```
Create a Core Data migration from version [X] to [Y] that:
- Adds [new entities/attributes]
- Removes [deprecated items]
- Transforms [data changes]
- Preserves [existing data]
Implement [lightweight/heavyweight] migration
```

---

## Prompt Best Practices

### 1. Be Specific
❌ Poor: "Make the view better"
✅ Good: "Improve CharacterView layout by using a LazyVGrid for ability scores and adding padding between sections"

### 2. Provide Context
❌ Poor: "Fix the crash"
✅ Good: "Fix the crash in CharacterViewModel.save() that occurs when name is nil. Error: 'Fatal error: Unexpectedly found nil while unwrapping Optional value'"

### 3. Include Requirements
❌ Poor: "Add search"
✅ Good: "Add search functionality to CharacterListView that filters by name and class, updates in real-time as user types, and is case-insensitive"

### 4. Specify Constraints
❌ Poor: "Create an API client"
✅ Good: "Create an API client using async-await that works offline by falling back to cached data and targets iOS 17+"

### 5. Request Explanations
Add to any prompt: "Explain your approach and any key decisions made"

---

## Combining Prompts

You can combine multiple prompt types for complex tasks:

```
I need to implement a character spell list feature:

1. CORE DATA: Create a Spell entity with attributes: name, level, school, description, 
   and a relationship to Character

2. API: Create a service to fetch spells from D&D 5e API and save to Core Data

3. VIEWMODEL: Create SpellListViewModel that fetches character's spells, 
   implements search/filter by level and school

4. VIEW: Create SpellListView with:
   - Grouped list by spell level
   - Search bar
   - Filter picker for schools
   - Swipe actions to remove spells

5. TESTING: Add unit tests for SpellListViewModel and UI tests for the spell list flow

6. ACCESSIBILITY: Ensure all elements are VoiceOver compatible

Target iOS 17+, use SwiftUI and async-await
```

---

## Context-Specific Prompts

### For D&D Game App

**Character Features**:
```
Implement [D&D feature] that:
- Follows D&D 5e rules for [mechanic]
- Calculates [derived stats] from [base stats]
- Validates against [rule constraints]
- Displays [UI elements] in a [style] manner
```

**Dice Mechanics**:
```
Create a dice rolling system that:
- Supports [dice types]
- Implements [modifiers]
- Shows [animation/feedback]
- Tracks [history]
- Handles [advantage/disadvantage]
```

**Campaign Management**:
```
Build campaign management that:
- Tracks [campaign data]
- Manages [player relationships]
- Records [session notes/events]
- Supports [sharing/export]
```

---

## Quick Reference

### Common Tasks

| Task | Quick Prompt |
|------|--------------|
| New view | "Create a SwiftUI view called [Name] that displays [data] with [features]" |
| New entity | "Create a Core Data entity [Name] with attributes [list] and relationships [list]" |
| New ViewModel | "Create a ViewModel for [View] managing [state] with functions for [actions]" |
| Add tests | "Write tests for [Component] covering [scenarios]" |
| Fix bug | "Debug [issue] in [file]. Error: [message]. Steps: [reproduce]" |
| Refactor | "Refactor [file] by extracting [components] and improving [aspect]" |
| Add docs | "Add documentation to [file] explaining [what to document]" |

---

## Notes

- Always review generated code for correctness and security
- Test thoroughly, especially data persistence operations
- Consider edge cases and error scenarios
- Verify accessibility compliance
- Check performance with realistic data loads
- Follow your team's specific coding standards

---

## Template for Custom Prompts

```
ACTION: [What to do]
TARGET: [What file/component]
REQUIREMENTS:
- [Requirement 1]
- [Requirement 2]
CONSTRAINTS:
- [Constraint 1]
- [Constraint 2]
CONTEXT:
[Any relevant background]
EXPECTED OUTCOME:
[What success looks like]
```

Use this template when the predefined prompts don't quite fit your needs.
