import SwiftUI

struct DetailsView: View {
    
    @State var media: MediaNode
    @State var isDescriptionExpanded = false
    
    @State private var tenraiCharacters: TenraiCharacter = TenraiCharacter(data: [])
    @State private var tenraiRelations: [RelationEntry] = []
    
    @State private var isSheetPresented = false
    @State private var didTap = false
    
    @ObservedObject private var tokenHandler: TokenHandler = .shared
    
    @Environment(AppSettings.self)
    private var settings
    
    @Environment(ToastManager.self)
    private var toastManager
    
    let animeController = AnimeController()
    let mangaController = MangaController()
    let tenraiCharacterController = TenraiCharacterController()
    let tenraiRelationsController = TenraiRelationsController()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    if #unavailable(iOS 26.0) {
                       if let secondaryTitle = media.secondaryTitle {
                           Text(secondaryTitle)
                               .font(.subheadline)
                               .foregroundStyle(.secondary)
                               .frame(maxWidth: .infinity, alignment: .leading)
                               .padding(.horizontal)
                       }
                   }
                    
                    CoverSummaryView(
                        title: media.preferredTitle,
                        imageUrl: media.mainPicture.largeUrl,
                        score: media.meanValue,
                        chapters: media.chapters,
                        volumes: media.volumes,
                        episodes: media.episodes,
                        summary: media.synopsisText,
                        type: media.specificMediaType
                    )
                    if tokenHandler.isAuthenticated {
                        if media.getEntryStatus != .notSet {
                            let listStatus = media.getMyListStatus
                            let isManga = media.isMangaOrAnime == .manga

                            let isRepeating = isManga
                                ? listStatus.rereading
                                : listStatus.rewatching

                            let repeatCount = isManga
                                ? listStatus.rereadTimes
                                : listStatus.rewatchTimes

                            VStack(spacing: 8) {
                                HStack(alignment: .top, spacing: 0) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "star.fill")
                                            .font(.body)
                                            .foregroundStyle(
                                                listStatus.score > 0 ? Color.yellow : Color.secondary
                                            )
                                            .frame(height: 24)

                                        Text(verbatim: listStatus.score > 0
                                             ? listStatus.score.formatted(.number)
                                             : "?")
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .frame(height: 24)

                                        Text("Rating")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(spacing: 4) {
                                        media.getEntryStatus.libraryIcon
                                            .font(.body)
                                            .frame(height: 24)

                                        Text(media.getEntryStatus.displayName)
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .frame(height: 24)

                                        Text("Status")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    if !isManga {
                                        VStack(spacing: 4) {
                                            Image(systemName: "tv")
                                                .font(.body)
                                                .foregroundStyle(.blue)
                                                .frame(height: 24)

                                            Text(
                                                verbatim: media.episodes > 0
                                                    ? "\(listStatus.watchedEpisodes)/\(media.episodes)"
                                                    : "\(listStatus.watchedEpisodes)/?"
                                            )
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .frame(height: 24)

                                            Text("Episode")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }

                                    if isManga {
                                        VStack(spacing: 4) {
                                            Image(systemName: "character.book.closed.fill.ja")
                                                .font(.body)
                                                .foregroundStyle(.blue)
                                                .frame(height: 24)

                                            Text(
                                                verbatim: media.volumes > 0
                                                    ? "\(listStatus.readVolumes)/\(media.volumes)"
                                                    : "\(listStatus.readVolumes)/?"
                                            )
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .frame(height: 24)

                                            Text("Volume")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }

                                    if isManga {
                                        VStack(spacing: 4) {
                                            Image(systemName: "book.pages.fill")
                                                .font(.body)
                                                .foregroundStyle(.blue)
                                                .frame(height: 24)

                                            Text(
                                                verbatim: media.chapters > 0
                                                    ? "\(listStatus.readChapters)/\(media.chapters)"
                                                    : "\(listStatus.readChapters)/?"
                                            )
                                            .font(.body.weight(.medium))
                                            .foregroundStyle(.primary)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.7)
                                            .frame(height: 24)

                                            Text("Chapter")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .frame(maxWidth: .infinity)
                                    }
                                }

                                if isRepeating || repeatCount > 0 {
                                    Divider()
                                        .padding(.horizontal, 12)

                                    RepeatStatusLabel(
                                        isRepeating: isRepeating,
                                        count: repeatCount,
                                        type: media.specificMediaType
                                    )
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        } else {
                            Button {
                                didTap.toggle()
                                Task {
                                    toastManager.isLoading = true
                                    toastManager.showAddedToast = true
                                    defer {
                                        toastManager.isLoading = false
                                    }
                                    if (media.isMangaOrAnime == .anime) {
                                        try await animeController.addToWatchList(id: media.id)
                                        media = try await animeController.fetchDetails(id: media.id)
                                    }
                                    if (media.isMangaOrAnime == .manga) {
                                        try await mangaController.addToReadingList(id: media.id)
                                        media = try await mangaController.fetchDetails(id: media.id)
                                    }
                                    Metrics.entryAction(.added, format: media.isMangaOrAnime, mediaType: media.specificMediaType)
                                }
                            } label : {
                                Label("Add to Library",systemImage: "plus.circle.fill")
                                    .foregroundStyle(.primary)
                                    .frame(maxWidth: .infinity)
                                    .font(.title3)
                                    .padding(.vertical, 4)
                                
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal)
                            .borderedProminentOrGlassProminent()
                            .sensoryFeedback(.success, trigger: didTap)
                        }
                    } else {
                        GroupBox {
                            Text("Log in with your MyAnimeList account to see your \(media.specificMediaType.displayName) progress, rating, and status.")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)
                        } label: {
                            Label("Info", systemImage: "info.circle")
                                .font(.headline)
                        }
                        .padding(.horizontal)
                        .backgroundStyle(Color(.secondarySystemGroupedBackground))
                    }
                    Sections(media: media, tenraiCharacters: tenraiCharacters, tenraiRelations: tenraiRelations)
                }
            }
            .noScrollEdgeEffect()
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            .toolbar {
                if media.getEntryStatus != .notSet {
                    ToolbarItem {
                        if #available(iOS 26.0, *) {
                            Button(role: .close) {
                                isSheetPresented = true
                            } label: {
                                Image(systemName: "pencil")
                            }
                        } else {
                            Button {
                                isSheetPresented = true
                            } label: {
                                Text("Edit")
                            }
                        }
                    }
                    
                    if #available(iOS 26.0, *) {
                        ToolbarSpacer(.fixed)
                    }
                }
                ToolbarItem {
                    if let url = URL(string: "https://myanimelist.net/\(media.isMangaOrAnime.rawValue)/\(media.id)") {
                        
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                        }
                    } else {
                        Text("Invalid URL")
                    }
                }
            }
            .sheet(isPresented: $isSheetPresented) {
                EditProgressView(media: media) {
                    if media.isMangaOrAnime == .manga {
                        media = try await mangaController.fetchDetails(id: media.id)
                    } else {
                        media = try await animeController.fetchDetails(id: media.id)
                    }
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(media.preferredTitle)
        .navigationSubtitleIfAvailable(media.secondaryTitle)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            Task {
                toastManager.isLoading = true
                defer { toastManager.isLoading = false }
                do {
                    if media.isMangaOrAnime == .anime {
                        media = try await animeController.fetchDetails(id: media.id)
                            
                        tenraiCharacters = try await tenraiCharacterController.fetchAnimeCharacter(id: media.id, apiService: .tenrai)
                        tenraiRelations = try await tenraiRelationsController.fetchAnimeRelations(id: media.id, apiService: .tenrai)
                    }
                    
                    if media.isMangaOrAnime == .manga {
                        media = try await mangaController.fetchDetails(id: media.id)
                        
                        tenraiCharacters = try await tenraiCharacterController.fetchMangaCharacter(id: media.id, apiService: .tenrai)
                        tenraiRelations = try await tenraiRelationsController.fetchMangaRelations(id: media.id, apiService: .tenrai)
                    }
                } catch {
                    print("Fehler beim Abrufen der Daten: \(error)")
                }
            }
        }
    }
}

private struct Sections: View {
    let media: MediaNode
    let tenraiCharacters: TenraiCharacter
    let tenraiRelations: [RelationEntry]
    
    var body: some View {
        GeneralOverviewView(
            type: media.specificMediaType,
            episodes: media.episodes,
            minutes: media.averageEpisodeDurationInMinutes,
            numberOfChapters: media.chapters,
            numberOfVolumes: media.volumes,
            startDate: media.releaseStartDate,
            endDate: media.releaseEndDate,
            studios: media.studiosList,
            authors: media.authorsList,
            status: media.specificStatus
        )
        GenresView(
            genres: media.genresList,
            mode: media.isMangaOrAnime
        )
        StatisticsView(
            score: media.mean ?? 0.0,
            rank: media.rank ?? 0,
            popularity: media.popularity ?? 0,
            users: media.listUserCount
        )
        OriginView(relations: tenraiRelations)
        RelatedMediaView(media: media, seriesType: media.isMangaOrAnime)
        RecommendationsView(recommendations: media.recommendationsList)
        CharactersView(
            characters: tenraiCharacters.data,
            seriesType: media.isMangaOrAnime
        )
    }
}
