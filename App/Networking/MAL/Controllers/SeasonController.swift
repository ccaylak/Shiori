import Foundation

@MainActor
final class SeasonController {
    
    private var malService: MALService = .shared
    
    func fetchSeason(
        year: Int,
        season: String,
        showNsfwContent: Bool
    ) async throws -> MediaResponse {
        guard var components = URLComponents(
            url: MALEndpoints.Anime.season(year: year, seasonName: season),
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "sort", value: "anime_num_list_users"),
            URLQueryItem(name: "limit", value: "500"),
            URLQueryItem(name: "nsfw", value: String(showNsfwContent)),
            URLQueryItem(name: "fields", value: MALApiFields.fieldsParameter(for: [.alternativeTitles, .numEpisodes, .mediaType, .status, .myListStatus, .numListUsers, .numScoringUsers, .genres, .rating])),
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
        var (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            
            (data, response) = try await URLSession.shared.data(for: request)
        }
        
        if let httpResponse = response as? HTTPURLResponse,
           httpResponse.statusCode == 404 {
            return MediaResponse(data: [], paging: nil)
        }
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(MediaResponse.self, from: data)
    }
}
