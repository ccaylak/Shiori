import Foundation
import SwiftUI

@MainActor
final class UserController {
    
    private var malService: MALService = .shared
    let mangaController = MangaController()
    
    func fetchUserProfile() async throws -> User {
        guard var components = URLComponents(
            url: MALEndpoints.Profile.information,
            resolvingAgainstBaseURL: false
        ) else {
            throw URLError(.badURL)
        }
        
        components.queryItems = [
            URLQueryItem(name: "fields", value: MALApiFields.fieldsParameter(for: [.name, .picture, .gender, .birthday, .location, .joinedAt, .timeZone, .animeStatistics]))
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
        
        var user = try JSONDecoder
            .snakeCaseDecoder
            .decode(User.self, from: data)

        let mangaLibrary = try await mangaController.fetchLibrary(
            showNsfwContent: true,
            progressStatus: .all,
            sortOrder: .mangaTitle
        )

        let listStatuses = mangaLibrary.data.compactMap(\.listStatus)

        let statuses = listStatuses.compactMap {
            ProgressStatus.Manga(rawValue: $0.status ?? "")
        }

        let numChapters = listStatuses.reduce(0) {
            $0 + ($1.numChaptersRead ?? 0)
        }

        let numTimesReread = mangaLibrary.data.reduce(0) {
            $0 + ($1.node.myListStatus?.numTimesReread ?? 0)
        }

        user.mangaStatistics = Statistics(
            numItems: mangaLibrary.data.count,
            numEpisodes: numChapters,
            numTimesRewatched: numTimesReread,
            numItemsCompleted: statuses.filter { $0 == .completed }.count,
            numItemsWatching: statuses.filter { $0 == .reading }.count,
            numItemsOnHold: statuses.filter { $0 == .onHold }.count,
            numItemsDropped: statuses.filter { $0 == .dropped }.count,
            numItemsPlanToWatch: statuses.filter { $0 == .planToRead }.count
        )

        return user
    }
    
    func fetchNextPage(_ nextPage: String) async throws -> MediaResponse {
        guard let url = URL(string: nextPage) else {
            throw URLError(.badURL)
        }
        
        let request = APIRequest.buildRequest(url: url, httpMethod: .get, apiService: .mal)
        var (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
            try await malService.refreshToken()
            
            (data, response) = try await URLSession.shared.data(for: request)
        }
        return try JSONDecoder
            .snakeCaseDecoder
            .decode(MediaResponse.self, from: data)
    }
}
