//
//  CardSize.swift
//  Casa
//

import Foundation

enum CardSize: String, CaseIterable, Identifiable {
    case small      // 80 × 80
    case medium     // 160 × 80
    case large      // 160 × 160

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
}