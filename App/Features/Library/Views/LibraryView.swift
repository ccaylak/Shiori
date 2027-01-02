import SwiftUI
import SwiftData

struct LibraryView: View {
    
    @AppStorage("animeScheduleLastRefresh")
    private var animeScheduleLastRefresh: Double = 0
    
    @State private var library = MediaResponse(data: [], paging: nil)
    
    @State private var selectedMedia: Media?
    @State private var loadingMediaID: Int?
    @State private var detailMedia: MediaNode?
    @State private var pendingDetailMedia: MediaNode?
    
    @State private var searchTerm = ""
    
    private let mangaController = MangaController()
    private let animeController = AnimeController()
    private let aniListController = AniListController()
    
    @ObservedObject private var tokenHandler: TokenHandler = .shared
    
    @Environment(AppSettings.self)
    private var settings
    
    @Environment(ToastManager.self)
    private var toastManager
    
    @Environment(LibrarySettings.self)
    private var librarySettings
    
    @Environment(\.modelContext)
    private var modelContext
    
    @AppStorage("isNoticationSetupDismissed")
    private var isNoticationSetupDismissed: Bool = false
    
    @AppStorage("library.groupByStatus")
    private var groupByStatus = false
    
    @State private var showNotificationSetupSheet: Bool = false
    
    private var filteredLibraryData: [Media] {
        if searchTerm.isEmpty {
            return library.data
        } else {
            return library.data.filter { media in
                media.node.preferredTitle.localizedCaseInsensitiveContains(searchTerm)
            }
        }
    }
    
    private var shouldReverseResultLocally: Bool {
        switch librarySettings.mediaType {
        case .manga:
            return librarySettings.mangaSortOrder.apiDirection != librarySettings.sortDirection
            
        case .anime:
            return librarySettings.animeSortOrder.apiDirection != librarySettings.sortDirection
        }
    }

    private var isSortingByTitle: Bool {
        switch librarySettings.mediaType {
        case .manga:
            return librarySettings.mangaSortOrder == .mangaTitle

        case .anime:
            return librarySettings.animeSortOrder == .animeTitle
        }
    }
    
    private var displayedLibraryData: [Media] {
        var data = filteredLibraryData

        if isSortingByTitle {
            data = data.sorted {
                $0.node.preferredTitle.localizedStandardCompare(
                    $1.node.preferredTitle
                ) == .orderedAscending
            }
        }

        if librarySettings.mediaType == .manga,
           librarySettings.mangaSortOrder == .mangaStartDate {
            return data.sorted { lhs, rhs in
                guard let lhsDate = lhs.node.startDate,
                      !lhsDate.isEmpty else { return false }

                guard let rhsDate = rhs.node.startDate,
                      !rhsDate.isEmpty else { return true }

                return librarySettings.sortDirection == .ascending
                    ? lhsDate > rhsDate
                    : lhsDate < rhsDate
            }
        }

        return shouldReverseResultLocally
            ? Array(data.reversed())
            : data
    }
    
    private var isAllFilterSelected: Bool {
        switch librarySettings.mediaType {
        case .manga:
            return librarySettings.mangaProgressStatus == .all

        case .anime:
            return librarySettings.animeProgressStatus == .all
        }
    }
    
