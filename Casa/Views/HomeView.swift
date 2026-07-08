//
//  HomeView.swift
//  Casa
//

import SwiftUI

struct HomeView: View {
    @Environment(DashboardStore.self) private var dashboardStore
    var isEditing: Bool = false
    var onAddCard: ((UUID?) -> Void)?
    var onRenameSection: ((DashboardSection) -> Void)?
    var onDeleteSection: ((DashboardSection) -> Void)?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                if showEmptyOnboarding {
                    emptyDashboard
                } else {
                    ForEach(dashboardStore.dashboard.sections) { section in
                        sectionBlock(section)
                    }
                }
            }
            .padding()
        }
    }

    /// Full empty state only for a fresh dashboard (not while editing sections).
    private var showEmptyOnboarding: Bool {
        !isEditing
            && dashboardStore.dashboard.sections.count <= 1
            && dashboardStore.dashboard.sections.allSatisfy(\.cards.isEmpty)
    }

    private var emptyDashboard: some View {
        ContentUnavailableView {
            Label("No Accessories", systemImage: "lightbulb")
        } description: {
            Text("Add your first accessory with the + button.")
        }
        .frame(maxWidth: .infinity, minHeight: 280)
    }

    @ViewBuilder
    private func sectionBlock(_ section: DashboardSection) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: section.title,
                isEditing: isEditing,
                onRename: onRenameSection.map { handler in { handler(section) } },
                onDelete: onDeleteSection.map { handler in { handler(section) } },
                onAddCard: isEditing ? nil : { onAddCard?(section.id) }
            )

            if section.cards.isEmpty {
                Text("No cards in this section")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else {
                DashboardGrid(cards: section.cards) { card in
                    DashboardCardView(
                        card: card,
                        isEditing: isEditing,
                        onDelete: {
                            dashboardStore.removeCard(sectionId: section.id, cardId: card.id)
                        }
                    )
                }
            }
        }
    }
}

#Preview("Empty") {
    HomeView()
        .environment(DashboardStore.previewEmpty)
        .environment(HAClient.preview)
}

#Preview("With cards") {
    HomeView()
        .environment(DashboardStore.preview)
        .environment(HAClient.preview)
}

#Preview("Editing") {
    HomeView(isEditing: true)
        .environment(DashboardStore.preview)
        .environment(HAClient.preview)
}
