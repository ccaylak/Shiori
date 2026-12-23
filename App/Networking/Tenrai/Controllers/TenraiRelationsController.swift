import Foundation

@MainActor 
final class TenraiRelationsController {
    func fetchAnimeRelations(id: Int, apiService: APIService) async throws -> [RelationEntry] {
        let url = TenraiEndpoints.Relations.anime(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "anime.relations"
        )
        
        let animeRelations = try JSONDecoder
            .snakeCaseDecoder
            .decode(TenraiRelations.self, from: data)
        
        return animeRelations.data
                    .filter { $0.relation == "Adaptation" }
                    .flatMap { $0.entry }
    }
    
    func fetchMangaRelations(id: Int, apiService: APIService) async throws -> [RelationEntry] {
        let url = TenraiEndpoints.Relations.manga(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "manga.relations"
        )
        
        let mangaRelations = try JSONDecoder
            .snakeCaseDecoder
            .decode(TenraiRelations.self, from: data)
        
        return mangaRelations.data
                    .filter { $0.relation == "Adaptation" }
                    .flatMap { $0.entry }
    }
}
