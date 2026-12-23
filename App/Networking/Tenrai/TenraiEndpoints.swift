import Foundation

enum TenraiEndpoints {
    private static func url(_ path: String, apiService: APIService) -> URL {
        let urlString = "\(apiService.apiBaseUrl)\(path)"

        guard let url = URL(string: urlString) else {
            preconditionFailure(
                "Invalid Jikan endpoint URL: \(urlString)"
            )
        }

        return url
    }

    enum Manga {
        static func search(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/manga",
                apiService: apiService
            )
        }
    }

    enum Anime {
        static func search(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/anime",
                apiService: apiService
            )
        }
    }

    enum Character {
        static func anime(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/anime/\(id)/characters",
                apiService: apiService
            )
        }

        static func manga(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/manga/\(id)/characters",
                apiService: apiService
            )
        }

        static func full(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/characters/\(id)/full",
                apiService: apiService
            )
        }
    }

    enum Relations {
        static func anime(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/anime/\(id)/relations",
                apiService: apiService
            )
        }

        static func manga(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/manga/\(id)/relations",
                apiService: apiService
            )
        }
    }

    enum Pictures {
        static func manga(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/manga/\(id)/pictures",
                apiService: apiService
            )
        }

        static func anime(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/anime/\(id)/pictures",
                apiService: apiService
            )
        }
    }

    enum Person {
        static func full(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/people/\(id)/full",
                apiService: apiService
            )
        }
    }

    enum Studio {
        static func details(id: Int, apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/producers/\(id)",
                apiService: apiService
            )
        }

        static func all(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/producers",
                apiService: apiService
            )
        }

        static func anime(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/anime",
                apiService: apiService
            )
        }
    }

    enum Genres {
        static func anime(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/genres/anime",
                apiService: apiService
            )
        }

        static func manga(apiService: APIService) -> URL {
            TenraiEndpoints.url(
                "/genres/manga",
                apiService: apiService
            )
        }
    }
}
