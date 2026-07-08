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
            entitiesById = Dictionary(uniqueKeysWithValues: entities.map { ($0.entityId, $0) })
        }
    }
    var isLoading = false
    /// User-visible message for the last failed action (e.g. toggle).
    var lastActionError: String?
    private(set) var entitiesByDomain: [String: [HAEntity]] = [:]
    private(set) var entitiesById: [String: HAEntity] = [:]

    init() {
        isAuthenticated = KeychainHelper.read(for: "url") != nil
            && KeychainHelper.read(for: "token") != nil
    }

    func entity(id: String) -> HAEntity? {
        entitiesById[id]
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

    // MARK: - Services

    func callService(domain: String, service: String, entityId: String) async throws {
        guard let url = KeychainHelper.read(for: "url"),
              let token = KeychainHelper.read(for: "token") else {
            throw URLError(.userAuthenticationRequired)
        }
        try await HomeAssistantAPI.callService(
            url: url,
            token: token,
            domain: domain,
            service: service,
            data: ["entity_id": AnyCodable(entityId)]
        )
    }

    func toggleLight(entityId: String) async {
        let previous = entity(id: entityId)?.state
        let next = (previous == "on") ? "off" : "on"
        applyOptimisticState(entityId: entityId, state: next)
        lastActionError = nil

        do {
            try await callService(domain: "light", service: "toggle", entityId: entityId)
            Task { await fetchEntities() }
        } catch {
            if let previous {
                applyOptimisticState(entityId: entityId, state: previous)
            }
            lastActionError = "Could not toggle light. Check your connection."
            print("Failed to toggle light \(entityId): \(error)")
        }
    }

    func applyOptimisticState(entityId: String, state: String) {
        guard let index = entities.firstIndex(where: { $0.entityId == entityId }) else { return }
        entities[index].state = state
    }

    // MARK: - Preview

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
