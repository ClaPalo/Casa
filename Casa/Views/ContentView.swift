//
//  ContentView.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(HAClient.self) private var haClient
    @State private var showSettings = false
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            TabView {
                Tab("Home", systemImage: "house.fill") {
                    HomeView()
                        
                }
            }
            .task { await haClient.fetchEntities() }
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showAdd = true
                        } label: {
                            Label("Add Accessory", systemImage: "lightbulb")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
                    Menu {
                        Button {
                            showSettings = true
                        } label: {
                            Label("Settings", systemImage: "gear")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
                }
            }
            .sheet(isPresented: $showAdd) {
                AddAccessoryView()
                    .environment(haClient)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
                    .environment(haClient)
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(HAClient.preview)
}
