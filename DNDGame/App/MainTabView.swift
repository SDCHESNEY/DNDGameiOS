//
//  MainTabView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI
import CoreData

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            SessionView()
                .tabItem {
                    Label("Session", systemImage: "book.pages")
                }
                .tag(0)
            
            CharacterView()
                .tabItem {
                    Label("Character", systemImage: "person.fill")
                }
                .tag(1)
            
            DiceView()
                .tabItem {
                    Label("Dice", systemImage: "die.face.5")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(3)
        }
    }
}

#Preview {
    MainTabView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
