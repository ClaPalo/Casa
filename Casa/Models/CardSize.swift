//
//  CardSize.swift
//  Casa
//

import CoreGraphics

enum CardSize: String, CaseIterable, Identifiable, Codable {
    case small      // 80 × 80  — 1×1
    case medium     // 160 × 80 — 2×1
    case large      // 160 × 160 — 2×2

    var id: String { rawValue }

    var width: CGFloat {
        switch self {
        case .small: 80
        case .medium, .large: 160
        }
    }

    var height: CGFloat {
        switch self {
        case .small, .medium: 80
        case .large: 160
        }
    }

    /// Grid column span in base units (80pt).
    var columnSpan: Int {
        switch self {
        case .small: 1
        case .medium, .large: 2
        }
    }

    /// Grid row span in base units (80pt).
    var rowSpan: Int {
        switch self {
        case .small, .medium: 1
        case .large: 2
        }
    }
}
