//
//  SettingsView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Text("Theme settings coming soon")
                        .foregroundStyle(.secondary)
                }
                
                Section("Gameplay") {
                    Text("Game options coming soon")
                        .foregroundStyle(.secondary)
                }
                
                Section("AI Dungeon Master") {
                    Text("AI configuration coming soon")
                        .foregroundStyle(.secondary)
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
