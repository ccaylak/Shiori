import Foundation
import TelemetryDeck

@MainActor class APIRequest {
    
    private static let tokenHandler: TokenHandler = .shared
    private static let malKey = Config.malKey
    private static let tenraiKey = Config.tenraiKey
    
    static func buildRequest(
        url: URL,
        httpMethod: HTTPMethod,
        apiService: APIService
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = httpMethod.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if apiService == .mal {
            if let accessToken = tokenHandler.accessToken, !accessToken.isEmpty {
                request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            } else {
                request.setValue(malKey, forHTTPHeaderField: "X-MAL-CLIENT-ID")
            }
        }
        
        if apiService == .tenrai {
            request.setValue(Config.tenraiKey, forHTTPHeaderField: "X-Server-Key")
        }
        
        return request
    }
    
    static func buildGraphQLRequest<Body: Encodable>(url: URL, body: Body) throws -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONEncoder().encode(body)
        return request
    }
    
    static func validateResponse(
        _ response: URLResponse,
        api: APIService,
        endpoint: String
    ) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            Metrics.badStatusCode(
                api: api,
                httpStatusCode: httpResponse.statusCode,
                endpoint: endpoint
            )

            throw URLError(.badServerResponse)
        }
    }
}
