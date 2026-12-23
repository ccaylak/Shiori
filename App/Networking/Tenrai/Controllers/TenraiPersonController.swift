import Foundation

@MainActor
public class TenraiPersonController {
    
    func fetchPersonFull(id: Int, apiService: APIService) async throws -> TenraiPerson {
        let url = TenraiEndpoints.Person.full(id: id, apiService: apiService)
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: apiService)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try TenraiResponseValidator.validate(
                data: data,
                response: response,
                api: .tenrai,
                endpoint: "person.details"
        )
        
        return try JSONDecoder.snakeCaseDecoder
            .decode(TenraiPerson.self, from: data)
    }
}
