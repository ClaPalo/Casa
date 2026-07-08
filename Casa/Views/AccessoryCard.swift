//
//  AccessoryCard.swift
//  Casa
//

import SwiftUI

struct AccessoryCard<Content: View>: View {
    let title: String
    let size: CardSize
    let action: () -> Void
    @ViewBuilder let content: () -> Content
    let showTitle: Bool

    init(title: String, size: CardSize = .medium, action: @escaping () -> Void, showTitle: Bool = true, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.size = size
        self.action = action
        self.content = content
        self.showTitle = showTitle
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.secondary.opacity(0.2))
                    .frame(width: size.width, height: size.height)
                    .overlay {
                        content()
                    }
                if showTitle {
                    Text(title)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(width: size.width)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AccessoryCard(title: "Light", action: {}) {
        Image(systemName: "lightbulb.fill")
            .font(.largeTitle)
            .foregroundStyle(.yellow)
    }
    AccessoryCard(title: "Light", action: {}, showTitle: false) {
        Image(systemName: "lightbulb.fill")
            .font(.largeTitle)
            .foregroundStyle(.yellow)
    }
}
