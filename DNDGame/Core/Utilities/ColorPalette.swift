//
//  ColorPalette.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

/// Design system color palette
enum ColorPalette {
    // MARK: - Primary Colors
    static let primaryDark = Color("PrimaryDark", bundle: nil)
    static let primaryMedium = Color("PrimaryMedium", bundle: nil)
    static let primaryLight = Color("PrimaryLight", bundle: nil)
    
    // MARK: - Accent Colors
    static let accentGold = Color("AccentGold", bundle: nil)
    static let accentRed = Color("AccentRed", bundle: nil)
    static let accentGreen = Color("AccentGreen", bundle: nil)
    static let accentBlue = Color("AccentBlue", bundle: nil)
    
    // MARK: - UI Colors
    static let backgroundPrimary = Color("BackgroundPrimary", bundle: nil)
    static let backgroundSecondary = Color("BackgroundSecondary", bundle: nil)
    static let textPrimary = Color("TextPrimary", bundle: nil)
    static let textSecondary = Color("TextSecondary", bundle: nil)
    
    // MARK: - Semantic Colors
    static let success = Color.green
    static let warning = Color.orange
    static let error = Color.red
    static let info = Color.blue
}

// MARK: - Fallback colors using system defaults
extension Color {
    init(_ name: String, bundle: Bundle?) {
        if let color = UIColor(named: name) {
            self.init(uiColor: color)
        } else {
            // Fallback to system colors for now
            switch name {
            case "PrimaryDark": self = Color(red: 0.2, green: 0.1, blue: 0.3)
            case "PrimaryMedium": self = Color(red: 0.4, green: 0.3, blue: 0.5)
            case "PrimaryLight": self = Color(red: 0.6, green: 0.5, blue: 0.7)
            case "AccentGold": self = Color(red: 0.8, green: 0.7, blue: 0.3)
            case "AccentRed": self = Color.red
            case "AccentGreen": self = Color.green
            case "AccentBlue": self = Color.blue
            case "BackgroundPrimary": self = Color(uiColor: .systemBackground)
            case "BackgroundSecondary": self = Color(uiColor: .secondarySystemBackground)
            case "TextPrimary": self = Color(uiColor: .label)
            case "TextSecondary": self = Color(uiColor: .secondaryLabel)
            default: self = Color.primary
            }
        }
    }
}
