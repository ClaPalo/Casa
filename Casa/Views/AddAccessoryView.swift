//
//  AddAccessoryView.swift
//  Casa
//
//  Created by Claudio Paloscia on 1/7/26.
//

import SwiftUI

struct AddAccessoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HAClient.self) private var haClient
    @Environment(DashboardStore.self) private var dashboardStore

    /// When set, cards are added to this section and the section picker is hidden.
    var preselectedSectionId: UUID? = nil

    @State private var selectedKind: CardKind?
    @State private var targetSectionId: UUID?

    var body: some View {
        NavigationStack {
            List {
                if needsSectionPicker {
                    Section("Section") {
                        Picker("Add to", selection: sectionBinding) {
                            ForEach(dashboardStore.dashboard.sections) { section in
                                Text(section.title).tag(Optional(section.id))
                            }
                        }
                    }
                }

                Section("Card Type") {
                    ForEach(CardKind.allCases) { kind in
                        Button {
                            selectedKind = kind
                        } label: {
                            Label(kind.title, systemImage: kind.icon)
                        }
                    }
                }
            }
            .navigationTitle("Add Card")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $selectedKind) { kind in
                CardSizePickerSheet(kind: kind, sectionId: resolvedSectionId) {
                    selectedKind = nil
                } onCardAdded: {
                    dismiss()
                }
                .environment(haClient)
                .environment(dashboardStore)
            }
            .onAppear {
                if targetSectionId == nil {
                    targetSectionId = preselectedSectionId
                        ?? dashboardStore.dashboard.sections.first?.id
                }
            }
        }
    }

    private var needsSectionPicker: Bool {
        preselectedSectionId == nil && dashboardStore.dashboard.sections.count > 1
    }

    private var resolvedSectionId: UUID? {
        preselectedSectionId ?? targetSectionId ?? dashboardStore.dashboard.sections.first?.id
    }

    private var sectionBinding: Binding<UUID?> {
        Binding(
            get: { targetSectionId ?? dashboardStore.dashboard.sections.first?.id },
            set: { targetSectionId = $0 }
        )
    }
}

private struct CardSizePickerSheet: View {
    let kind: CardKind
    let sectionId: UUID?
    let onDone: () -> Void
    let onCardAdded: () -> Void

    @Environment(HAClient.self) private var haClient
    @Environment(DashboardStore.self) private var dashboardStore
    @State private var selectedSize: CardSize?

    var body: some View {
        NavigationStack {
            TabView {
                ForEach(kind.supportedSizes) { size in
                    kind.cardView(size: size) {
                        selectedSize = size
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle(kind.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                }
            }
            .sheet(item: $selectedSize) { size in
                kind.entitySheet(size: size, onDone: { selectedSize = nil }) { entityId in
                    guard let sectionId else { return }
                    dashboardStore.addCard(
                        sectionId: sectionId,
                        kind: kind,
                        size: size,
                        entityId: entityId
                    )
                    selectedSize = nil
                    onDone()
                    onCardAdded()
                }
                .environment(haClient)
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    AddAccessoryView()
        .environment(HAClient.preview)
        .environment(DashboardStore.preview)
}
