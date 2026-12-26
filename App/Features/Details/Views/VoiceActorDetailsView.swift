import SwiftUI

struct VoiceActorDetailsView: View {
    
    let id: Int
    let language: String
    let image: String
    let name: String
    
    @State private var details: TenraiPerson? = nil
    @State private var isDescriptionExpanded = false
    
    @Environment(ToastManager.self)
    private var toastManager
    
    @Environment(AppSettings.self)
    private var settings
    
    let tenraiPersonFullController = TenraiPersonController()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(alignment: .top, spacing: 8) {
                    AsyncImageView(imageUrl: image)
                        .frame(width: CoverSize.large.size.width, height: CoverSize.large.size.height)
                        .cornerRadius(12)
                        .strokedBorder()
                    VStack(alignment: .leading, spacing: 10) {
                        if let favorites = details?.data.favorites, favorites > 0 {
                            Label {
                                Text("\(favorites) Favorites")
                                    .foregroundStyle(.secondary)
                            } icon: {
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(Color.red)
                            }
                            .font(.caption)
                        }
                        if let birthDate = details?.data.birthday,
                           !birthDate.isEmpty,
                           let formattedDate = formattedBirthDate(from: birthDate) {
                            Label(formattedDate, systemImage: "birthday.cake")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(details?.data.about ?? "")
                                .font(.subheadline)
                                .lineLimit(9)
                                .truncationMode(.tail)
                            Button(isDescriptionExpanded ? "Show less" : "Show more") {
                                isDescriptionExpanded.toggle()
                            }
                            .font(.caption)
                            .sheet(isPresented: $isDescriptionExpanded) {
                                ScrollView {
                                    VStack(alignment: .leading) {
                                        Text(details?.data.about ?? "")
                                            .font(.subheadline)
                                    }
                                    .padding()
                                    .presentationDetents([.large, .medium])
                                    .presentationBackgroundInteraction(.automatic)
                                }
                                .scrollIndicators(.automatic)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(maxHeight: CoverSize.large.size.height)
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Characters")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHGrid(
                            rows: Array(
                                repeating: GridItem(
                                    .fixed(CoverSize.small.size.height + 12),
                                    spacing: 10
                                ),
                                count: 3
                            ),
                            spacing: 10
                        ) {
                            ForEach(details?.data.voices ?? []) { voiceactor in
                                HStack(spacing: 12) {
                                    NavigationLink(destination: CharacterDetailsView(
                                        characterData: MetaData(
                                            malId: voiceactor.character.malId,
                                            name: voiceactor.character.name ?? "",
                                            images: voiceactor.character.images
                                        ),
                                        role: voiceactor.role
                                    )) {
                                        AsyncImageView(imageUrl: voiceactor.character.images.jpgImage.baseImage)
                                            .frame(width: CoverSize.small.size.width, height: CoverSize.small.size.height)
                                            .cornerRadius(12)
                                            .strokedBorder()
                                    }
                                    .buttonStyle(.plain)

                                    VStack(spacing: 4) {
                                        Text("As \(Text(voiceactor.character.preferredName(format: settings.nameFormat)).fontWeight(.semibold).foregroundColor(.primary))")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.leading)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.top)

                                        Spacer(minLength: 4)

                                        Text("in \(Text(voiceactor.anime.title ?? "").foregroundColor(.primary))")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(2)
                                            .multilineTextAlignment(.trailing)
                                            .frame(maxWidth: .infinity, alignment: .trailing)
                                            .padding(.bottom)
                                    }
                                    .frame(height: CoverSize.small.size.height)

                                    NavigationLink(destination: DetailsView(
                                        media: MediaNode(
                                            id: voiceactor.anime.malId,
                                            title: voiceactor.anime.title ?? "",
                                            mainPicture: Picture(
                                                large: voiceactor.anime.images.jpgImage.largeImage,
                                                medium: voiceactor.anime.images.jpgImage.baseImage
                                            ),
                                            mediaType: "tv"
                                        )
                                    )) {
                                        AsyncImageView(imageUrl: voiceactor.anime.images.jpgImage.baseImage)
                                            .frame(width: CoverSize.small.size.width, height: CoverSize.small.size.height)
                                            .cornerRadius(12)
                                            .strokedBorder()
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(8)
                                .background(
                                    Color(uiColor: .secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                                .strokedBorder()
                                .containerRelativeFrame(.horizontal) { width, _ in
                                    width - 32
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                }
            }
        }
        .toolbar {
            if let url = URL(string: "https://myanimelist.net/people/\(id)") {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ShareLink(item: url) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
        .noScrollEdgeEffect()
        .background(Color(.systemGroupedBackground))
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.large)
        .navigationSubtitleIfAvailable(details == nil ? "\u{00A0}" : details?.data.kanjiName)
        .onAppear {
            
            Task {
                toastManager.isLoading = true
                defer { toastManager.isLoading = false }
                
                do {
                    details = try await tenraiPersonFullController.fetchPersonFull(id: id, apiService: .tenrai)
                } catch {
                    print("Failed to load voice actor details:", error)
                }
            }
            
        }
    }
    
    func formattedBirthDate(from isoDateString: String) -> String? {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withFullDate]
        
        guard let date = isoFormatter.date(from: isoDateString) else {
            return nil
        }
        
        let displayFormatter = DateFormatter()
        displayFormatter.locale = Locale.current
        displayFormatter.dateFormat = "dd.MM.yyyy"
        
        return displayFormatter.string(from: date)
    }
}
