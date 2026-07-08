//
//  LightCard.swift
//  Casa
//

import SwiftUI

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
            title: isUnavailable ? "Unavailable" : title,
            size: size,
            action: action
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
            VStack {
                Image(systemName: icon)
                    .font(.largeTitle)
                    .foregroundStyle(color)
                Text(statusCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statusCaption: String {
        if isUnavailable { return "—" }
        return isOn ? "On" : "Off"
    }

    private var accessibilityLabel: String {
        if isUnavailable {
            return "\(title), unavailable"
        }
        return "\(title), \(isOn ? "on" : "off")"
    }
}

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
