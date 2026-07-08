//
//  SectionHeaderView.swift
//  Casa
//

import SwiftUI

struct SectionHeaderView: View {
    let title: String
    var isEditing: Bool = false
    var onRename: (() -> Void)?
    var onDelete: (() -> Void)?
    var onAddCard: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(.title2.bold())

            Spacer()

            if isEditing {
                if let onRename {
                    Button("Rename", action: onRename)
                        .font(.subheadline)
                }
                if let onDelete {
                    Button("Delete", role: .destructive, action: onDelete)
                        .font(.subheadline)
                }
            } else if let onAddCard {
                Button(action: onAddCard) {
                    Image(systemName: "plus.circle")
                }
                .accessibilityLabel("Add card to \(title)")
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        SectionHeaderView(title: "Living Room")
        SectionHeaderView(title: "Kitchen", isEditing: true, onRename: {}, onDelete: {})
    }
    .padding()
}
