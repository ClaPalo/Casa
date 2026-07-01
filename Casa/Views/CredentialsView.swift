//
//  CredentialsView.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

struct CredentialsView: View {
    @Environment(HAClient.self) private var haClient

    @State private var url: String = ""
    @State private var token: String = ""
    @State private var showError: Bool = false
    @State private var isConnecting: Bool = false
    @State private var showForgetConfirmation: Bool = false

    var body: some View {
        Form {
            Section("Home Assistant Instance") {
                TextField("HA Instance URL", text: $url)
                    .textContentType(.URL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .onChange(of: url, initial: false) { showError = false }
                
                SecureField("Long-lived Access Token", text: $token)
                    .onChange(of: token, initial: false) { showError = false }
            }
            
            if showError {
                Section {
                    Label("Could not connect. Check your URL and token.", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                }
            }
            
            Button {
                isConnecting = true
                showError = false
                Task {
                    let success = await haClient.login(url: url, token: token)
                    isConnecting = false
                    if !success {
                        showError = true
                    }
                }
            } label: {
                if isConnecting {
                    ProgressView()
                } else {
                    Text("Connect")
                }
            }
            .disabled(url.isEmpty || token.isEmpty || isConnecting)

            if haClient.isAuthenticated {
                Section {
                    Button("Forget Credentials", role: .destructive) {
                        showForgetConfirmation = true
                    }
                    .confirmationDialog(
                        "Are you sure you want to forget your credentials?",
                        isPresented: $showForgetConfirmation,
                        titleVisibility: .visible
                    ) {
                        Button("Forget Credentials", role: .destructive) {
                            haClient.logout()
                        }
                    }
                }
            }
        }
        .onAppear {
            url = KeychainHelper.read(for: "url") ?? ""
            token = KeychainHelper.read(for: "token") ?? ""
        }
    }
}

#Preview {
    CredentialsView()
        .environment(HAClient.preview)
}
