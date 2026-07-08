//
//  CardKind.swift
//  Casa
//

import SwiftUI

enum CardKind: String, Codable, CaseIterable, Identifiable {
    case light

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: "Light"
        }
    }

    var icon: String {
        switch self {
        case .light: "lightbulb.fill"
        }
    }

    var supportedSizes: [CardSize] {
        switch self {
        case .light: [.small, .medium]
        }
    }

    /// HA domains allowed when picking an entity. `nil` means any domain.
    var allowedEntityDomains: [String]? {
        switch self {
        case .light: ["light"]
        }
    }

    @ViewBuilder
    func cardView(size: CardSize, action: @escaping () -> Void) -> some View {
        switch self {
        case .light:
            LightCard(size: size, action: action)
        }
    }

    @ViewBuilder
    func entitySheet(
        size: CardSize,
        onDone: @escaping () -> Void,
        onAdd: @escaping (String) -> Void = { _ in }
    ) -> some View {
        switch self {
        case .light:
            LightEntitySheet(size: size, onDone: onDone, onAdd: onAdd)
        }
    }
}
