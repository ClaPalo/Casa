//
//  ContentView.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "house")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("You're connected!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
