import Foundation

struct TenraiPagination: Decodable {
    
    private(set) var currentPage: Int
    private(set) var lastVisiblePage: Int
    private(set) var hasNextPage: Bool
    private(set) var items: TenraiPaginationData
}

struct TenraiPaginationData: Decodable {
    
    private(set) var perPage: Int
    private(set) var count: Int
    private(set) var total: Int
}
