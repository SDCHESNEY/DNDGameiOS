# Design System Documentation

## Overview

The DNDGame design system provides a consistent visual language and reusable components for the iOS application. This document outlines the design tokens, components, and usage guidelines.

## Color Palette

### Primary Colors
- **Primary Dark**: Deep purple for headers and emphasis
- **Primary Medium**: Mid-tone purple for secondary elements
- **Primary Light**: Light purple for backgrounds and subtle accents

### Accent Colors
- **Accent Gold**: Primary action color, buttons, and highlights
- **Accent Red**: Damage, danger, and critical alerts
- **Accent Green**: Healing, success states
- **Accent Blue**: Magic, information states

### UI Colors
- **Background Primary**: Main app background (adapts to light/dark mode)
- **Background Secondary**: Card and elevated surfaces
- **Text Primary**: Main text color
- **Text Secondary**: Supporting text, captions

### Semantic Colors
- **Success**: Green for positive actions and confirmations
- **Warning**: Orange for caution states
- **Error**: Red for errors and critical issues
- **Info**: Blue for informational messages

## Typography

### Scale
- **Large Title**: Bold, rounded, 34pt - Main headlines
- **Title 1**: Bold, rounded, 28pt - Section headers
- **Title 2**: Semibold, rounded, 22pt - Subsection headers
- **Title 3**: Semibold, rounded, 20pt - Card headers
- **Body**: Regular, default, 17pt - Main content
- **Body Emphasized**: Semibold, default, 17pt - Important content
- **Callout**: Regular, default, 16pt - Secondary content
- **Caption**: Regular, default, 12pt - Small labels
- **Caption 2**: Regular, default, 11pt - Tiny labels

### Special Styles
- **Dice Roll**: Bold, rounded, 48pt - Dice result display
- **Stat Value**: Bold, monospaced, 32pt - Character statistics

### Usage
```swift
Text("Hello World")
    .typography(.title1)
```

## Spacing

### Scale
- **XX-Small**: 4pt - Tight spacing
- **X-Small**: 8pt - Compact spacing
- **Small**: 12pt - Default spacing between related elements
- **Medium**: 16pt - Standard spacing between components
- **Large**: 24pt - Section spacing
- **X-Large**: 32pt - Major section spacing
- **XX-Large**: 48pt - Screen-level spacing

### Usage
```swift
VStack(spacing: Spacing.medium) {
    // Content
}
.padding(Spacing.large)
```

## Corner Radius

### Scale
- **Small**: 4pt - Subtle rounding
- **Medium**: 8pt - Standard buttons and cards
- **Large**: 12pt - Prominent cards
- **X-Large**: 16pt - Hero elements
- **Circular**: 50% - Circular elements (avatars, badges)

## Icon Sizes

### Scale
- **Small**: 16pt - Inline icons
- **Medium**: 24pt - Standard icons
- **Large**: 32pt - Prominent icons
- **X-Large**: 48pt - Hero icons

## Components

### Buttons

#### Primary Button
Primary action buttons with gold accent color and full-width layout.

```swift
PrimaryButton(title: "Start Adventure") {
    // Action
}
```

Features:
- Loading state support
- Disabled state styling
- Haptic feedback (future)

#### Secondary Button
Secondary actions with outline style.

```swift
SecondaryButton(title: "Cancel") {
    // Action
}
```

### Cards

Container component for grouped content with elevation and rounded corners.

```swift
CardView {
    VStack {
        Text("Title")
        Text("Content")
    }
}
```

Customization:
- Custom padding
- Custom background color
- Shadow effect

## Accessibility

### Requirements
- Support Dynamic Type scaling
- Minimum touch target: 44x44pt
- VoiceOver labels for all interactive elements
- Sufficient color contrast ratios (WCAG AA)
- High contrast mode support

### Best Practices
- Use semantic colors that adapt to system settings
- Provide text alternatives for icons
- Test with VoiceOver enabled
- Support Reduce Motion preferences

## Dark Mode

All colors automatically adapt to light and dark modes using iOS system colors where appropriate. Custom colors should be defined in Assets.xcassets with both light and dark variants.

## Implementation Notes

- All design tokens are defined in `Core/Utilities/`
- Color definitions fall back to system colors when custom assets are unavailable
- Typography uses SF Symbols and system fonts for consistency
- Components follow SwiftUI best practices and modifier patterns

## Future Enhancements

- [ ] Haptic feedback patterns
- [ ] Animation constants and transitions
- [ ] Sound effect library
- [ ] Custom fonts for thematic elements
- [ ] Component showcase app/view
