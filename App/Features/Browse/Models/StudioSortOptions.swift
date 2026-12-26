import Foundation
import SwiftUI

enum StudioSortOption: String, CaseIterable {
    case malId = "mal_id"
    case name, favorites, count
    
    var displayName: String {
        switch self {
        case .malId: String("ID")
        case .name: String("Name")
        case .favorites: String(localized: "Favorites")
        case .count: String(localized: "Anime")
        }
    }
    
    var icon: String {
        switch self {
        case .malId: return "barcode"
        case .name: return "textformat.characters"
        case .favorites: return "heart"
        case .count: return "film.stack"
        }
    }
    
    var sortDirections: [SortDirection] {
        switch self {
        case .malId, .name:
            [.ascending, .descending]

        case .count, .favorites:
            [.descending, .ascending]
        }
    }
}

extension StudioSortOption {
    func directionDisplayName(_ direction: SortDirection) -> Text {
        switch self {
        case .malId:
            Text(verbatim: direction == .ascending ? "1-9" : "9-1")

        case .name:
            Text(verbatim: direction == .ascending ? "A-Z" : "Z-A")

        case .count, .favorites:
            Text(direction == .ascending ? "Fewest" : "Most")
        }
    }
}
