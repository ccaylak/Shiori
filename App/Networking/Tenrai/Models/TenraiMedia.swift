import Foundation

struct TenraiMedia: Decodable {
    
    private(set) var data: [TenraiMediaData]
    private(set) var pagination: TenraiPagination?
    
    mutating func append(_ newData: [TenraiMediaData]) {
        data.append(contentsOf: newData)
    }
}

struct TenraiMediaData: Decodable, Identifiable {
    
    private(set) var malId: Int
    private(set) var titles: [TenraiTitle]
    private(set) var images: TenraiImages
    private(set) var type: String?
    private(set) var status: String?
    private(set) var score: Double?
    
    var id: Int {malId}
}

extension TenraiMediaData {
    var preferredTitle: String {
        let value = UserDefaults.standard.string(forKey: "titleLanguage") ?? TitleLanguage.romanji.rawValue

        switch value {
        case "romanji":
            return titles.first { $0.type == "Default" }?.title
                ?? titles.first?.title
                ?? ""

        case "english":
            return titles.first { $0.type == "English" }?.title
                ?? titles.first?.title
                ?? ""

        case "japanese":
            return titles.first { $0.type == "Japanese" }?.title
                ?? titles.first?.title
                ?? ""

        default:
            return titles.first?.title ?? ""
        }
    }
}
