import Foundation

@MainActor
final class TenraiGenresController {
    
    func fetchAnimeGenres(apiService: APIService) async throws -> TenraiGenre {
        let url = TenraiEndpoints.Genres.anime(apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "anime.genres"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiGenre.self, from: data)
    }
    
    func fetchAnimeByGenre(id: Int, page: Int, apiService: APIService) async throws -> TenraiMedia {
        guard var components = URLComponents(
            url: TenraiEndpoints.Studio.anime(apiService: apiService),
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "genres", value: "\(id)"),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "anime.details.genre"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiMedia.self, from: data)
    }
    
    func fetchMangaGenres(apiService: APIService) async throws -> TenraiGenre {
        let url = TenraiEndpoints.Genres.manga(apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "manga.genres"
        )
        
        return try JSONDecoder
            .snakeCaseDecoder
            .decode(TenraiGenre.self, from: data)
    }
    
    func fetchMangaByGenre(id: Int, page: Int, apiService: APIService) async throws -> TenraiMedia {
        guard var components = URLComponents(
            url: TenraiEndpoints.Manga.search(apiService: apiService),
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "genres", value: "\(id)"),
            URLQueryItem(name: "page", value: "\(page)")
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "manga.details.genre"
        )

        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiMedia.self, from: data)
    }
}
