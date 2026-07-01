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
    @State private var selectedDomain: CardDomain?

    var body: some View {
        NavigationStack {
            List(CardDomain.allCases) { domain in
                Button {
                    selectedDomain = domain
                } label: {
                    Label(domain.title, systemImage: domain.icon)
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
            .sheet(item: $selectedDomain) { domain in
                CardSizePickerSheet(domain: domain) {
                    selectedDomain = nil
                }
                .environment(haClient)
            }
        }
    }
}

private struct CardSizePickerSheet: View {
    let domain: CardDomain
    let onDone: () -> Void
    @Environment(HAClient.self) private var haClient
    @State private var selectedSize: CardSize?

    var body: some View {
        NavigationStack {
            TabView {
                ForEach(domain.supportedSizes) { size in
                    domain.cardView(size: size) {
                        selectedSize = size
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle(domain.title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                }
            }
            .sheet(item: $selectedSize) { size in
                domain.entitySheet(size: size) {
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
