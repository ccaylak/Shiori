import Foundation

struct TenraiStudio: Decodable {
    
    private(set) var data: [TenraiStudioData]
    private(set) var pagination: TenraiPagination?
    
    mutating func append(_ newData: [TenraiStudioData]) {
        data.append(contentsOf: newData)
    }
}

struct TenraiAnimeStudioResponse: Decodable {
    
    private(set) var data: TenraiStudioData
}

struct TenraiStudioData: Decodable {
    
    private(set) var malId: Int
    private(set) var favorites: Int
    private(set) var titles: [TenraiTitle]
    private(set) var images: TenraiImages
    private(set) var count: Int
    private(set) var established: String?
    private(set) var about: String?
}

extension TenraiStudioData {
    var aboutText: String {
        about ?? "No studio description available"
    }
    
    var englishTitle: String {
        titles.first { $0.type == "Default" }?.title ?? "Unknown"
    }

    var japaneseTitle: String? {
        titles.first { $0.type == "Japanese" }?.title
    }
}
