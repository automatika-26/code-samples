import Observation

/// Хранилище состояния экрана для SwiftUI.
///
/// Экран видит только `State` и `Event`: конкретные `Reducer` и
/// `EffectHandler` стираются в инициализаторе, поэтому View не зависит от
/// реализации и в превью получает хранилище с заглушками.
@MainActor
@Observable
public final class ViewStore<State: Sendable, Event: Sendable> {
    public private(set) var state: State

    @ObservationIgnored
    private let process: @MainActor (inout State, Event) -> AsyncStream<Event>?

    public init<R: Reducer, H: EffectHandler>(
        initial state: State,
        reducer: R,
        effectHandler: H
    ) where R.State == State, R.Event == Event, H.Event == Event, H.Effect == R.Effect {
        self.state = state
        self.process = { state, event in
            reducer.reduce(&state, event).map(effectHandler.handle)
        }
    }

    /// Передаёт событие в Reducer и запускает эффект, если он нужен.
    /// Возвращает задачу эффекта — тесты дожидаются её через `await task?.value`.
    @discardableResult
    public func send(_ event: Event) -> Task<Void, Never>? {
        guard let events = process(&state, event) else { return nil }
        return Task { [weak self] in
            for await next in events {
                guard let self, !Task.isCancelled else { return }
                await self.send(next)?.value
            }
        }
    }
}
