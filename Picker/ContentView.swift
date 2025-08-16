//
//  ContentView.swift
//  Picker
//
//  Created by Pranav Talwar on 8/16/25.
//

import SwiftUI

struct ContentView: View {
    // Generate a random background color on each app launch
    private let backgroundColor = Color(
        red: Double.random(in: 0.3...0.8),
        green: Double.random(in: 0.3...0.8),
        blue: Double.random(in: 0.3...0.8)
    )
    
    var body: some View {
        VStack {
            Spacer()
            
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.white)
            
            Spacer()
            
            Text("Welcome to picker")
                .foregroundColor(.white)
                .font(.title2)
                .fontWeight(.medium)
                .padding(.bottom, 50)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundColor)
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
