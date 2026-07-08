//
//  ContentView.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(HAClient.self) private var haClient
    @Environment(DashboardStore.self) private var dashboardStore
    @State private var showSettings = false
    @State private var showAdd = false
    @State private var addSectionId: UUID?

    var body: some View {
        NavigationStack {
            TabView {
                Tab("Home", systemImage: "house.fill") {
                    HomeView(onAddCard: { sectionId in
                        addSectionId = sectionId
                        showAdd = true
                    })
                }
            }
            .task { await haClient.fetchEntities() }
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            addSectionId = nil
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
            .sheet(isPresented: $showAdd, onDismiss: { addSectionId = nil }) {
                AddAccessoryView(preselectedSectionId: addSectionId)
                    .environment(haClient)
                    .environment(dashboardStore)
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
        .environment(DashboardStore.preview)
}
