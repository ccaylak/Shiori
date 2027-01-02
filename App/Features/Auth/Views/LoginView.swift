import SwiftUI
import AuthenticationServices
import TelemetryDeck
import SwiftData

struct LoginView: View {
    @AppStorage("animeScheduleLastRefresh")
    private var animeScheduleLastRefresh: Double = 0
    
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession
    
    private var userController = UserController()
    private var malService: MALService = .shared
    private let authService = MALAuthService.shared
    
    @StateObject private var tokenHandler: TokenHandler = .shared
    
    @State private var code: String = ""
    @State private var codeChallenge: String = ""
    
    @State private var user: User?
    
    @State private var isAuthenticating: Bool = false
    
    @State private var showLogoutConfirmationDialog: Bool = false
    
    @Environment(ToastManager.self)
    private var toastManager
    
    @Environment(AppSettings.self)
    private var settings
    
    @Environment(\.modelContext)
    private var modelContext
    
    private func clearAnimeSchedule() throws {
        let schedules = try modelContext.fetch(
            FetchDescriptor<AnimeSchedule>()
        )

        for schedule in schedules {
            modelContext.delete(schedule)
        }

        try modelContext.save()

        animeScheduleLastRefresh = 0
    }
    
    private func loadProfile() async {
        guard tokenHandler.isAuthenticated else { return }

        toastManager.isLoading = true
        defer { toastManager.isLoading = false }

        do {
            let fetchedUser = try await userController.fetchUserProfile()
            user = fetchedUser

        } catch {
            print("Failed to load profile data:", error)
        }
    }
    
