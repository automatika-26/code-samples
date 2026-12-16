import HomeFeature
import Testing

@Suite("HomeReducer")
struct HomeReducerTests {
    private let sut = HomeReducer()

    @Test
    func onAppear_whileLoading_requestsFeed() {
        var state = HomeState()

        let effect = sut.reduce(&state, .onAppear)

        #expect(effect == .loadFeed)
    }

    @Test
    func onAppear_whenLoaded_doesNotReload() {
        var state = HomeState(phase: .loaded(.stub()))

        let effect = sut.reduce(&state, .onAppear)

        #expect(effect == nil)
    }

    @Test
    func feedLoaded_showsFeed_andSelectsFirstAudience() {
        var state = HomeState()
        let feed = HomeFeed.stub()

        _ = sut.reduce(&state, .feedLoaded(feed))

        #expect(state.phase == .loaded(feed))
        #expect(state.selectedAudienceID == "women")
    }

    @Test
    func feedLoaded_keepsAudienceChosenByUser() {
        var state = HomeState(selectedAudienceID: "men")

        _ = sut.reduce(&state, .feedLoaded(.stub()))

        #expect(state.selectedAudienceID == "men")
    }

    @Test
    func feedFailed_onFirstLoad_showsError() {
        var state = HomeState()

        _ = sut.reduce(&state, .feedFailed(message: "offline"))

        #expect(state.phase == .failed(message: "offline"))
    }

    @Test
    func feedFailed_duringRefresh_keepsShownFeed() {
        let feed = HomeFeed.stub()
        var state = HomeState(phase: .loaded(feed))
        _ = sut.reduce(&state, .refreshPulled)

        _ = sut.reduce(&state, .feedFailed(message: "offline"))

        #expect(state.phase == .loaded(feed))
        #expect(state.isRefreshing == false)
    }

    @Test
    func refreshPulled_twice_requestsFeedOnce() {
        var state = HomeState(phase: .loaded(.stub()))

        let first = sut.reduce(&state, .refreshPulled)
        let second = sut.reduce(&state, .refreshPulled)

        #expect(first == .loadFeed)
        #expect(second == nil)
    }

    @Test
    func retryTapped_returnsToLoading() {
        var state = HomeState(phase: .failed(message: "offline"))

        let effect = sut.reduce(&state, .retryTapped)

        #expect(state.phase == .loading)
        #expect(effect == .loadFeed)
    }

    @Test
    func favoriteToggled_addsThenRemoves() {
        var state = HomeState()

        _ = sut.reduce(&state, .favoriteToggled(productID: "ID1"))
        #expect(state.favorites == ["ID1"])

        _ = sut.reduce(&state, .favoriteToggled(productID: "ID1"))
        #expect(state.favorites.isEmpty)
    }

    @Test
    func linkTapped_opensLink() {
        var state = HomeState()

        let effect = sut.reduce(&state, .linkTapped(.product(id: "ID1")))

        #expect(effect == .open(.product(id: "ID1")))
    }
}

extension HomeFeed {
    static func stub() -> HomeFeed {
        HomeFeed(sections: [
            .audiences([Audience(id: "women", title: "Женщинам"), Audience(id: "men", title: "Мужчинам")]),
            .productRail(ProductRailSection(
                id: "new",
                title: "Новинки",
                subtitle: nil,
                products: [HomeProduct(id: "ID1", name: "Платье", imageURL: nil, price: 100, oldPrice: nil, discountPercent: nil, tag: nil)],
                allLink: nil
            )),
        ])
    }
}
