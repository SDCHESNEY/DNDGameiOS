//
//  CharacterView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

struct CharacterView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "person.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(.secondary)
                    .padding()
                
                Text("Characters")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Manage your adventurers")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
            }
            .navigationTitle("Character")
        }
    }
}

#Preview {
    CharacterView()
}
