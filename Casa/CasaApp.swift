//
//  CasaApp.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

@main
struct CasaApp: App {
    @State private var isAuthenticated = false

    var body: some Scene {
        WindowGroup {
            if isAuthenticated {
                ContentView()
            } else {
                CredentialsView(onAuthenticated: {
                    isAuthenticated = true
                })
            }
        }
    }

    init() {
        let hasCredentials = KeychainHelper.read(for: "url") != nil
            && KeychainHelper.read(for: "token") != nil
        _isAuthenticated = State(initialValue: hasCredentials)
    }
}
