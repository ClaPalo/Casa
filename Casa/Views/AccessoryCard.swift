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

    init(title: String, size: CardSize = .medium, action: @escaping () -> Void, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.size = size
        self.action = action
        self.content = content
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
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .frame(width: size.width)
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
}