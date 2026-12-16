import Arch

/// Вся логика главной — синхронная и чистая.
public struct HomeReducer: Reducer {
    public init() {}

    public func reduce(_ state: inout HomeState, _ event: HomeEvent) -> HomeEffect? {
        switch event {
        case .onAppear:
            guard case .loading = state.phase else { return nil }
            return .loadFeed

        case .retryTapped:
            state.phase = .loading
            return .loadFeed

        case .refreshPulled:
            guard !state.isRefreshing else { return nil }
            state.isRefreshing = true
            return .loadFeed

        case .feedLoaded(let feed):
            state.phase = .loaded(feed)
            state.isRefreshing = false
            if state.selectedAudienceID == nil {
                state.selectedAudienceID = feed.audiences.first?.id
            }
            return nil

        case .feedFailed(let message):
            state.isRefreshing = false
            // Неудачное обновление не прячет уже показанную ленту.
            if case .loaded = state.phase { return nil }
            state.phase = .failed(message: message)
            return nil

        case .audienceSelected(let id):
            state.selectedAudienceID = id
            return nil

        case .favoriteToggled(let productID):
            if state.favorites.remove(productID) == nil {
                state.favorites.insert(productID)
            }
            return nil

        case .linkTapped(let link):
            return .open(link)
        }
    }
}

extension HomeFeed {
    var audiences: [Audience] {
        sections.lazy.compactMap {
            if case .audiences(let audiences) = $0 { audiences } else { nil }
        }.first ?? []
    }
}
