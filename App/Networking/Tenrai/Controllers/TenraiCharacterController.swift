import Foundation

@MainActor
final class TenraiCharacterController {
    
    func fetchAnimeCharacter(id: Int, apiService: APIService) async throws -> TenraiCharacter {
        let url = TenraiEndpoints.Character.anime(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "anime.characters"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiCharacter.self, from: data)
    }
    
    func fetchMangaCharacter(id: Int, apiService: APIService) async throws -> TenraiCharacter {
        let url = TenraiEndpoints.Character.manga(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "manga.characters"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiCharacter.self, from: data)
    }
    
    func fetchCharacterDetails(id: Int, apiService: APIService) async throws -> TenraiCharacterFull {
        let url = TenraiEndpoints.Character.full(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "character.details"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiCharacterFull.self, from: data)
    }
}