    private var birthdateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let date = formatter.date(from: user?.birthday ?? "")
        return date?.formatted(.dateTime.day().month().year()) ?? "–"
    }

    private var joinDateText: String {
        let iso = ISO8601DateFormatter()
        guard let date = iso.date(from: user?.joinedAt ?? "") else { return "–" }
        return date.formatted(.dateTime.day().month().year())
    }

    
    var body: some View {
        NavigationStack {
            VStack (alignment: .leading, spacing: 30) {
                if tokenHandler.isAuthenticated {
                    Form {
                        if let username = user?.name {
                           VStack {
                               AsyncImageView(imageUrl: user?.pictureUrl ?? "")
                                   .frame(
                                    width: CoverSize.medium.size.width,
                                          height: CoverSize.small.size.height
                                   )
                                   .cornerRadius(12)
                                   .strokedBorder()
                               
                               Text(username)
                                   .font(.title2)
                                   .bold()
                           }
                           .listRowBackground(Color.clear)
                           .frame(maxWidth: .infinity, alignment: .center)
                           .listRowInsets(EdgeInsets())
                        }
                        Section {
                            LabeledContent {
                                Text(birthdateText)
                                .foregroundStyle(.primary)
                            } label: {
                                Label {
                                    Text("Birthdate")
                                } icon: {
                                    Image(systemName: "calendar")
                                }
                            }
                            .foregroundStyle(.secondary)
                            
                            if let gender = user?.gender {
                                LabeledContent {
                                    Text(Gender(rawValue: gender)?.displayName ?? String(localized: "Not specified"))
                                        .foregroundStyle(.primary)
                                } label: {
                                    Label {
                                        Text("Gender")
                                    } icon: {
                                        Image(systemName: "person.fill")
                                    }
                                }
                                .foregroundStyle(.secondary)
                            }
                            
                            LabeledContent {
                                Text(joinDateText)
                                .foregroundStyle(.primary)
                            } label: {
                                Label {
                                    Text("Join date")
                                } icon: {
                                    Image(systemName: "calendar.and.person")
                                }
                            }
                            .foregroundStyle(.secondary)
                            
                            if let location = user?.location, !location.isEmpty {
                                LabeledContent {
                                    Text(location)
                                        .foregroundStyle(.primary)
                                } label: {
                                    Label {
                                        Text("Location")
                                    } icon: {
                                        Image(systemName: "mappin.and.ellipse")
                                    }
                                }
                                .foregroundStyle(.secondary)
                            }
                        }
                        
                        if let statistics = user?.animeStatistics {
                            Section {
                                HStack(spacing: 0) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "rectangle.stack.fill")
                                            .font(.body)
                                            .foregroundStyle(.indigo)

                                        Text(statistics.numItems, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Total Anime")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(spacing: 4) {
                                        Image(systemName: "tv")
                                            .font(.body)
                                            .foregroundStyle(.blue)

                                        Text(statistics.numEpisodes, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Episodes")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(spacing: 4) {
                                        Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")
                                            .font(.body)
                                            .foregroundStyle(Color.accentColor)

                                        Text(statistics.numTimesRewatched, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Rewatches")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }

                                ForEach(
                                    ProgressStatus.Anime.allCases.filter { $0 != .all },
                                    id: \.self
                                ) { status in
                                    LabeledContent {
                                        Text(statistics.count(for: .anime(status)), format: .number)
                                            .foregroundStyle(.secondary)
                                    } label: {
                                        Label {
                                            Text(status.displayName)
                                        } icon: {
                                            status.libraryIcon
                                        }
                                    }
                                }
                            } header: {
                                Label("Anime Statistics", systemImage: "tv")
                            }
                        }
                        
                        if let statistics = user?.mangaStatistics {
                            Section {
                                HStack(spacing: 0) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "rectangle.stack.fill")
                                            .font(.body)
                                            .foregroundStyle(.indigo)

                                        Text(statistics.numItems, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Total Manga")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(spacing: 4) {
                                        Image(systemName: "book.pages")
                                            .font(.body)
                                            .foregroundStyle(.blue)

                                        Text(statistics.numEpisodes, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Chapters")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)

                                    VStack(spacing: 4) {
                                        Image(systemName: "arrow.trianglehead.2.clockwise.rotate.90")
                                            .font(.body)
                                            .foregroundStyle(Color.accentColor)

                                        Text(statistics.numTimesRewatched, format: .number)
                                            .font(.body.weight(.medium))

                                        Text("Rereads")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }

                                ForEach(
                                    ProgressStatus.Manga.allCases.filter { $0 != .all },
                                    id: \.self
                                ) { status in
                                    LabeledContent {
                                        Text(statistics.count(for: .manga(status)), format: .number)
                                            .foregroundStyle(.secondary)
                                    } label: {
                                        Label {
                                            Text(status.displayName)
                                        } icon: {
                                            status.libraryIcon
                                        }
                                    }
                                }
                            } header: {
                                Label("Manga Statistics", systemImage: "character.book.closed.ja")
                            }
                        }
                    }
                    .onAppear {
                        Task {
                            await loadProfile()
                        }
                    }
                }
                
                if !tokenHandler.isAuthenticated {
                    VStack(spacing: 20) {
                        GroupBox {
                            Text("Log in with your MyAnimeList account to track your Anime and Manga progress, rate titles, and access personalized features.")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)
                        } label: {
                            Label("Info", systemImage: "info.circle")
                                .font(.headline)
                        }
                        
                        Button {
                            Task {
                                isAuthenticating = true
                                defer { isAuthenticating = false }
                                
                                do {
                                    guard let loginURL = authService.generateLoginURL() else { return }
                                    
                                    let callbackURL = try await webAuthenticationSession.authenticate(
                                        using: loginURL,
                                        callbackURLScheme: "yourapp",
                                        preferredBrowserSession: .shared
                                    )
                                    
                                    let tokenResponse = try await authService.exchangeCode(from: callbackURL)
                                    tokenHandler.setTokens(from: tokenResponse)
                                } catch {
                                    print("Authentication failed: \(error)")
                                }
                            }
                        } label: {
                            HStack(alignment: .center) {
                                Text("Log in with")
                                    .fontWeight(.semibold)
                                
                                Image("mal_logo")
                                    .resizable()
                                    .scaledToFit()
                                    .foregroundStyle(Color.white)
                                    .frame(height: 16)
                            }
                        }
                        .borderedProminentOrGlassProminent()
                        .disabled(isAuthenticating)
                        .overlay {
                            if isAuthenticating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                        
                        Text("To use these features, you can create an account at MyAnimeList.net.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                }
            }
            .noScrollEdgeEffect()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle(
                tokenHandler.isAuthenticated
                    ? Text(verbatim: "")
                    : Text("Login")
            )
            .navigationBarTitleDisplayMode(tokenHandler.isAuthenticated ? .inline : .large)
            .toolbar {
                ToolbarItem {
                    if tokenHandler.isAuthenticated, let profileName = user?.name,
                       let url = URL(string: "https://myanimelist.net/profile/\(profileName)") {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(.accentColor)
                        }
                    }
                }
                
                if #available(iOS 26.0, *) {
                    ToolbarSpacer(.fixed)
                }
                
                ToolbarItem {
                    NavigationLink {
                        SettingsView()
                            .trackNavigation(path: "settings")
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.accentColor)
                    }
                }
                
                if tokenHandler.isAuthenticated {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            showLogoutConfirmationDialog = true
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .foregroundColor(.accentColor)
                        }
                        .confirmationDialog(
                            Text("Do you really want to logout of your MAL-Account?"),
                            isPresented: $showLogoutConfirmationDialog,
                            titleVisibility: .visible,
                            actions: {
                                Button("Yes", role: .destructive) {
                                    Task {
                                        do {
                                            await AnimeNotificationManager.cancelNotifications()
                                            try clearAnimeSchedule()
                                            tokenHandler.revokeTokens()
                                        } catch {
                                            print("Failed to clear logout data:", error)
                                        }
                                    }
                                }
                                Button("Cancel", role: .cancel) {}
                            }
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
