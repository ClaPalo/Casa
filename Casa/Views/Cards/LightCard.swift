//
//  LightCard.swift
//  Casa
//

import SwiftUI

// MARK: - Presentation

/// Shared light card chrome. Used by the add-flow catalog and by live dashboard cards.
struct LightCard: View {
    let size: CardSize
    let title: String
    let isOn: Bool
    var isUnavailable: Bool = false
    var action: () -> Void = {}

    /// Catalog / size-preview convenience — fixed sample appearance.
    init(size: CardSize, action: @escaping () -> Void = {}) {
        self.size = size
        self.title = "Light"
        self.isOn = true
        self.isUnavailable = false
        self.action = action
    }

    /// Fully specified presentation (live cards, custom previews).
    init(
        size: CardSize,
        title: String,
        isOn: Bool,
        isUnavailable: Bool = false,
        action: @escaping () -> Void = {}
    ) {
        self.size = size
        self.title = title
        self.isOn = isOn
        self.isUnavailable = isUnavailable
        self.action = action
    }

    var body: some View {
        AccessoryCard(
            title: title,
            size: size,
            action: action,
            showTitle: true,
        ) {
            lightContent
                .opacity(isUnavailable ? 0.35 : 1)
        }
        .disabled(isUnavailable)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(isOn && !isUnavailable ? .isSelected : [])
    }

    @ViewBuilder
    private var lightContent: some View {
        let color: Color = isUnavailable ? .secondary : (isOn ? .yellow : .secondary)
        let icon = isOn && !isUnavailable ? "lightbulb.fill" : "lightbulb"

        switch size {
        case .small:
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
        case .medium:
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(color)
        case .large:
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(color)
        }
    }

    private var accessibilityLabel: String {
        if isUnavailable {
            return "\(title), unavailable"
        }
        return "\(title), \(isOn ? "on" : "off")"
    }
}

// MARK: - Live binding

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

// MARK: - Entity picker

struct LightEntitySheet: View {
    let size: CardSize
    let onDone: () -> Void
    var onAdd: (String) -> Void = { _ in }
    @Environment(HAClient.self) private var haClient

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LightCard(size: size, action: {})
                        .allowsHitTesting(false)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }

                Section {
                    ForEach(haClient.entitiesByDomain[CardKind.light.rawValue] ?? []) { entity in
                        Button {
                            onAdd(entity.entityId)
                        } label: {
                            HStack {
                                Text(entity.friendlyName)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(entity.state)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Light")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                }
            }
        }
        .presentationDetents([.large, .medium])
    }
}

// MARK: - Previews

#Preview("Catalog") {
    HStack {
        LightCard(size: .small) {}
        LightCard(size: .medium) {}
        LightCard(size: .large) {}
    }
    .padding()
}

#Preview("States") {
    HStack {
        LightCard(size: .medium, title: "On", isOn: true)
        LightCard(size: .medium, title: "Off", isOn: false)
        LightCard(size: .medium, title: "Missing", isOn: false, isUnavailable: true)
    }
    .padding()
}

#Preview("Live") {
    HStack {
        LiveLightCard(card: DashboardCard(kind: .light, size: .small, entityId: "light.living_room"))
        LiveLightCard(card: DashboardCard(kind: .light, size: .medium, entityId: "light.bedroom"))
        LiveLightCard(card: DashboardCard(kind: .light, size: .medium, entityId: "light.unavailable"))
    }
    .padding()
    .environment(HAClient.preview)
}
