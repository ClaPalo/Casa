//
//  CasaApp.swift
//  Casa
//
//  Created by Claudio Paloscia on 22/6/26.
//

import SwiftUI

@main
struct CasaApp: App {
    @State private var haClient = HAClient()
    @State private var dashboardStore = DashboardStore()

    var body: some Scene {
        WindowGroup {
            if haClient.isAuthenticated {
                ContentView()
            } else {
                CredentialsView()
            }
        }
        .environment(haClient)
        .environment(dashboardStore)
    }
}
