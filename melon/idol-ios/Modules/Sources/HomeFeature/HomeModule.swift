import Arch

public typealias HomeStore = ViewStore<HomeState, HomeEvent>

/// Точка сборки фичи: принимает порты, возвращает готовое хранилище экрана.
public enum HomeModule {
    @MainActor
    public static func makeStore(
        loader: any HomeFeedLoading,
        router: any HomeRouting,
        decorate: (HomeReducer) -> any Reducer<HomeState, HomeEvent, HomeEffect> = { $0 }
    ) -> HomeStore {
        HomeStore(
            initial: HomeState(),
            reducer: decorate(HomeReducer()),
            effectHandler: HomeEffectHandler(loader: loader, router: router)
        )
    }
}
