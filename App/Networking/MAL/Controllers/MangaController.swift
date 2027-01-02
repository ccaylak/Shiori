import Foundation

@MainActor
final class MangaController {
    
    private var malService: MALService = .shared
    
    func saveProgress(
        id: Int,
        status: String,
        score: Int,
        chapters: Int,
        volumes: Int,
        comments: String,
        startDate: Date?,
        finishDate: Date?,
        isRereading: Bool,
        rereads: Int
    ) async throws {
        let url = MALEndpoints.Manga(id: id).update
        
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.timeZone = .current
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let parameters: [String: String] = [
            "status": status,
            "score": "\(score)",
            "num_chapters_read": "\(chapters)",
            "num_volumes_read": "\(volumes)",
            "comments": comments,
            "start_date": startDate.map { dateFormatter.string(from: $0) } ?? "",
            "finish_date": finishDate.map { dateFormatter.string(from: $0) } ?? "",
            "is_rereading": String(isRereading),
            "num_times_reread": "\(rereads)"
        ]
        let formBody = parameters.map { "\($0.key)=\($0.value)" }
                                 .joined(separator: "&")
        
        var request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        var (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
            request.httpBody = formBody.data(using: .utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
    
    func addToReadingList(id: Int) async throws {
        guard let url = URLComponents(
            url: MALEndpoints.Manga(id: id).update,
            resolvingAgainstBaseURL: false
        )?.url else {
            throw URLError(.badURL)
        }

        let parameters: [String: String] = [
            "status": ProgressStatus.Manga.planToRead.rawValue,
        ]
        let formBody = parameters.map { "\($0.key)=\($0.value)" }
                                 .joined(separator: "&")

        var request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
            request.httpBody = formBody.data(using: .utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
    
    func completeEntry(id: Int) async throws {
        guard let url = URLComponents(
            url: MALEndpoints.Manga(id: id).update,
            resolvingAgainstBaseURL: false
        )?.url else {
            throw URLError(.badURL)
        }

        let parameters: [String: String] = [
            "status": ProgressStatus.Manga.completed.rawValue,
        ]
        let formBody = parameters.map { "\($0.key)=\($0.value)" }
                                 .joined(separator: "&")

        var request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
            request.httpBody = formBody.data(using: .utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
    
    func increaseVolumes(id: Int, volume: Int) async throws {
        guard let url = URLComponents(
            url: MALEndpoints.Manga(id: id).update,
            resolvingAgainstBaseURL: false
        )?.url else {
            throw URLError(.badURL)
        }

        let parameters: [String: String] = ["num_volumes_read": String(volume)]
        let formBody = parameters.map { "\($0.key)=\($0.value)" }
                                 .joined(separator: "&")

        var request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
            request.httpBody = formBody.data(using: .utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
    
    func increaseChapters(id: Int, chapter: Int) async throws {
        guard let url = URLComponents(
            url: MALEndpoints.Manga(id: id).update,
            resolvingAgainstBaseURL: false
        )?.url else {
            throw URLError(.badURL)
        }

        let parameters: [String: String] = ["num_chapters_read": String(chapter)]
        let formBody = parameters.map { "\($0.key)=\($0.value)" }
                                 .joined(separator: "&")

        var request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .put, apiService: .mal)
            request.httpBody = formBody.data(using: .utf8)
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
    
    func fetchDetails(id: Int) async throws -> MediaNode {
        guard var components = URLComponents(
            url: MALEndpoints.Manga(id: id).details,
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "fields", value: MALApiFields.fieldsParameter(for: [.alternativeTitles, .authors, .numChapters, .numVolumes, .mediaType, .startDate, .status, .endDate, .synopsis, .mean, .rank, .popularity, .genres, .mediaType, .recommendations, .relatedManga, .myListStatus, .numScoringUsers, .numListUsers]))
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
        var (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
            
            (data, response) = try await URLSession.shared.data(for: request)
        }
        
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
        
        do {
            return try JSONDecoder.snakeCaseDecoder
                .decode(MediaNode.self, from: data)
        } catch {
            Metrics.decodingFailed(error, api: APIService.mal, endpoint: url.path, model: MediaNode.self)
            throw error
        }
    }
    
    func fetchPreviews(
        searchTerm: String,
        showNsfwContent: Bool,
        rankingType: SortType.Manga
    ) async throws -> MediaResponse {
        guard var components = URLComponents(
            url: searchTerm.isEmpty ? MALEndpoints.Manga.ranking : MALEndpoints.Manga.list,
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "ranking_type", value: rankingType.rawValue),
            URLQueryItem(name: "limit", value: "10"),
            URLQueryItem(name: "fields", value: MALApiFields.fieldsParameter(for: [.alternativeTitles, .numChapters, .numVolumes, .mediaType, .startDate, .status, .myListStatus])),
            URLQueryItem(name: "q", value: searchTerm),
            URLQueryItem(name: "nsfw", value: String(showNsfwContent)),
        ]
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
        var (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
            
            (data, response) = try await URLSession.shared.data(for: request)
        }
        
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
        
        do {
            return try JSONDecoder.snakeCaseDecoder
                .decode(MediaResponse.self, from: data)
        } catch {
            Metrics.decodingFailed(error, api: APIService.mal, endpoint: url.path, model: MediaResponse.self)
            throw error
        }
    }
    
    func fetchLibrary(
        showNsfwContent: Bool,
        progressStatus: ProgressStatus.Manga,
        sortOrder: MediaSort.MangaSort
    ) async throws -> MediaResponse {
        guard var components = URLComponents(
            url: MALEndpoints.Manga.library,
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        var queryItems: [URLQueryItem] = []

        if progressStatus != .all {
            queryItems.append(
                URLQueryItem(name: "status", value: progressStatus.rawValue)
            )
        }

        if let sort = sortOrder.apiValue {
            queryItems.append(
                URLQueryItem(name: "sort", value: sort)
            )
        }

        queryItems += [
            URLQueryItem(
                name: "fields",
                value: MALApiFields.fieldsParameter(
                    for: [.alternativeTitles, .startDate, .mediaType, .myListStatus, .numVolumes, .numChapters, .status, .listStatus]
                )
            ),
            URLQueryItem(name: "limit", value: "1000"),
            URLQueryItem(name: "nsfw", value: String(showNsfwContent))
        ]

        components.queryItems = queryItems
        
        guard let url = components.url else {
            throw URLError(.badURL)
        }
        
        var request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
        var (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
            (data, response) = try await URLSession.shared.data(for: request)
        }
        
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
        
        do {
            return try JSONDecoder.snakeCaseDecoder
                .decode(MediaResponse.self, from: data)
        } catch {
            Metrics.decodingFailed(error, api: APIService.mal, endpoint: url.path, model: MediaResponse.self)
            throw error
        }
    }
    
    func deleteEntry(id: Int) async throws {
        guard let url = URLComponents(
            url: MALEndpoints.Manga(id: id).update,
            resolvingAgainstBaseURL: false
        )?.url else {
            throw URLError(.badURL)
        }
        
        var request = APIRequest.buildRequest(url: url, httpMethod: .delete, apiService: .mal)
        
        var (_, response) = try await URLSession.shared.data(for: request)
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            request = APIRequest.buildRequest(url: url, httpMethod: .delete, apiService: .mal)
            (_, response) = try await URLSession.shared.data(for: request)
        }
        try APIRequest.validateResponse(response, api: APIService.mal, endpoint: url.path)
    }
}
