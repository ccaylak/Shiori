import SwiftUI

@MainActor
struct EditProgressView: View {
    
    let media: MediaNode
    var onOpenDetails: (() -> Void)? = nil
    let onChanged: () async throws -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings
    @Environment(ToastManager.self) private var toastManager
    
    @State private var progress: MyListStatus
    @State private var showComments: Bool
    @State private var startDate: Date?
    @State private var finishDate: Date?
    @State private var showDeleteAlert = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isSaving = false
    
    private let animeController = AnimeController()
    private let mangaController = MangaController()
    
    init(
        media: MediaNode,
        onOpenDetails: (() -> Void)? = nil,
        onChanged: @escaping () async throws -> Void
    ) {
        self.media = media
        self.onOpenDetails = onOpenDetails
        self.onChanged = onChanged
        
        let initialProgress = media.getMyListStatus
        _progress = State(initialValue: initialProgress)
        _showComments = State(initialValue: !initialProgress.userComments.isEmpty)
        _startDate = State(initialValue: initialProgress.startDateValue.isEmpty
            ? nil : Date.from(initialProgress.startDateValue))
        _finishDate = State(initialValue: initialProgress.finishDateValue.isEmpty
            ? nil : Date.from(initialProgress.finishDateValue))
    }
    
    private var isManga: Bool {
        media.isMangaOrAnime == .manga
    }
    
    private var canRewatch: Bool {
        !isManga &&
        progress.progressStatus == ProgressStatus.Anime.completed.rawValue &&
        (
            progress.rewatching ||
            (media.episodes > 0 && progress.watchedEpisodes == media.episodes)
        )
    }
    
    private var canReread: Bool {
        isManga &&
        progress.progressStatus == ProgressStatus.Manga.completed.rawValue &&
        (
            progress.rereading ||
            (media.chapters > 0 && progress.readChapters == media.chapters) ||
            (media.volumes > 0 && progress.readVolumes == media.volumes)
        )
    }
    
    private var sheetDetent: PresentationDetent {
        var height: CGFloat = 0.5

        if onOpenDetails != nil {
            height += 0.1
        }

        if canRewatch || canReread {
            height += 0.17
        }

        if settings.advancedMode {
            height += 0.2
        }

        return .fraction(height)
    }
    
    var body: some View {
        NavigationStack {
            List {
                if let onOpenDetails {
                    coverSection(onOpenDetails: onOpenDetails)
                }
                
                progressSection
                
                if canRewatch || canReread {
                    repeatSection
                }
                
                if settings.advancedMode {
                    prioritySection
                    commentsSection
                    datesSection
                }
            }
            .disabled(isSaving)
            .scrollContentBackground(.hidden)
            .contentMargins(.top, onOpenDetails != nil ? 0 : nil)
            .padding(.horizontal)
            .scrollIndicators(.hidden)
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    if #available(iOS 26, *) {
                        Button(role: .confirm) {
                            Task { await saveOrDelete(deleting: false) }
                        }
                        .tint(Color.getByColorString(settings.accentColor.rawValue))
                        .disabled(isSaving)
                    } else {
                        Button("Save") {
                            Task { await saveOrDelete(deleting: false) }
                        }
                        .foregroundStyle(Color.getByColorString(settings.accentColor.rawValue))
                        .disabled(isSaving)
                    }
                }
                
