//
//  LiveLightCard.swift
//  Casa
//

import SwiftUI

/// Binds a dashboard light card to live HA state and toggle actions.
/// Presentation is delegated entirely to `LightCard`.
struct LiveLightCard: View {
    let card: DashboardCard
    @Environment(HAClient.self) private var haClient
    @State private var isToggling = false

    private var entity: HAEntity? {
        haClient.entity(id: card.entityId)
    }

    private var isUnavailable: Bool {
        entity == nil
    }

    private var isOn: Bool {
        entity?.isOn ?? false
    }

    private var title: String {
        entity?.friendlyName ?? card.entityId
    }

    var body: some View {
        LightCard(
            size: card.size,
            title: title,
            isOn: isOn,
            isUnavailable: isUnavailable
        ) {
            guard !isUnavailable, !isToggling else { return }
            isToggling = true
            Task {
                await haClient.toggleLight(entityId: card.entityId)
                isToggling = false
            }
        }
        .disabled(isToggling)
    }
}

#Preview {
    HStack {
        LiveLightCard(card: DashboardCard(kind: .light, size: .small, entityId: "light.living_room"))
        LiveLightCard(card: DashboardCard(kind: .light, size: .medium, entityId: "light.bedroom"))
        LiveLightCard(card: DashboardCard(kind: .light, size: .medium, entityId: "light.missing"))
    }
    .padding()
    .environment(HAClient.preview)
}
