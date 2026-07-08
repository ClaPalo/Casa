//
//  HAEntity.swift
//  Casa
//

import Foundation

struct HAEntity: Codable, Identifiable {
    var id: String { entityId }

    let entityId: String
    var state: String
    let attributes: [String: AnyCodable]
    let lastChanged: String
    let lastUpdated: String

    /// Domain is the prefix before the first "." — e.g. "light", "cover", "switch"
    var domain: String {
        String(entityId.prefix(while: { $0 != "." }))
    }

    /// Human-readable name from attributes, falling back to entity_id
    var friendlyName: String {
        (attributes["friendly_name"]?.value as? String) ?? entityId
    }

    var isOn: Bool { state == "on" }

    var brightness: Int? {
        attributes["brightness"]?.value as? Int
    }
}
