import Foundation

struct TenraiGenre: Decodable {
    
    private(set) var data: [TenraiGenreData]
}

struct TenraiGenreData: Decodable {
    
    private(set) var malId: Int
    private(set) var name: String
    private(set) var count: Int
}
