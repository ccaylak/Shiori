import Foundation

@MainActor
final class TenraiStudioController {
    func fetchAnimeStudioById(id: Int, apiService: APIService) async throws -> TenraiAnimeStudioResponse {
        let url = TenraiEndpoints.Studio.details(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "studio.details"
        )
        
        return try JSONDecoder
            .snakeCaseDecoder
            .decode(TenraiAnimeStudioResponse.self, from: data)
    }
    
    func fetchAnimeStudios(searchTerm: String, order: String, sort: String, page: Int, apiService: APIService) async throws -> TenraiStudio {
        guard var components = URLComponents(
            url: TenraiEndpoints.Studio.all(apiService: apiService),
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        var queryItems = [
            URLQueryItem(name: "order_by", value: order),
            URLQueryItem(name: "sort", value: sort),
            URLQueryItem(name: "page", value: "\(page)")
        ]

        if !searchTerm.isEmpty {
            let query = searchTerm.count < 3
                ? searchTerm + String(repeating: " ", count: 3 - searchTerm.count)
                : searchTerm

            queryItems.append(
                URLQueryItem(name: "q", value: query)
            )
        }

        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "anime.studios"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiStudio.self, from: data)
    }
    
    func fetchAnimesByAnimeStudio(id: Int, page: Int, apiService: APIService) async throws -> TenraiMedia {
        guard var components = URLComponents(
            url: TenraiEndpoints.Studio.anime(apiService: apiService),
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "producers", value: "\(id)"),
            URLQueryItem(name: "page", value: "\(page)"),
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
                endpoint: "studio.animes"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiMedia.self, from: data)
    }
}
