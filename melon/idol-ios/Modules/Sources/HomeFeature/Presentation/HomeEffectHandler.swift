import Arch

public struct HomeEffectHandler: EffectHandler {
    private let loader: any HomeFeedLoading
    private let router: any HomeRouting

    public init(loader: any HomeFeedLoading, router: any HomeRouting) {
        self.loader = loader
        self.router = router
    }

    public func handle(_ effect: HomeEffect) -> AsyncStream<HomeEvent> {
        switch effect {
        case .loadFeed:
            .single { [loader] in
                do {
                    return .feedLoaded(try await loader.loadFeed())
                } catch is CancellationError {
                    return nil
                } catch {
                    return .feedFailed(message: "Не удалось загрузить витрину. Проверьте соединение и попробуйте ещё раз.")
                }
            }

        case .open(let link):
            .fireAndForget { [router] in
                await router.open(link)
            }
        }
    }
}
