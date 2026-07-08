//
//  DashboardModels.swift
//  Casa
//

import Foundation

struct DashboardCard: Identifiable, Codable, Equatable {
    let id: UUID
    var kind: CardKind
    var size: CardSize
    var entityId: String

    init(id: UUID = UUID(), kind: CardKind, size: CardSize, entityId: String) {
        self.id = id
        self.kind = kind
        self.size = size
        self.entityId = entityId
    }
}

struct DashboardSection: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var cards: [DashboardCard]

    init(id: UUID = UUID(), title: String, cards: [DashboardCard] = []) {
        self.id = id
        self.title = title
        self.cards = cards
    }
}

struct Dashboard: Codable, Equatable {
    var sections: [DashboardSection]

    static var `default`: Dashboard {
        Dashboard(sections: [
            DashboardSection(title: "Home")
        ])
    }
}
