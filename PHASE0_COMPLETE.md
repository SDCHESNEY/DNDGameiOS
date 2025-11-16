# Phase 0 Implementation - File Addition Guide

## Completed Tasks

### ✅ Directory Structure Created
All required directories have been created according to Phase 0 specifications:
- `App/` - Application entry point and main navigation
- `Core/Models/` - Core Data models
- `Core/Services/` - Business logic services
- `Core/Repositories/` - Data access layer (ready for Phase 1)
- `Core/Utilities/` - Shared utilities and design system
- `Features/Session/` - Game session feature module
- `Features/Character/` - Character management feature module
- `Features/Dice/` - Dice rolling feature module
- `Features/Settings/` - Settings feature module
- `Resources/` - Assets, sounds, fonts
- `Tests/UnitTests/` - Unit test infrastructure
- `Tests/UITests/` - UI test infrastructure

### ✅ Files Created

#### App Layer
- ✅ `App/DNDGameApp.swift` - Main app with AppDelegate integration
- ✅ `App/AppDelegate.swift` - Lifecycle management
- ✅ `App/MainTabView.swift` - Root navigation with 4 tabs

#### Core Layer
- ✅ `Core/Services/Persistence.swift` - Updated with save() method
- ✅ `Core/Models/DNDGame.xcdatamodeld` - Moved to proper location
- ✅ `Core/Utilities/ColorPalette.swift` - Design system colors
- ✅ `Core/Utilities/Typography.swift` - Typography system
- ✅ `Core/Utilities/Spacing.swift` - Spacing and layout constants
- ✅ `Core/Utilities/PrimaryButton.swift` - Button components
- ✅ `Core/Utilities/CardView.swift` - Card container component

#### Feature Modules
- ✅ `Features/Session/SessionView.swift` - Placeholder session view
- ✅ `Features/Character/CharacterView.swift` - Placeholder character view
- ✅ `Features/Dice/DiceView.swift` - Placeholder dice view
- ✅ `Features/Settings/SettingsView.swift` - Settings view with sections

#### Test Infrastructure
- ✅ `Tests/UnitTests/BaseTestCase.swift` - Base test class with Core Data setup
- ✅ `Tests/UnitTests/PersistenceControllerTests.swift` - Persistence tests
- ✅ `Tests/UITests/BaseUITestCase.swift` - Base UI test class
- ✅ `Tests/UITests/MainTabViewUITests.swift` - Tab navigation tests

#### Documentation
- ✅ `docs/architecture.md` - Complete architecture documentation
- ✅ `docs/design-system.md` - Design system style guide

#### Configuration
- ✅ `.swiftlint.yml` - SwiftLint configuration
- ✅ `.github/workflows/ci.yml` - GitHub Actions CI/CD pipeline

### ⚠️ Manual Steps Required in Xcode

Since we cannot programmatically modify the Xcode project file safely, you need to add the new files to your Xcode project manually:

#### Step 1: Remove Old References
1. Open Xcode project
2. In the Project Navigator, delete these items (select "Remove Reference" only):
   - `DNDGameApp.swift` (old location)
   - `Persistence.swift` (old location)
   - `DNDGame.xcdatamodeld` (old location)
   - `Assets.xcassets` (old location)

#### Step 2: Add New Groups and Files
1. Right-click on the `DNDGame` group in Project Navigator
2. Select "Add Files to DNDGame..."
3. Navigate to `/Users/shawnchesney/XCodeProjects/DNDGame/DNDGame/`
4. Select the following folders (ensure "Create groups" is selected):
   - `App/` folder
   - `Core/` folder with all subfolders
   - `Features/` folder with all subfolders
   - `Resources/` folder
5. Click "Add"

#### Step 3: Add Test Files
1. Right-click on the `DNDGameTests` group
2. Select "Add Files to DNDGame..."
3. Navigate to and select `Tests/UnitTests/` folder contents
4. Ensure target membership includes `DNDGameTests`

