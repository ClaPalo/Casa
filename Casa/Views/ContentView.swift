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
    @State private var isEditing = false
    @State private var sectionToRename: DashboardSection?
    @State private var renameText = ""
    @State private var sectionToDelete: DashboardSection?
    @State private var showAddSectionAlert = false
    @State private var newSectionTitle = ""

    var body: some View {
        NavigationStack {
            TabView {
                Tab("Home", systemImage: "house.fill") {
                    HomeView(
                        isEditing: isEditing,
                        onAddCard: { sectionId in
                            addSectionId = sectionId
                            showAdd = true
                        },
                        onRenameSection: { section in
                            sectionToRename = section
                            renameText = section.title
                        },
                        onDeleteSection: { section in
                            sectionToDelete = section
                        }
                    )
                }
            }
            .task { await haClient.fetchEntities() }
            .alert(
                "Action Failed",
                isPresented: Binding(
                    get: { haClient.lastActionError != nil },
                    set: { if !$0 { haClient.lastActionError = nil } }
                )
            ) {
                Button("OK", role: .cancel) {
                    haClient.lastActionError = nil
                }
            } message: {
                Text(haClient.lastActionError ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(isEditing ? "Done" : "Edit") {
                        isEditing.toggle()
                    }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if isEditing {
                        Button {
                            newSectionTitle = ""
                            showAddSectionAlert = true
                        } label: {
                            Label("Add Section", systemImage: "rectangle.stack.badge.plus")
                        }
                    } else {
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
                    }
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
            .alert("Rename Section", isPresented: renameAlertPresented) {
                TextField("Title", text: $renameText)
                Button("Cancel", role: .cancel) {
                    sectionToRename = nil
                }
                Button("Save") {
                    if let section = sectionToRename {
                        let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            dashboardStore.renameSection(id: section.id, title: trimmed)
                        }
                    }
                    sectionToRename = nil
                }
            }
            .alert("Delete Section?", isPresented: deleteAlertPresented) {
                Button("Cancel", role: .cancel) {
                    sectionToDelete = nil
                }
                Button("Delete", role: .destructive) {
                    if let section = sectionToDelete {
                        dashboardStore.removeSection(id: section.id)
                    }
                    sectionToDelete = nil
                }
            } message: {
                if let section = sectionToDelete {
                    let count = section.cards.count
                    if count == 0 {
                        Text("Remove \"\(section.title)\"?")
                    } else {
                        Text("Remove \"\(section.title)\" and its \(count) card\(count == 1 ? "" : "s")?")
                    }
                }
            }
            .alert("Add Section", isPresented: $showAddSectionAlert) {
                TextField("Title", text: $newSectionTitle)
                Button("Cancel", role: .cancel) {}
                Button("Add") {
                    let trimmed = newSectionTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                    dashboardStore.addSection(title: trimmed.isEmpty ? "New Section" : trimmed)
                }
            }
        }
    }

    private var renameAlertPresented: Binding<Bool> {
        Binding(
            get: { sectionToRename != nil },
            set: { if !$0 { sectionToRename = nil } }
        )
    }

    private var deleteAlertPresented: Binding<Bool> {
        Binding(
            get: { sectionToDelete != nil },
            set: { if !$0 { sectionToDelete = nil } }
        )
    }
}

#Preview {
    ContentView()
        .environment(HAClient.preview)
        .environment(DashboardStore.preview)
}
