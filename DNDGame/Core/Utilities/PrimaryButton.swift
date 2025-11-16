//
//  PrimaryButton.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

/// Primary action button component
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true
    var isLoading: Bool = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                }
                Text(title)
                    .typography(.bodyEmphasized)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.medium)
            .background(isEnabled ? ColorPalette.accentGold : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(CornerRadius.medium)
        }
        .disabled(!isEnabled || isLoading)
    }
}

/// Secondary action button component
struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    var isEnabled: Bool = true
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .typography(.bodyEmphasized)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.medium)
                .background(Color.clear)
                .foregroundColor(ColorPalette.accentGold)
                .overlay(
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .stroke(ColorPalette.accentGold, lineWidth: 2)
                )
        }
        .disabled(!isEnabled)
    }
}

#Preview("Primary Button") {
    VStack(spacing: Spacing.medium) {
        PrimaryButton(title: "Start Adventure", action: {})
        PrimaryButton(title: "Loading", action: {}, isLoading: true)
        PrimaryButton(title: "Disabled", action: {}, isEnabled: false)
    }
    .padding()
}

#Preview("Secondary Button") {
    VStack(spacing: Spacing.medium) {
        SecondaryButton(title: "Cancel", action: {})
        SecondaryButton(title: "Disabled", action: {}, isEnabled: false)
    }
    .padding()
}
