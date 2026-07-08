//
//  DashboardStore.swift
//  Casa
//

import Foundation
import Observation
import SwiftUI

@Observable
class DashboardStore {
    var dashboard: Dashboard {
        didSet {
            if persists { save() }
        }
    }

    private let storageKey = "dashboard.v1"
    private let persists: Bool

    init() {
        persists = true
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(Dashboard.self, from: data),
           !decoded.sections.isEmpty {
            dashboard = decoded
        } else {
            dashboard = .default
            save()
        }
    }

    private init(dashboard: Dashboard, persists: Bool) {
        self.persists = persists
        self.dashboard = dashboard
    }

    // MARK: - Sections

    func addSection(title: String) {
        dashboard.sections.append(DashboardSection(title: title))
    }

    func renameSection(id: UUID, title: String) {
        guard let index = dashboard.sections.firstIndex(where: { $0.id == id }) else { return }
        dashboard.sections[index].title = title
    }

    func removeSection(id: UUID) {
        dashboard.sections.removeAll { $0.id == id }
        if dashboard.sections.isEmpty {
            dashboard.sections = Dashboard.default.sections
        }
    }

    func moveSection(from source: IndexSet, to destination: Int) {
        dashboard.sections.move(fromOffsets: source, toOffset: destination)
    }

    // MARK: - Cards

    func addCard(sectionId: UUID, kind: CardKind, size: CardSize, entityId: String) {
        guard let index = dashboard.sections.firstIndex(where: { $0.id == sectionId }) else { return }
        let card = DashboardCard(kind: kind, size: size, entityId: entityId)
        dashboard.sections[index].cards.append(card)
    }

    func removeCard(sectionId: UUID, cardId: UUID) {
        guard let index = dashboard.sections.firstIndex(where: { $0.id == sectionId }) else { return }
        dashboard.sections[index].cards.removeAll { $0.id == cardId }
    }

    func moveCard(sectionId: UUID, from source: IndexSet, to destination: Int) {
        guard let index = dashboard.sections.firstIndex(where: { $0.id == sectionId }) else { return }
        dashboard.sections[index].cards.move(fromOffsets: source, toOffset: destination)
    }

    // MARK: - Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(dashboard) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    // MARK: - Preview

    static var preview: DashboardStore {
        DashboardStore(
            dashboard: Dashboard(sections: [
                DashboardSection(title: "Living Room", cards: [
                    DashboardCard(kind: .light, size: .medium, entityId: "light.living_room"),
                    DashboardCard(kind: .light, size: .small, entityId: "light.bedroom"),
                ]),
                DashboardSection(title: "Kitchen", cards: [
                    DashboardCard(kind: .light, size: .small, entityId: "light.kitchen"),
                    DashboardCard(kind: .light, size: .large, entityId: "light.island"),
                ]),
            ]),
            persists: false
        )
    }

    static var previewEmpty: DashboardStore {
        DashboardStore(dashboard: .default, persists: false)
    }
}
