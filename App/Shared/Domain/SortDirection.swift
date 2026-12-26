import Foundation

enum SortDirection: String, CaseIterable {
    case descending = "desc"
    case ascending = "asc"
    
    var displayName: String {
        switch self {
        case .descending: String(localized: "Descending")
        case .ascending: String(localized: "Ascending")
        }
    }
    
    var icon: String {
        switch self {
        case .descending: return "arrow.down"
        case .ascending: return "arrow.up"
        }
    }
}