    var body: some View {
        @Bindable
        var librarySettings = librarySettings
        
        NavigationStack {
            List {
                if tokenHandler.isAuthenticated {
                    if isAllFilterSelected && groupByStatus {
                        groupedLibraryRows
                    } else {
                        libraryRows(for: displayedLibraryData)
                    }
                    if displayedLibraryData.isEmpty && !toastManager.isLoading {
                        if searchTerm != "" {
                            ContentUnavailableView.search
                        } else {
                            ContentUnavailableView {
                                Label("No entries found", systemImage: librarySettings.mediaType.icon)
                            } description: {
                                Text("Try a selection a different category.")
                            }
                        }
                    }
                } else {
                    GroupBox {
                        Text("Log in with your MyAnimeList account to be able to edit your library.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    } label: {
                        Label("Info", systemImage: "info.circle")
                            .font(.headline)
                    }
                    .listRowInsets(EdgeInsets())
                    .backgroundStyle(Color(.secondarySystemGroupedBackground))
                }
            }
            .navigationDestination(item: $detailMedia) { media in
                    DetailsView(media: media)
                }
            .safeAreaInset(edge: .top) {
                if tokenHandler.isAuthenticated {
                    PillPicker(
                        options: ProgressStatus.Manga.allCases,
                        selectedOption: $librarySettings.mangaProgressStatus,
                        displayName: { $0.displayName },
                        icon: { AnyView($0.libraryIcon) }
                    )
                    .padding(.bottom, 6)
                    .padding(.top, -4)
                    .background {
                        if #available(iOS 26, *) {
                            EmptyView()
                        } else {
                            Color.clear.background(.ultraThinMaterial)
                        }
                    }
                    .isVisible(librarySettings.mediaType == .manga)
                    
                    PillPicker(
                        options: ProgressStatus.Anime.allCases,
                        selectedOption: $librarySettings.animeProgressStatus,
                        displayName: { $0.displayName },
                        icon: { AnyView($0.libraryIcon) }
                    )
                    .padding(.bottom, 6)
                    .padding(.top, -4)
                    .background {
                        if #available(iOS 26, *) {
                            EmptyView()
                        } else {
                            Color.clear.background(.ultraThinMaterial)
                        }
                    }
                    .isVisible(librarySettings.mediaType == .anime)
                }
            }
            .listStyle(.automatic)
            .listRowSpacing(10)
            .contentMargins(.top, 0)
            .scrollIndicators(.automatic)
            .scrollClipDisabled()
            .searchable(text: $searchTerm, placement: .navigationBarDrawer(displayMode: .always))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        librarySettings.mediaType = (librarySettings.mediaType == .manga) ? .anime : .manga
                    } label: {
                        Image(systemName: librarySettings.mediaType.icon)
                            .contentTransition(.symbolEffect(.replace))
                            .foregroundColor(.accentColor)
                            .symbolRenderingMode(.monochrome)
                    }
                    .sensoryFeedback(.selection, trigger: librarySettings.mediaType)
                    .buttonStyle(.borderless)
                }

                ToolbarItem {
                    Menu {
                        if librarySettings.mediaType == .anime {
                            Picker("Sort by", selection: $librarySettings.animeSortOrder) {
                                ForEach(MediaSort.AnimeSort.allCases, id: \.self) { sortOrder in
                                    Label(sortOrder.displayName, systemImage: sortOrder.icon)
                                        .tag(sortOrder)
                                }
                            }

                            Divider()

                            Picker("Order", selection: $librarySettings.sortDirection) {
                                ForEach(librarySettings.animeSortOrder.sortDirections, id: \.self) { direction in
                                    librarySettings.animeSortOrder.directionDisplayName(direction)
                                        .tag(direction)
                                }
                            }
                        } else {
                            Picker("Sort by", selection: $librarySettings.mangaSortOrder) {
                                ForEach(MediaSort.MangaSort.allCases, id: \.self) { sortOrder in
                                    Label(sortOrder.displayName, systemImage: sortOrder.icon)
                                        .tag(sortOrder)
                                }
                            }

                            Divider()

                            Picker("Order", selection: $librarySettings.sortDirection) {
                                ForEach(librarySettings.mangaSortOrder.sortDirections, id: \.self) { direction in
                                    librarySettings.mangaSortOrder.directionDisplayName(direction)
                                        .tag(direction)
                                }
                            }
                        }

                        if (isAllFilterSelected) {
                            Divider()

                            Toggle(isOn: $groupByStatus) {
                                Label("Group by Status", systemImage: "rectangle.3.group")
                            }
                        }
                    } label: {
                        Image(systemName: librarySettings.mediaType == .anime
                              ? librarySettings.animeSortOrder.icon
                              : librarySettings.mangaSortOrder.icon)
                            .fontWeight(.regular)
                            .foregroundColor(.accentColor)
                    }
                    .menuActionDismissBehavior(.disabled)
                }
            }
            .navigationTitle("\(librarySettings.mediaType.displayName) Library")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedMedia, onDismiss: {
                loadingMediaID = nil

                if let pendingDetailMedia {
                    let mediaToOpen = pendingDetailMedia
                    self.pendingDetailMedia = nil

                    DispatchQueue.main.async {
                        detailMedia = mediaToOpen
                    }
                }
            }) { media in
                EditProgressView(
                    media: media.node,
                    onOpenDetails: {
                        pendingDetailMedia = media.node
                        selectedMedia = nil
                    },
                    onChanged: {
                        if media.node.isMangaOrAnime == .manga {
                            library = try await mangaController.fetchLibrary(
                                showNsfwContent: settings.showNsfwContent,
                                progressStatus: librarySettings.mangaProgressStatus,
                                sortOrder: librarySettings.mangaSortOrder
                            )
                        } else {
                            library = try await animeController.fetchLibrary(
                                showNsfwContent: settings.showNsfwContent,
                                progressStatus: librarySettings.animeProgressStatus,
                                sortOrder: librarySettings.animeSortOrder
                            )
                        }
                    }
                )
                .onAppear {
                    loadingMediaID = nil
                }
            }
            
        }
        .sheet(isPresented: $showNotificationSetupSheet) {
            VStack(spacing: 0) {
                VStack(spacing: 0) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 38, weight: .medium))
                        .foregroundStyle(Color.getByColorString(settings.accentColor.rawValue))
                        .frame(width: 84, height: 84)
                        .background {
                            Circle()
                                .fill(Color.getByColorString(settings.accentColor.rawValue).opacity(0.12))
                        }

                    VStack(spacing: 8) {
                        Text("Episode Notifications")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)

                        Text("Get notified when new episodes of anime you're watching are out.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 18)

                    VStack(spacing: 22) {
                        HStack(alignment: .top, spacing: 16) {
                            Image(systemName: "timer")
                                .foregroundStyle(Color.getByColorString(settings.accentColor.rawValue))
                                .font(.system(size: 18, weight: .semibold))
                                .frame(width: 44, height: 44)
                                .background {
                                    RoundedRectangle(
                                        cornerRadius: 12,
                                        style: .continuous
                                    )
                                    .fill(Color.getByColorString(settings.accentColor.rawValue).opacity(0.12))
                                }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Choose When to Be Notified")
                                    .font(.body.weight(.semibold))

                                Text("Get notified when an episode is out, 15 minutes before, 1 hour before, or earlier that day.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 0)
                        }

                        HStack(alignment: .top, spacing: 16) {
                            Image(systemName: "bookmark.fill")
                                .foregroundStyle(Color.getByColorString(settings.accentColor.rawValue))
                                .font(.system(size: 18, weight: .semibold))
                                .frame(width: 44, height: 44)
                                .background {
                                    RoundedRectangle(
                                        cornerRadius: 12,
                                        style: .continuous
                                    )
                                    .fill(Color.getByColorString(settings.accentColor.rawValue).opacity(0.12))
                                }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Only for Anime You Watch")
                                    .font(.body.weight(.semibold))

                                Text("Notifications are only scheduled for currently airing anime in your library.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 0)
                        }

                        HStack(alignment: .top, spacing: 16) {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(Color.getByColorString(settings.accentColor.rawValue))
                                .font(.system(size: 18, weight: .semibold))
                                .frame(width: 44, height: 44)
                                .background {
                                    RoundedRectangle(
                                        cornerRadius: 12,
                                        style: .continuous
                                    )
                                    .fill(Color.getByColorString(settings.accentColor.rawValue).opacity(0.12))
                                }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Adjust It Anytime")
                                    .font(.body.weight(.semibold))

                                Text("You can adjust the timing or turn off notifications anytime under Settings > Episode Notifications.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            }

                            Spacer(minLength: 0)
                        }
                    }
                    .padding(.top, 30)
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)

                Spacer(minLength: 20)

                VStack(spacing: 8) {
                    Button {
                        Task { @MainActor in
                            do {
                                let granted = try await AnimeNotificationManager
                                    .requestPermission()

                                guard granted else {
                                    settings.airingNotificationsEnabled = false
                                    return
                                }

                                let schedules = try modelContext.fetch(
                                    FetchDescriptor<AnimeSchedule>()
                                )

                                try await AnimeNotificationManager
                                    .scheduleNotifications(
                                        for: schedules,
                                        notificationTime: settings.airingNotificationTiming,
                                        timeFormat: settings.airingNotificationTimeFormat
                                    )

                                settings.airingNotificationsEnabled = true
                                isNoticationSetupDismissed = true
                                showNotificationSetupSheet = false
                            } catch {
                                settings.airingNotificationsEnabled = false
                                isNoticationSetupDismissed = false

                                print(
                                    "Notification setup failed:",
                                    error
                                )
                            }
                        }
                    } label: {
                        Text("Set Up Notifications")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 14))

                    Button("Maybe Later") {
                        isNoticationSetupDismissed = true
                        showNotificationSetupSheet = false
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
            .tint(Color.getByColorString(settings.accentColor.rawValue))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .presentationDetents([.fraction(0.8)])
            .presentationDragIndicator(.hidden)
            .interactiveDismissDisabled()
        }
        .safeAreaInset(edge: .bottom) {
            if !isNoticationSetupDismissed && librarySettings.mediaType == .anime {
                Button {
                    showNotificationSetupSheet = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.tint)
                            .frame(width: 36, height: 36)
                            .background {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.accentColor.opacity(0.15))
                            }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Set Up Episode Notifications")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)

                            Text("Get notified when new episodes are out.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemBackground))
                            .overlay {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color.accentColor.opacity(0.10))
                            }
                    }
                    .contentShape(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
            }
        }
        .onAppear {
            fetchLibrary()
        }
        .onChange(of: librarySettings.needToLoadData) {
            fetchLibrary()
        }
    }
    
    private func libraryRows(for entries: [Media]) -> some View {
        ForEach(entries) { media in
            Button(action: {
                selectedMedia = media
                loadingMediaID = media.node.id
            }) {
                LibraryMediaView(
                    malId: media.node.id,
                    title: media.node.preferredTitle,
                    image: media.node.mainPicture.largeUrl,
                    release: media.node.isMangaOrAnime == .anime ? media.node.getStartSeason.seasonLabel : media.node.yearLabel,
                    type: media.node.specificMediaType,
                    score: media.node.getMyListStatus.score,
                    progress: LibraryMediaProgress(
                        current: media.node.isMangaOrAnime == .anime ? media.node.getMyListStatus.watchedEpisodes : media.node.getMyListStatus.readChapters,
                        total: media.node.isMangaOrAnime == .anime ? media.node.episodes : media.node.chapters,
                        secondaryCurrent: media.node.getMyListStatus.readVolumes,
                        secondaryTotal: media.node.volumes
                    ),
                    episodeDurationInMinutes: media.node.averageEpisodeDurationInMinutes,
                    completed: media.node.getMyListStatus.progressStatus == "completed",
                    isRepeating: media.node.isMangaOrAnime == .anime
                            ? media.node.getMyListStatus.rewatching
                            : media.node.getMyListStatus.rereading,
                        repeatCount: media.node.isMangaOrAnime == .anime
                            ? media.node.getMyListStatus.rewatchTimes
                            : media.node.getMyListStatus.rereadTimes
                ).overlay(
                    Group {
                        if loadingMediaID == media.node.id {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle())
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                )
            }
            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                Button {
                    Task {
                        try await mangaController.completeEntry(id: media.node.id)
                        
                        toastManager.showUpdatedToast = true
                        library = try await mangaController.fetchLibrary(
                            showNsfwContent: settings.showNsfwContent,
                            progressStatus: librarySettings.mangaProgressStatus,
                            sortOrder: librarySettings.mangaSortOrder
                        )
                    }
                } label : {
                    Label("Completed", systemImage: "checkmark")
                }
                .tint(.green)
                .isVisible(media.node.isMangaOrAnime == .manga && media.node.getEntryStatus != ProgressStatus.manga(.completed))
                
                Button {
                    Task {
                        try await animeController.completeEntry(id: media.node.id)
                        
                        toastManager.showUpdatedToast = true
                        library = try await animeController.fetchLibrary(
                            showNsfwContent: settings.showNsfwContent,
                            progressStatus: librarySettings.animeProgressStatus,
                            sortOrder: librarySettings.animeSortOrder
                        )
                    }
                } label: {
                    Label("Completed", systemImage: "checkmark")
                        .bold()
                }
                .tint(.green)
                .isVisible(media.node.isMangaOrAnime == .anime && media.node.getEntryStatus != ProgressStatus.anime(.completed))
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                let currentChapter = media.node.getMyListStatus.readChapters
                let totalChapters = media.node.chapters
                
                let currentVolume = media.node.getMyListStatus.readVolumes
                let totalVolumes = media.node.volumes
                
                Button {
                    Task {
                        let updatedChapterValue = {
                            if totalChapters > 0 {
                                return min(currentChapter + 1, totalChapters)
                            } else {
                                return currentChapter + 1
                            }
                        }()
                        
                        if updatedChapterValue > currentChapter {
                            try await mangaController.increaseChapters(id: media.node.id, chapter: updatedChapterValue)
                            
                            toastManager.showUpdatedToast = true
                            library = try await mangaController.fetchLibrary(
                                showNsfwContent: settings.showNsfwContent,
                                progressStatus: librarySettings.mangaProgressStatus,
                                sortOrder: librarySettings.mangaSortOrder
                            )
                        }
                    }
                } label: {
                    Label("Chapter +1", systemImage: "book.pages")
                }
                .tint(.orange)
                .isVisible(
                    media.node.isMangaOrAnime == .manga &&
                    (
                        totalChapters == 0 ||
                        (currentChapter != totalChapters && settings.mangaFormat == .chapter) ||
                        settings.mangaFormat == .both
                    )
                )
                    
                Button {
                    Task {
                        let current = media.node.getMyListStatus.readVolumes
                        let total = media.node.volumes
                        
                        let updatedVolumeValue = {
                            if total > 0 {
                                return min(current + 1, total)
                            } else {
                                return current + 1
                            }
                        }()
                        
                        if updatedVolumeValue > current {
                            try await mangaController.increaseVolumes(id: media.node.id, volume: updatedVolumeValue)
                            
                            toastManager.showUpdatedToast = true
                            library = try await mangaController.fetchLibrary(
                                showNsfwContent: settings.showNsfwContent,
                                progressStatus: librarySettings.mangaProgressStatus,
                                sortOrder: librarySettings.mangaSortOrder
                            )
                        }
                    }
                    
                } label: {
                    Label("Volume +1", systemImage: "character.book.closed.ja")
                }
                .tint(.yellow)
                .isVisible(
                    media.node.isMangaOrAnime == .manga &&
                    (
                        totalVolumes == 0 ||
                        (currentVolume != totalVolumes && settings.mangaFormat == .volume) ||
                        settings.mangaFormat == .both
                    )
                )
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                let currentEpisode = media.node.getMyListStatus.watchedEpisodes
                let totalEpisodes = media.node.episodes
                
                Button {
                    Task {
                        let updatedEpisodeValue = {
                            if totalEpisodes > 0 {
                                return min(currentEpisode + 1, totalEpisodes)
                            } else {
                                return currentEpisode + 1
                            }
                        }()
                        
                        if updatedEpisodeValue > currentEpisode {
                            try await animeController.increaseEpisodes(id: media.node.id, episode: updatedEpisodeValue)
                            
                            toastManager.showUpdatedToast = true
                            library = try await animeController.fetchLibrary(
                                showNsfwContent: settings.showNsfwContent,
                                progressStatus: librarySettings.animeProgressStatus,
                                sortOrder: librarySettings.animeSortOrder
                            )
                        }
                    }
                } label: {
                    Label("Episode +1", systemImage: "tv")
                }
                .tint(.yellow)
                .isVisible(
                    media.node.isMangaOrAnime == .anime &&
                    (
                        totalEpisodes == 0 ||
                        currentEpisode != totalEpisodes
                    )
                )
            }
            
        }
    }
    
    @ViewBuilder
    private var groupedLibraryRows: some View {
        let data = displayedLibraryData

        switch librarySettings.mediaType {
        case .manga:
            ForEach(
                [
                    ProgressStatus.Manga.reading,
                    .completed,
                    .onHold,
                    .dropped,
                    .planToRead
                ],
                id: \.self
            ) { status in
                let entries = data.filter {
                    $0.node.getEntryStatus == .manga(status)
                }

                if !entries.isEmpty {
                    Section {
                        libraryRows(for: entries)
                    } header: {
                        HStack {
                            Text(status.displayName)

                            Spacer()

                            Text(entries.count, format: .number)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

        case .anime:
            ForEach(
                [
                    ProgressStatus.Anime.watching,
                    .completed,
                    .onHold,
                    .dropped,
                    .planToWatch
                ],
                id: \.self
            ) { status in
                let entries = data.filter {
                    $0.node.getEntryStatus == .anime(status)
                }

                if !entries.isEmpty {
                    Section {
                        libraryRows(for: entries)
                    } header: {
                        Text(status.displayName)
                    }
                }
            }
        }
    }
    
    private func fetchLibrary() {
        guard tokenHandler.isAuthenticated else { return }

        Task {
            toastManager.isLoading = true

            defer {
                toastManager.isLoading = false
            }

            do {
                switch librarySettings.mediaType {
                case .manga:
                    library = try await mangaController.fetchLibrary(
                        showNsfwContent: settings.showNsfwContent,
                        progressStatus: librarySettings.mangaProgressStatus,
                        sortOrder: librarySettings.mangaSortOrder
                    )

                case .anime:
                    let fetchedLibrary = try await animeController.fetchLibrary(
                        showNsfwContent: settings.showNsfwContent,
                        progressStatus: librarySettings.animeProgressStatus,
                        sortOrder: librarySettings.animeSortOrder
                    )

                    let malIds = fetchedLibrary.data
                        .filter {
                            $0.node.specificStatus == .anime(.currentlyAiring)
                        }
                        .map(\.node.id)

                    if !malIds.isEmpty {
                        do {
                            let scheduleCount = try modelContext.fetchCount(
                                FetchDescriptor<AnimeSchedule>()
                            )

                            if scheduleCount == 0 || shouldRefreshAnimeSchedule {
                                let airingAnime = try await aniListController
                                    .fetchAiringAnime(malIds: malIds)

                                let syncedSchedules = try syncAnimeSchedule(
                                    with: airingAnime
                                )

                                if settings.airingNotificationsEnabled {
                                    try await AnimeNotificationManager
                                        .scheduleNotifications(
                                            for: syncedSchedules,
                                            notificationTime: settings.airingNotificationTiming,
                                            timeFormat: settings.airingNotificationTimeFormat
                                        )
                                }

                                animeScheduleLastRefresh =
                                    Date.now.timeIntervalSince1970
                            }
                        } catch {
                            print(
                                "Failed to sync anime schedules:",
                                error
                            )
                        }
                    }

                    library = fetchedLibrary
                }
            } catch {
                print("Failed to load library:", error)
            }
        }
    }
    
    private func syncAnimeSchedule(with response: AiringResponse) throws -> [AnimeSchedule] {
        guard let mediaList = response.data?.page.media else {
            return []
        }

        let existingSchedules = try modelContext.fetch(
            FetchDescriptor<AnimeSchedule>()
        )

        let schedulesByMalId = Dictionary(
            uniqueKeysWithValues: existingSchedules.map {
                ($0.malId, $0)
            }
        )

        var syncedSchedules: [AnimeSchedule] = []

        for anime in mediaList {
            guard
                let malId = anime.idMal,
                let nextEpisode = anime.nextAiringEpisode
            else {
                continue
            }

            let schedule: AnimeSchedule

            if let existingSchedule = schedulesByMalId[malId] {
                existingSchedule.englishTitle = anime.title.english
                existingSchedule.romajiTitle = anime.title.romaji
                existingSchedule.nativeTitle = anime.title.native
                existingSchedule.episodeNumber = nextEpisode.episode
                existingSchedule.airingAt = nextEpisode.airingDate

                schedule = existingSchedule
            } else {
                schedule = AnimeSchedule(
                    malId: malId,
                    englishTitle: anime.title.english,
                    romajiTitle: anime.title.romaji,
                    nativeTitle: anime.title.native,
                    episodeNumber: nextEpisode.episode,
                    airingAt: nextEpisode.airingDate
                )

                modelContext.insert(schedule)
            }

            syncedSchedules.append(schedule)
        }

        if modelContext.hasChanges {
            try modelContext.save()
        }

        return syncedSchedules
    }
    
    private var shouldRefreshAnimeSchedule: Bool {
        guard animeScheduleLastRefresh > 0 else {
            return true
        }

        let lastRefresh = Date(
            timeIntervalSince1970: animeScheduleLastRefresh
        )

        let refreshInterval: TimeInterval = 6 * 60 * 60

        return Date.now.timeIntervalSince(lastRefresh) >= refreshInterval
    }
}

#Preview {
    LibraryView()
        .environment(AppSettings())
        .environment(ToastManager())
        .environment(LibrarySettings())
}
