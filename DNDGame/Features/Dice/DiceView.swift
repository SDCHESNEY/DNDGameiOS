//
//  DiceView.swift
//  DNDGame
//
//  Created by Shawn Chesney on 11/16/25.
//

import SwiftUI

struct DiceView: View {
    var body: some View {
        NavigationStack {
            VStack {
                Image(systemName: "die.face.5")
                    .font(.system(size: 72))
                    .foregroundStyle(.secondary)
                    .padding()
                
                Text("Dice Roller")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Roll the bones")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding()
            }
            .navigationTitle("Dice")
        }
    }
}

#Preview {
    DiceView()
}
