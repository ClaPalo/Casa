//
//  LightCard.swift
//  Casa
//

import SwiftUI

struct LightCard: View {
    let size: CardSize
    let action: () -> Void

    var body: some View {
        AccessoryCard(title: "Light", size: size, action: action) {
            switch size {
            case .small:
                Image(systemName: "lightbulb.fill")
                    .font(.title2)
                    .foregroundStyle(.yellow)
            case .medium:
                Image(systemName: "lightbulb.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.yellow)
            case .large:
                VStack {
                    Image(systemName: "lightbulb.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.yellow)
                    Text("Light")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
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

#Preview {
    VStack {
        HStack {
            LightCard(size: .small) {}
            LightCard(size: .medium) {}
        }
        LightEntitySheet(size: .medium, onDone: {}).environment(HAClient.preview)
    }
}
