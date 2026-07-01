//
//  SettingsView.swift
//  Casa
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    CredentialsView()
                        .navigationTitle("Server Connection")
                } label: {
                    Label("Server Connection", systemImage: "server.rack")
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(HAClient.preview)
}