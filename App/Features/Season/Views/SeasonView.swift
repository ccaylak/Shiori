import SwiftUI

struct SeasonView: View {
    private let seasonController = SeasonController()
    
    @Environment(SeasonSettings.self)
    private var seasonSettings
    
    @Environment(AppSettings.self)
    private var settings
    
    @Environment(ToastManager.self)
    private var toastManager
    
    @State private var jikanSeason = MediaResponse(data: [], paging: nil)
    
    @State private var groupedMedia: [SeasonSection: [Media]] = [:]
    
    @State private var hasLoadedSeason = false
    
    private enum SeasonSection: Hashable {
        case format(MediaType.Anime)
        case hentai

        static var allCases: [Self] {
            MediaType.Anime.allCases.map { .format($0) } + [.hentai]
        }

        var displayName: String {
            switch self {
            case .format(let animeType):
                return animeType.displayName
            case .hentai:
                return String(localized: "Hentai")
            }
        }

        var icon: String {
            switch self {
            case .format(let animeType):
                return animeType.icon
            case .hentai:
                return "eye.trianglebadge.exclamationmark"
            }
        }
    }
    
    var body: some View {
        @Bindable
        var seasonSettings = seasonSettings
        
        NavigationStack {
            Form {
                ForEach(SeasonSection.allCases, id: \.self) { section in
                    if let items = groupedMedia[section], !items.isEmpty {
                        Section(header: Label(section.displayName, systemImage: section.icon)) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 10) {
                                    ForEach(items, id: \.node.id) { anime in
                                        NavigationLink(destination: DetailsView(media: anime.node)) {
                                            VStack(spacing: 3) {
                                                AsyncImageView(imageUrl: anime.node.mainPicture.largeUrl)
                                                    .frame(width: CoverSize.large.size.width, height: CoverSize.large.size.height)
                                                    .cornerRadius(12)
                                                    .strokedBorder()
                                                
                                                Text(anime.node.preferredTitle)
                                                    .font(.caption)
                                                    .lineLimit(2)
                                                    .frame(maxWidth: CoverSize.large.size.width, alignment: .leading)
                                            }
                                            .overlay(alignment: .topTrailing) {
                                                anime.node.getEntryStatus.libraryIcon
                                                    .padding(7)
                                                    .glassEffectOrMaterial()
                                                    .cornerRadius(12)
                                                    .isVisible(anime.node.getEntryStatus != .notSet)
                                            }
                                        }.buttonStyle(.plain)
                                    }
                                }
                            }
                            .contentMargins(.horizontal, 20, for: .scrollContent)
                            .listRowInsets(EdgeInsets(top: 10, leading: 0, bottom: 10, trailing: 0))
                        }
                    }
                }
            }
            .overlay {
                if hasLoadedSeason && groupedMedia.isEmpty {
                    ContentUnavailableView(
                        "No Anime Available",
                        systemImage: "calendar",
                        description: Text("Try selecting a different season or year.")
                    )
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical)
                    .frame(maxWidth: .infinity)
                    .background(
                        Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                    .padding(.horizontal)
                }
            }
            .safeAreaBarIfAvailable(edge: .bottom) {
                VStack(spacing: 0) {
                    if !seasonSettings.isCurrentSeason {
                        Button {
                            seasonSettings.resetToCurrentSeason()
                        } label: {
                            VStack(spacing: 2) {
                                Image(systemName: Season.current.icon)
                                    .font(.caption)

                                Text(verbatim: String(String(seasonSettings.currentYear).suffix(2)))
                                    .font(.headline)
                            }
                            .frame(width: 44, height: 44)
                        }
                        .borderedOrGlass()
                        .buttonBorderShape(.circle)
                        .accessibilityLabel("Current Season")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.bottom, 8)
                        .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.25), value: seasonSettings.isCurrentSeason)
            }
            .noScrollEdgeEffect()
            .onAppear {
                fetchSeason()
            }
            .onChange(of: seasonSettings.selectedYear) {
                fetchSeason()
            }
            .onChange(of: seasonSettings.selectedSeason) {
                fetchSeason()
            }
            .toolbar {
                ToolbarItem {
                    Menu {
                        Picker("Select season", selection: $seasonSettings.selectedSeason) {
                            ForEach(Season.allCases, id: \.self) { season in
                                Label(season.displayName, systemImage: season.icon)
                                    .tag(season)
                            }
                        }
                    } label: {
                        Image(systemName: seasonSettings.selectedSeason.icon)
                            .foregroundColor(.accentColor)
                    }
                }
                if #available(iOS 26.0, *) {
                    ToolbarSpacer(.fixed)
                }
                ToolbarItem {
                    Menu {
                        Picker("Select year",selection: $seasonSettings.selectedYear) {
                            ForEach(
                                (1980...Calendar.current.component(.year, from: Date()) + 1).reversed(),
                                id: \.self
                            ) { year in
                                Text(String(year)).tag(year)
                            }
                        }
                    } label : {
                        Text(String(seasonSettings.selectedYear))
                            .foregroundColor(.accentColor)
                    }
                }
            }
            .navigationTitle("Anime Season")
            .navigationSubtitleIfAvailable("\(seasonSettings.selectedSeason.displayName) \(seasonSettings.selectedYear)")
            .toolbarTitleDisplayMode(.inlineLarge)
            .scrollContentBackground(.hidden)
            .background(Color(.systemGroupedBackground))
        }
    }
    
    private func fetchSeason() {
        Task {
            hasLoadedSeason = false
            toastManager.isLoading = true
            defer { toastManager.isLoading = false }
            
            do {
                let season = try await seasonController.fetchSeason(
                    year: seasonSettings.selectedYear,
                    season: seasonSettings.selectedSeason.rawValue,
                    showNsfwContent: settings.showNsfwContent && settings.includeNsfwInSeasons
                )
                jikanSeason = season
                
                groupedMedia = Dictionary(
                    grouping: season.data,
                    by: { media in
                        if media.node.isHentai {
                            return .hentai
                        }

                        if let type = media.node.mediaType?.lowercased(),
                           let animeType = MediaType.Anime(rawValue: type) {
                            return .format(animeType)
                        }

                        return .format(.unknown)
                    }
                )
                hasLoadedSeason = true
            } catch {
                print("Error fetching library: \(error)")
            }
        }
    }
}

#Preview {
    SeasonView()
}
