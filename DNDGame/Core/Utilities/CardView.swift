//
//  CardView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

/// Reusable card container component
struct CardView<Content: View>: View {
    let content: Content
    var padding: CGFloat = Spacing.medium
    var backgroundColor: Color = ColorPalette.backgroundSecondary
    
    init(
        padding: CGFloat = Spacing.medium,
        backgroundColor: Color = ColorPalette.backgroundSecondary,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.backgroundColor = backgroundColor
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(backgroundColor)
            .cornerRadius(CornerRadius.large)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    VStack(spacing: Spacing.medium) {
        CardView {
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text("Character Name")
                    .typography(.title3)
                Text("Level 5 Fighter")
                    .typography(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        
        CardView(backgroundColor: ColorPalette.primaryLight) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("45/50 HP")
                    .typography(.bodyEmphasized)
            }
        }
    }
    .padding()
}
