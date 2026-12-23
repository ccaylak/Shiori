import Foundation

struct TenraiImages: Decodable {
    
    private(set) var jpg: TenraiImageData?
    private(set) var webp: TenraiImageData?
    
    init() {}
}

struct TenraiImageData: Decodable {
    
    private(set) var imageUrl: String?
    private(set) var smallImageUrl: String?
    private(set) var largeImageUrl: String?
    
    init() {}
}

extension TenraiImages {
    var jpgImage: TenraiImageData {
        jpg ?? TenraiImageData()
    }
    
    var webpImage: TenraiImageData {
        webp ?? TenraiImageData()
    }
}

extension TenraiImageData {
    var baseImage: String {
        imageUrl ?? "https://www.google.com/url?sa=t&source=web&rct=j&url=https%3A%2F%2Fwww.istockphoto.com%2Fillustrations%2Fpage-not-found-icon&ved=0CBYQjRxqFwoTCPD8lsjCpZMDFQAAAAAdAAAAABAk&opi=89978449"
    }
    
    var smallImage: String {
        smallImageUrl ?? "https://www.google.com/url?sa=t&source=web&rct=j&url=https%3A%2F%2Fwww.istockphoto.com%2Fillustrations%2Fpage-not-found-icon&ved=0CBYQjRxqFwoTCPD8lsjCpZMDFQAAAAAdAAAAABAk&opi=89978449"
    }
    
    var largeImage: String {
        largeImageUrl ?? "https://www.google.com/url?sa=t&source=web&rct=j&url=https%3A%2F%2Fwww.istockphoto.com%2Fillustrations%2Fpage-not-found-icon&ved=0CBYQjRxqFwoTCPD8lsjCpZMDFQAAAAAdAAAAABAk&opi=89978449"
    }
}
