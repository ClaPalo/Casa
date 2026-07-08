//
//  DashboardGrid.swift
//  Casa
//

import SwiftUI

/// Flow layout that places cards left-to-right, wrapping when the next
/// card's column span does not fit the remaining row width.
struct DashboardFlowLayout: Layout {
    var unit: CGFloat = 80
    var spacing: CGFloat = 12

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? unit
        let result = arrange(subviews: subviews, in: width)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(subviews: subviews, in: bounds.width)
        for (index, frame) in result.frames.enumerated() {
            let origin = CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY)
            subviews[index].place(
                at: origin,
                proposal: ProposedViewSize(width: frame.width, height: frame.height)
            )
        }
    }

    private struct Arrangement {
        var frames: [CGRect]
        var size: CGSize
    }

    private func arrange(subviews: Subviews, in containerWidth: CGFloat) -> Arrangement {
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            // First pass: ideal width (card chrome width). Second: height with that
            // width so multi-line titles wrap instead of staying single-line.
            let ideal = subview.sizeThatFits(.unspecified)
            let width = min(ideal.width, containerWidth)
            let size = subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
            let needed = size.width

            if x > 0 && x + needed > containerWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            rowHeight = max(rowHeight, size.height)
            x += needed + spacing
            maxX = max(maxX, x - spacing)
        }

        let height = frames.isEmpty ? 0 : y + rowHeight
        return Arrangement(
            frames: frames,
            size: CGSize(width: max(containerWidth, maxX), height: height)
        )
    }
}

struct DashboardGrid<Content: View>: View {
    let cards: [DashboardCard]
    @ViewBuilder let content: (DashboardCard) -> Content

    var body: some View {
        DashboardFlowLayout(unit: 80, spacing: 12) {
            ForEach(cards) { card in
                content(card)
                    // Width fixed to card size; height grows with multi-line titles.
                    .frame(width: card.size.width, alignment: .top)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    DashboardGrid(cards: [
        DashboardCard(kind: .light, size: .small, entityId: "light.a"),
        DashboardCard(kind: .light, size: .medium, entityId: "light.b"),
        DashboardCard(kind: .light, size: .small, entityId: "light.c"),
        DashboardCard(kind: .light, size: .large, entityId: "light.d"),
    ]) { card in
        LightCard(size: card.size, action: {})
    }
    .padding()
}
