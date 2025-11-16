//
//  SessionView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

struct SessionView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "book.pages")
                    .font(.system(size: 72))
                    .foregroundStyle(.secondary)
                    .padding()
                
                Text("Game Sessions")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Start or continue your adventures")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
            }
            .navigationTitle("Session")
        }
    }
}

#Preview {
    SessionView()
}
