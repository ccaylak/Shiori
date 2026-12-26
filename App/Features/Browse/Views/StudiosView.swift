import SwiftUI

struct StudiosView: View {
    
    private let tenraiStudioController = TenraiStudioController()
    
    @Environment(ResultSettings.self)
    private var resultSettings
    
    @Environment(AppSettings.self)
    private var settings
    
    @State var tenraiStudio = TenraiStudio(data: [], pagination: nil)
    @State var searchText: String = ""
    @State private var isSearchPresented = false
    
    @State var studioPage = 1
    @State var isLoading = false
    
    var body: some View {
        @Bindable
        var resultSettings = resultSettings
        
        NavigationStack {
            List {
                ForEach(tenraiStudio.data, id: \.malId) { studio in
                    NavigationLink(destination: StudioDetailsView(malId: studio.malId, initialStudio: studio)) {
                        HStack {
                            AsyncImageView(imageUrl: studio.images.jpgImage.baseImage)
                                .frame(width: CoverSize.small.size.width, height: CoverSize.small.size.width)
                                .cornerRadius(12)
                                .strokedBorder()
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(studio.englishTitle)
                                    .bold()
                                
                                Spacer()
                                
                                Label {
                                    Text("\(studio.favorites) Favorites")
                                } icon: {
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(Color.red)
                                }
                                .font(.caption)
                                .labelIconToTitleSpacingIfAvailable(3)
                                
                                Label {
                                    Text(verbatim: "\(studio.count) Anime")
                                } icon: {
                                    Image(systemName: "film.stack")
                                        .foregroundStyle(.secondary)
                                }
                                .font(.caption)
                                .labelIconToTitleSpacingIfAvailable(3)
                            }
                        }
                    }
                }
                
                if !tenraiStudio.data.isEmpty,
                   let pagination = tenraiStudio.pagination,
                   pagination.hasNextPage,
                   pagination.currentPage < pagination.lastVisiblePage
                {
                    Button{
                        Task {
                            guard !isLoading else { return  }
                            isLoading = true
                            studioPage+=1
                            do {
                                let newTenraiStudioResponse = try await tenraiStudioController.fetchAnimeStudios(
                                    searchTerm: searchText,
                                    order: resultSettings.animeStudioOption.rawValue,
                                    sort: resultSettings.animeStudioSort.rawValue,
                                    page: studioPage,
                                    apiService: .tenrai
                                )
                                
                                tenraiStudio.append(newTenraiStudioResponse.data)
                            }
                            
                            isLoading = false
                        }
                    } label: {
                        Group {
                            if isLoading {
                                ProgressView()
                            } else {
                                Text("Load more")
                            }
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                    }
                    .borderedProminentOrGlassProminent()
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .listRowInsets(EdgeInsets())
                }
            }
            .toolbar {
                ToolbarItem {
                    Menu {
                        Picker("Choose a sort option", selection: $resultSettings.animeStudioOption){
                            ForEach(StudioSortOption.allCases, id: \.self) { option in
                                Label(option.displayName, systemImage: option.icon)
                                    .tag(option)
                            }
                        }
                    } label: {
                        Image(systemName: resultSettings.animeStudioOption.icon)
                            .foregroundColor(.accentColor)
                    }
                }
                
                if #available(iOS 26.0, *) {
                    ToolbarSpacer(.fixed)
                }
                
                ToolbarItem {
                    Menu {
                        Picker("Choose a sort order", selection: $resultSettings.animeStudioSort){
                            ForEach(SortDirection.allCases, id: \.self) { direction in
                                Label(direction.displayName, systemImage: direction.icon)
                                    .tag(direction)
                            }
                        }
                    }  label: {
                        Image(systemName: resultSettings.animeStudioSort.icon)
                            .foregroundColor(.accentColor)
                    }
                }
            }
            .searchable(
                text: $searchText,
                isPresented: $isSearchPresented,
                placement: .navigationBarDrawer(displayMode: .always)
            )
            
        }
        .listRowSpacing(10)
        .contentMargins(.top, 0)
        .navigationTitle("Anime Studios")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            
            guard tenraiStudio.data.isEmpty else { return }
            
            Task {
                tenraiStudio = try await tenraiStudioController.fetchAnimeStudios(
                    searchTerm: searchText,
                    order: resultSettings.animeStudioOption.rawValue,
                    sort: resultSettings.animeStudioSort.rawValue,
                    page: studioPage,
                    apiService: .tenrai
                )
            }
        }
        .onSubmit(of: .search) {
            Task {
                tenraiStudio = try await tenraiStudioController.fetchAnimeStudios(
                    searchTerm: searchText,
                    order: resultSettings.animeStudioOption.rawValue,
                    sort: resultSettings.animeStudioSort.rawValue,
                    page: studioPage,
                    apiService: .tenrai
                )
            }
        }
        .onChange(of: isSearchPresented) { oldValue, newValue in
            guard oldValue, !newValue else { return }
            searchText = ""
            studioPage = 1

            Task {
                tenraiStudio = try await tenraiStudioController.fetchAnimeStudios(
                    searchTerm: "",
                    order: resultSettings.animeStudioOption.rawValue,
                    sort: resultSettings.animeStudioSort.rawValue,
                    page: studioPage,
                    apiService: .tenrai
                )
            }
        }
        .onChange(of: resultSettings.animeStudioOption) {
            Task {
                tenraiStudio = try await tenraiStudioController.fetchAnimeStudios(
                    searchTerm: searchText,
                    order: resultSettings.animeStudioOption.rawValue,
                    sort: resultSettings.animeStudioSort.rawValue,
                    page: studioPage,
                    apiService: .tenrai
                )
            }
        }
        .onChange(of: resultSettings.animeStudioSort) {
            Task {
                tenraiStudio = try await tenraiStudioController.fetchAnimeStudios(
                    searchTerm: searchText,
                    order: resultSettings.animeStudioOption.rawValue,
                    sort: resultSettings.animeStudioSort.rawValue,
                    page: studioPage,
                    apiService: .tenrai
                )
            }
        }
    }
    
}
