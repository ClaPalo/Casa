//
//  CardDomain.swift
//  Casa
//

import SwiftUI

enum CardDomain: String, Identifiable, CaseIterable {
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

    @ViewBuilder
    func cardView(size: CardSize, action: @escaping () -> Void) -> some View {
        switch self {
        case .light:
            LightCard(size: size, action: action)
        }
    }

    @ViewBuilder
    func entitySheet(size: CardSize, onDone: @escaping () -> Void) -> some View {
        switch self {
        case .light:
            LightEntitySheet(size: size, onDone: onDone)
        }
    }
}