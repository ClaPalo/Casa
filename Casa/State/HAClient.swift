//
//  HAClient.swift
//  Casa
//

import Foundation

@Observable
class HAClient {
    var isAuthenticated = false

    init() {
        isAuthenticated = KeychainHelper.read(for: "url") != nil
            && KeychainHelper.read(for: "token") != nil
    }

    func login(url: String, token: String) async -> Bool {
        let success = await HomeAssistantAPI.connect(url: url, token: token)
        if success {
            KeychainHelper.save(url, for: "url")
            KeychainHelper.save(token, for: "token")
            isAuthenticated = true
        }
        return success
    }

    func logout() {
        KeychainHelper.delete(for: "url")
        KeychainHelper.delete(for: "token")
        isAuthenticated = false
    }
}