//
//  HomeAssistantAPI.swift
//  Casa
//

import Foundation

struct HomeAssistantAPI {
    static func connect(url: String, token: String) async -> Bool {
        guard let apiURL = URL(string: url.trimmingCharacters(in: .init(charactersIn: "/")) + "/api/") else {
            return false
        }

        var request = URLRequest(url: apiURL)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }
}