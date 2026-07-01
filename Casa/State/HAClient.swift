//
//  HAClient.swift
//  Casa
//

import Foundation

@Observable
class HAClient {
    var isAuthenticated = false
    var entities: [HAEntity] = [] {
        didSet {
            entitiesByDomain = Dictionary(grouping: entities, by: \.domain)
        }
    }
    var isLoading = false
    private(set) var entitiesByDomain: [String: [HAEntity]] = [:]

    init() {
        isAuthenticated = KeychainHelper.read(for: "url") != nil
            && KeychainHelper.read(for: "token") != nil
    }

    func fetchEntities() async {
        guard let url = KeychainHelper.read(for: "url"),
              let token = KeychainHelper.read(for: "token") else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            entities = try await HomeAssistantAPI.fetchStates(url: url, token: token)
        } catch {
            print("Failed to fetch entities: \(error)")
        }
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

    static var preview: HAClient {
        let client = HAClient()
        client.isAuthenticated = true
        client.entities = [
            HAEntity(
                entityId: "light.living_room",
                state: "on",
                attributes: ["friendly_name": AnyCodable("Living Room"), "brightness": AnyCodable(255)],
                lastChanged: "2026-07-01T10:00:00+00:00",
                lastUpdated: "2026-07-01T10:00:00+00:00"
            ),
            HAEntity(
                entityId: "light.bedroom",
                state: "off",
                attributes: ["friendly_name": AnyCodable("Bedroom")],
                lastChanged: "2026-07-01T10:00:00+00:00",
                lastUpdated: "2026-07-01T10:00:00+00:00"
            ),
            HAEntity(
                entityId: "light.kitchen",
                state: "on",
                attributes: ["friendly_name": AnyCodable("Kitchen"), "brightness": AnyCodable(180)],
                lastChanged: "2026-07-01T10:00:00+00:00",
                lastUpdated: "2026-07-01T10:00:00+00:00"
            ),
        ]
        return client
    }
}