5. Right-click on the `DNDGameUITests` group
6. Select "Add Files to DNDGame..."
7. Navigate to and select `Tests/UITests/` folder contents
8. Ensure target membership includes `DNDGameUITests`

#### Step 4: Update Build Settings
1. Select the project in Project Navigator
2. Select the DNDGame target
3. Go to "Build Settings"
4. Search for "Swift Language Version"
5. Ensure it's set to "Swift 6" or latest

#### Step 5: Update Info.plist (if needed)
- No changes required for Phase 0

#### Step 6: Verify Build
1. Select the DNDGame scheme
2. Choose iPhone 15 Pro simulator
3. Build the project (⌘B)
4. Fix any file reference issues if they appear

## Next Steps After Adding Files to Xcode

### Run the Application
```bash
# Open project
open DNDGame.xcodeproj

# Or build from command line
xcodebuild -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### Run Tests
```bash
# Unit tests
xcodebuild test \
  -project DNDGame.xcodeproj \
  -scheme DNDGame \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

### Run SwiftLint (once installed)
```bash
# Install SwiftLint via Homebrew
brew install swiftlint

# Run linting
swiftlint lint
```

### Add SwiftLint Build Phase
1. In Xcode, select the project
2. Select the DNDGame target
3. Go to "Build Phases"
4. Click "+" and select "New Run Script Phase"
5. Add this script:
```bash
if which swiftlint >/dev/null; then
  swiftlint
else
  echo "warning: SwiftLint not installed, download from https://github.com/realm/SwiftLint"
fi
```
6. Move this phase before "Compile Sources"

## Verification Checklist

After adding files to Xcode, verify:

- [ ] Project builds without errors (⌘B)
- [ ] No SwiftLint violations (if installed)
- [ ] App launches successfully in simulator
- [ ] All 4 tabs are visible and functional
- [ ] Can navigate between tabs
- [ ] Unit tests can be run (⌘U)
- [ ] UI tests can be run
- [ ] Preview canvas works for views

## Phase 0 Completion Criteria

### From Roadmap
- [ ] Project builds without warnings on Xcode 15+
- [ ] All unit tests pass with 100% success rate
- [ ] SwiftLint shows zero violations
- [ ] App launches on iOS 17 simulator
- [ ] Core Data stack initializes on first launch
- [ ] GitHub Actions successfully builds and tests
- [ ] Design system tokens are documented

### Current Status
✅ Project structure established
✅ All required files created
✅ Design system documented
✅ Architecture documented
✅ Test infrastructure in place
✅ CI/CD pipeline configured
⚠️ Manual Xcode file addition required
⏳ Build verification pending
⏳ Test execution pending

## Known Issues & Notes

1. **ContentView.swift**: The original ContentView.swift still exists but is no longer used. It can be safely deleted after adding the new structure to Xcode.

2. **Asset Catalog Colors**: Custom colors in ColorPalette.swift use fallback values. For production, add color assets to Resources/Assets.xcassets.

3. **Core Data Model**: The existing model has an `Item` entity that was for testing. This will be replaced in Phase 1 with proper game entities.

4. **Test Targets**: Existing test files (DNDGameTests.swift, DNDGameUITests.swift, DNDGameUITestsLaunchTests.swift) should be kept alongside new test files.

## Troubleshooting

### Issue: "Cannot find type in scope" errors
**Solution**: Ensure all files are added to the correct target membership.

### Issue: Assets not found
**Solution**: Verify Resources/Assets.xcassets is added to the target.

### Issue: Core Data model not found
**Solution**: Ensure Core/Models/DNDGame.xcdatamodeld is added to the target with model version included.

### Issue: Preview not working
**Solution**: Add `import SwiftUI` to all view files and ensure PersistenceController is accessible.

## Additional Resources

- Architecture Documentation: `docs/architecture.md`
- Design System Guide: `docs/design-system.md`
- Project Roadmap: `docs/roadmap.md`
- Feature Specifications: `docs/idea-ios.md`
