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
        HStack(spacing: 12) {
            Text(title)
                .font(.title2.bold())

            Spacer()

            if isEditing {
                if let onRename {
                    Button(action: onRename) {
                        Image(systemName: "pencil")
                    }
                    .accessibilityLabel("Rename \(title)")
                }
                if let onDelete {
                    Button(role: .destructive, action: onDelete) {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("Delete \(title)")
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
        SectionHeaderView(title: "Living Room", onAddCard: {})
        SectionHeaderView(title: "Kitchen", isEditing: true, onRename: {}, onDelete: {})
    }
    .padding()
}
