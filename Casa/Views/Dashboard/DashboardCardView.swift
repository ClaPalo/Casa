//
//  DashboardCardView.swift
//  Casa
//

import SwiftUI

/// Renders a dashboard card by kind. Phase 2 uses catalog-style previews;
/// Phase 5 swaps lights to live controls.
struct DashboardCardView: View {
    let card: DashboardCard
    var isEditing: Bool = false
    var onDelete: (() -> Void)?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            cardContent

            if isEditing, let onDelete {
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "minus.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .red)
                        .font(.title3)
                }
                .offset(x: 6, y: -6)
            }
        }
    }

    @ViewBuilder
    private var cardContent: some View {
        switch card.kind {
        case .light:
            // Phase 2: static preview; Phase 5: LiveLightCard
            LightCard(size: card.size, action: {})
        }
    }
}

#Preview {
    HStack {
        DashboardCardView(card: DashboardCard(kind: .light, size: .small, entityId: "light.a"))
        DashboardCardView(card: DashboardCard(kind: .light, size: .medium, entityId: "light.b"), isEditing: true, onDelete: {})
    }
    .padding()
}
