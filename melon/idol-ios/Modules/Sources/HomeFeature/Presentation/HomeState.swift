public struct HomeState: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        case loading
        case loaded(HomeFeed)
        case failed(message: String)
    }

    public var phase: Phase
    public var isRefreshing: Bool
    public var selectedAudienceID: String?
    public var favorites: Set<String>

    public init(
        phase: Phase = .loading,
        isRefreshing: Bool = false,
        selectedAudienceID: String? = nil,
        favorites: Set<String> = []
    ) {
        self.phase = phase
        self.isRefreshing = isRefreshing
        self.selectedAudienceID = selectedAudienceID
        self.favorites = favorites
    }
}

public enum HomeEvent: Equatable, Sendable {
    case onAppear
    case retryTapped
    case refreshPulled
    case feedLoaded(HomeFeed)
    case feedFailed(message: String)
    case audienceSelected(id: String)
    case favoriteToggled(productID: String)
    case linkTapped(HomeLink)
}

public enum HomeEffect: Equatable, Sendable {
    case loadFeed
    case open(HomeLink)
}
