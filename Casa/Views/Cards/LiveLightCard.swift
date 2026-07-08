//
//  LiveLightCard.swift
//  Casa
//

import SwiftUI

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
        AccessoryCard(title: isUnavailable ? "Unavailable" : title, size: card.size) {
            guard !isUnavailable, !isToggling else { return }
            isToggling = true
            Task {
                await haClient.toggleLight(entityId: card.entityId)
                isToggling = false
            }
        } content: {
            lightContent
                .opacity(isUnavailable ? 0.35 : 1)
        }
        .disabled(isUnavailable || isToggling)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    @ViewBuilder
    private var lightContent: some View {
        let color: Color = isUnavailable ? .secondary : (isOn ? .yellow : .secondary)
        switch card.size {
        case .small:
            Image(systemName: isOn ? "lightbulb.fill" : "lightbulb")
                .font(.title2)
                .foregroundStyle(color)
        case .medium:
            Image(systemName: isOn ? "lightbulb.fill" : "lightbulb")
                .font(.largeTitle)
                .foregroundStyle(color)
        case .large:
            VStack {
                Image(systemName: isOn ? "lightbulb.fill" : "lightbulb")
                    .font(.largeTitle)
                    .foregroundStyle(color)
                Text(isUnavailable ? "—" : (isOn ? "On" : "Off"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var accessibilityLabel: String {
        if isUnavailable {
            return "\(title), unavailable"
        }
        return "\(title), \(isOn ? "on" : "off")"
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
