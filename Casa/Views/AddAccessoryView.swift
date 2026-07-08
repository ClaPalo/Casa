//
//  AddAccessoryView.swift
//  Casa
//
//  Created by Claudio Paloscia on 1/7/26.
//

import SwiftUI

struct AddAccessoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HAClient.self) private var haClient
    @State private var selectedKind: CardKind?

    var body: some View {
        NavigationStack {
            List(CardKind.allCases) { kind in
                Button {
                    selectedKind = kind
                } label: {
                    Label(kind.title, systemImage: kind.icon)
                }
            }
            .navigationTitle("Add Card")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(item: $selectedKind) { kind in
                CardSizePickerSheet(kind: kind) {
                    selectedKind = nil
                }
                .environment(haClient)
            }
        }
    }
}

private struct CardSizePickerSheet: View {
    let kind: CardKind
    let onDone: () -> Void
    @Environment(HAClient.self) private var haClient
    @State private var selectedSize: CardSize?

    var body: some View {
        NavigationStack {
            TabView {
                ForEach(kind.supportedSizes) { size in
                    kind.cardView(size: size) {
                        selectedSize = size
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle(kind.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                }
            }
            .sheet(item: $selectedSize) { size in
                kind.entitySheet(size: size) {
                    selectedSize = nil
                }
                .environment(haClient)
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    AddAccessoryView()
        .environment(HAClient.preview)
}
