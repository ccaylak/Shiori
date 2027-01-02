import Foundation

enum TitleLanguage: String, CaseIterable {
    case japanese, romaji, english
    
    var displayName: String {
        switch self {
        case .japanese: return String(localized: "Original")
        case .romaji: return String(localized: "Romaji")
        case .english: return String(localized: "English")
        }
    }
}
