import HomeFeature
import Testing

@Suite("HomeEffectHandler")
struct HomeEffectHandlerTests {
    @Test
    func loadFeed_success_emitsFeedLoaded() async {
        let feed = HomeFeed.stub()
        let sut = await makeSUT(loader: HomeLoaderStub(result: .success(feed)))

        let events = await collect(sut.handle(.loadFeed))

        #expect(events == [.feedLoaded(feed)])
    }

    @Test
    func loadFeed_failure_emitsUserFacingMessage() async {
        let sut = await makeSUT(loader: HomeLoaderStub(result: .failure(StubError())))

        let events = await collect(sut.handle(.loadFeed))

        guard case .feedFailed(let message) = events.first else {
            Issue.record("Ожидалось событие ошибки")
            return
        }
        #expect(!message.isEmpty)
    }

    @Test
    @MainActor
    func open_forwardsLinkToRouter() async {
        let router = HomeRouterSpy()
        let sut = HomeEffectHandler(loader: HomeLoaderStub(result: .success(.stub())), router: router)

        let events = await collect(sut.handle(.open(.collection(id: "new", title: "Новинки"))))

        #expect(events.isEmpty)
        #expect(router.opened == [.collection(id: "new", title: "Новинки")])
    }

    @MainActor
    private func makeSUT(loader: HomeLoaderStub) -> HomeEffectHandler {
        HomeEffectHandler(loader: loader, router: HomeRouterSpy())
    }
}

struct StubError: Error {}

struct HomeLoaderStub: HomeFeedLoading {
    let result: Result<HomeFeed, Error>

    func loadFeed() async throws -> HomeFeed {
        try result.get()
    }
}

@MainActor
final class HomeRouterSpy: HomeRouting {
    private(set) var opened: [HomeLink] = []

    func open(_ link: HomeLink) {
        opened.append(link)
    }
}

func collect<Event>(_ stream: AsyncStream<Event>) async -> [Event] {
    var events: [Event] = []
    for await event in stream {
        events.append(event)
    }
    return events
}