                ToolbarItem(placement: .cancellationAction) {
                    if #available(iOS 26, *) {
                        Button(role: .destructive) {
                            showDeleteAlert = true
                        }
                        .disabled(isSaving)
                    } else {
                        Button(role: .destructive) {
                            showDeleteAlert = true
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(.red)
                        }
                        .disabled(isSaving)
                    }
                }
            }
            .alert("Remove Entry", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) {
                    Task { await saveOrDelete(deleting: true) }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Do you really want to remove \(media.preferredTitle) from your library?")
            }
            .alert("Unable to Update Entry", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
        .presentationDetents([sheetDetent])
        .presentationBackgroundInteraction(.disabled)
        .presentationDragIndicator(.visible)
        .presentationBackground(.regularMaterial)
        .interactiveDismissDisabled(isSaving)
    }
    
    private var navigationTitle: String {
        if onOpenDetails != nil {
            return media.preferredTitle
        }
        
        return isManga
            ? String(localized: "Edit Reading Progress")
            : String(localized: "Edit Watch Progress")
    }
    
    private func coverSection(onOpenDetails: @escaping () -> Void) -> some View {
        Section {
            Button(action: onOpenDetails) {
                AsyncImageView(imageUrl: media.mainPicture.largeUrl)
                    .frame(width: CoverSize.large.size.width, height: CoverSize.large.size.height)
                    .cornerRadius(12)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: "arrow.up.forward.square.fill")
                            .foregroundStyle(.primary)
                            .padding(6)
                            .glassEffectOrMaterial()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .buttonStyle(.plain)
            .listRowBackground(Color.clear)
        }
        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
    }
    
    private var progressSection: some View {
        Section {
            if isManga {
                Picker("Progress", selection: $progress.progressStatus) {
                    ForEach(
                        [ProgressStatus.Manga.completed, .reading, .dropped, .onHold, .planToRead],
                        id: \.self
                    ) { status in
                        Text(status.displayName).tag(status.rawValue)
                    }
                }
            } else {
                Picker("Progress", selection: $progress.progressStatus) {
                    ForEach(
                        [ProgressStatus.Anime.completed, .watching, .dropped, .onHold, .planToWatch],
                        id: \.self
                    ) { status in
                        Text(status.displayName).tag(status.rawValue)
                    }
                }
            }
            
            Picker("Rating", selection: $progress.score) {
                ForEach(0...10, id: \.self) { rating in
                    if let ratingValue = RatingValues(rawValue: rating) {
                        Text(ratingValue.displayName).tag(rating)
                    }
                }
            }
            
            if isManga {
                if settings.mangaFormat == .chapter || settings.mangaFormat == .both {
                    progressPicker("Chapter", value: $progress.readChapters, total: media.chapters)
                }
                
                if settings.mangaFormat == .volume || settings.mangaFormat == .both {
                    progressPicker("Volume", value: $progress.readVolumes, total: media.volumes)
                }
            } else {
                if media.episodes == 1 {
                    Toggle("Watched", isOn: Binding(
                        get: { progress.watchedEpisodes == 1 },
                        set: { progress.watchedEpisodes = $0 ? 1 : 0 }
                    ))
                    .toggleStyle(.switch)
                } else {
                    progressPicker("Episode", value: $progress.watchedEpisodes, total: media.episodes)
                }
            }
        }
    }
    
    @ViewBuilder
    private func progressPicker(_ title: LocalizedStringKey, value: Binding<Int>, total: Int) -> some View {
        if total > 0 {
            Picker(selection: value) {
                ForEach(0...total, id: \.self) { number in
                    Text(number, format: .number).tag(number)
                }
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                    Text(verbatim: "\(value.wrappedValue)/\(total)")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                        .fontWeight(.bold)
                }
            }
        } else {
            NumberPicker(title: title, value: value)
        }
    }
    
    private var repeatSection: some View {
        Section {
            if canReread {
                Toggle("Rereading", isOn: $progress.rereading)
                    .toggleStyle(.switch)
                    .onChange(of: progress.rereading) { _, newValue in
                        if newValue {
                            progress.readChapters = 0
                            progress.readVolumes = 0
                        }
                    }

                NumberPicker(
                    title: "Rereads",
                    value: $progress.rereadTimes
                )
            }

            if canRewatch {
                Toggle("Rewatching", isOn: $progress.rewatching)
                    .toggleStyle(.switch)
                    .onChange(of: progress.rewatching) { _, newValue in
                        if newValue {
                            progress.watchedEpisodes = 0
                        }
                    }

                NumberPicker(
                    title: "Rewatches",
                    value: $progress.rewatchTimes
                )
            }
        }
    }
    
    private var prioritySection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Priority")
                Picker("Priority", selection: $progress.priority) {
                    ForEach(PriorityValues.allCases, id: \.self) { priority in
                        Text(priority.displayName).tag(priority.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        }
    }
    
    private var commentsSection: some View {
        Section {
            Button {
                withAnimation {
                    showComments.toggle()
                    if !showComments {
                        progress.userComments = ""
                    }
                }
            } label: {
                Label {
                    Text(showComments ? "Clear Notes" : "Add Notes")
                } icon: {
                    Image(systemName: showComments ? "minus.circle.fill" : "plus.circle.fill")
                        .symbolRenderingMode(.monochrome)
                        .foregroundStyle(showComments ? Color.red : Color.getByColorString(settings.accentColor.rawValue))
                }
            }
            .buttonStyle(.plain)
            
            if showComments {
                TextField("Comments", text: $progress.userComments)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
    
    private var datesSection: some View {
        Section {
            dateRow("Start Date", add: "Add Start Date", clear: "Clear Start Date", date: $startDate)
            dateRow("Finish Date", add: "Add Finish Date", clear: "Clear Finish Date", date: $finishDate)
        }
    }
    
    @ViewBuilder
    private func dateRow(
        _ title: LocalizedStringKey,
        add: LocalizedStringKey,
        clear: LocalizedStringKey,
        date: Binding<Date?>
    ) -> some View {
        Button {
            withAnimation {
                date.wrappedValue = date.wrappedValue == nil ? Date() : nil
            }
        } label: {
            Label {
                Text(date.wrappedValue == nil ? add : clear)
            } icon: {
                Image(systemName: date.wrappedValue == nil ? "calendar.badge.plus" : "calendar.badge.minus")
                    .foregroundStyle(date.wrappedValue == nil
                        ? Color.getByColorString(settings.accentColor.rawValue) : Color.red)
            }
        }
        .buttonStyle(.plain)
        
        if date.wrappedValue != nil {
            DatePicker(
                title,
                selection: Binding(
                    get: { date.wrappedValue ?? Date() },
                    set: { date.wrappedValue = $0 }
                ),
                displayedComponents: .date
            )
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }
    
    private func saveOrDelete(deleting: Bool) async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        
        do {
            if deleting {
                if isManga {
                    try await mangaController.deleteEntry(id: media.id)
                } else {
                    try await animeController.deleteEntry(id: media.id)
                }
                toastManager.showRemovedToast = true
                Metrics.entryAction(.deleted, format: media.isMangaOrAnime, mediaType: media.specificMediaType)
            } else {
                if isManga {
                    try await mangaController.saveProgress(
                        id: media.id,
                        status: progress.progressStatus,
                        score: progress.score,
                        chapters: progress.readChapters,
                        volumes: progress.readVolumes,
                        comments: progress.userComments,
                        startDate: startDate,
                        finishDate: finishDate,
                        isRereading: progress.rereading,
                        rereads: progress.rereadTimes
                    )
                } else {
                    try await animeController.saveProgress(
                        id: media.id,
                        status: progress.progressStatus,
                        score: progress.score,
                        episodes: progress.watchedEpisodes,
                        comments: progress.userComments,
                        startDate: startDate,
                        finishDate: finishDate,
                        isRewatching: progress.rewatching,
                        rewatches: progress.rewatchTimes
                    )
                }
                toastManager.showUpdatedToast = true
                Metrics.entryAction(.updated, format: media.isMangaOrAnime, mediaType: media.specificMediaType)
            }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            return
        }
        
        do {
            try await onChanged()
        } catch {
            print("Failed to refresh after editing entry:", error)
        }
        dismiss()
    }
}
