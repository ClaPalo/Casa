//
//  HomeAssistantAPI.swift
//  Casa
//

import Foundation

struct HomeAssistantAPI {
    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    private static func request(url: String, token: String, path: String) throws -> URLRequest {
        let base = url.trimmingCharacters(in: .init(charactersIn: "/"))
        guard let apiURL = URL(string: base + path) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: apiURL)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }

    static func connect(url: String, token: String) async -> Bool {
        do {
            let req = try request(url: url, token: token, path: "/api/")
            let (_, response) = try await URLSession.shared.data(for: req)
            return (response as? HTTPURLResponse)?.statusCode == 200
        } catch {
            return false
        }
    }

    static func fetchStates(url: String, token: String) async throws -> [HAEntity] {
        let req = try request(url: url, token: token, path: "/api/states")
        let (data, _) = try await URLSession.shared.data(for: req)
        return try decoder.decode([HAEntity].self, from: data)
    }
}