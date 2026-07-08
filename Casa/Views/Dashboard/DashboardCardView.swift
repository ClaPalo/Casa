//
//  DashboardCardView.swift
//  Casa
//

import SwiftUI

/// Renders a dashboard card by kind.
struct DashboardCardView: View {
    let card: DashboardCard
    var isEditing: Bool = false
    var onDelete: (() -> Void)?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            cardContent
                .allowsHitTesting(!isEditing)

            if isEditing, let onDelete {
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "minus.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .red)
                        .font(.title3)
                }
                .offset(x: 6, y: -6)
                .accessibilityLabel("Remove card")
            }
        }
    }

    @ViewBuilder
    private var cardContent: some View {
        switch card.kind {
        case .light:
            LiveLightCard(card: card)
        }
    }
}

#Preview {
    HStack {
        DashboardCardView(card: DashboardCard(kind: .light, size: .small, entityId: "light.living_room"))
        DashboardCardView(
            card: DashboardCard(kind: .light, size: .medium, entityId: "light.bedroom"),
            isEditing: true,
            onDelete: {}
        )
    }
    .padding()
    .environment(HAClient.preview)
}
