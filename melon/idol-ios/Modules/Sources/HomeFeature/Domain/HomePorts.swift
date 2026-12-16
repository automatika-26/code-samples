/// Порты главной. Ими владеет фича, а реализации живут снаружи:
/// загрузку и навигацию подключает composition root через адаптеры.
public protocol HomeFeedLoading: Sendable {
    func loadFeed() async throws -> HomeFeed
}

@MainActor
public protocol HomeRouting: AnyObject, Sendable {
    func open(_ link: HomeLink)
}
