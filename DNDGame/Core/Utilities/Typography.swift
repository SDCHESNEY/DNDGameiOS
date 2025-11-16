//
//  Typography.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

/// Design system typography definitions
enum Typography {
    // MARK: - Headlines
    case largeTitle
    case title1
    case title2
    case title3
    
    // MARK: - Body
    case body
    case bodyEmphasized
    case callout
    case caption
    case caption2
    
    // MARK: - Special
    case diceRoll
    case statValue
    
    var font: Font {
        switch self {
        case .largeTitle:
            return .system(.largeTitle, design: .rounded, weight: .bold)
        case .title1:
            return .system(.title, design: .rounded, weight: .bold)
        case .title2:
            return .system(.title2, design: .rounded, weight: .semibold)
        case .title3:
            return .system(.title3, design: .rounded, weight: .semibold)
        case .body:
            return .system(.body, design: .default)
        case .bodyEmphasized:
            return .system(.body, design: .default, weight: .semibold)
        case .callout:
            return .system(.callout, design: .default)
        case .caption:
            return .system(.caption, design: .default)
        case .caption2:
            return .system(.caption2, design: .default)
        case .diceRoll:
            return .system(size: 48, weight: .bold, design: .rounded)
        case .statValue:
            return .system(size: 32, weight: .bold, design: .monospaced)
        }
    }
}

extension View {
    /// Apply typography style to a view
    func typography(_ style: Typography) -> some View {
        self.font(style.font)
    }
}
