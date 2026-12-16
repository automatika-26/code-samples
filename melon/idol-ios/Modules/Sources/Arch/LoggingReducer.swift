/// Декоратор: пишет в лог каждое событие и запрошенный эффект,
/// не меняя поведение исходного Reducer.
public struct LoggingReducer<Base: Reducer>: Reducer {
    public typealias State = Base.State
    public typealias Event = Base.Event
    public typealias Effect = Base.Effect

    private let base: Base
    private let name: String
    private let log: @Sendable (String) -> Void

    public init(_ base: Base, name: String, log: @escaping @Sendable (String) -> Void) {
        self.base = base
        self.name = name
        self.log = log
    }

    public func reduce(_ state: inout State, _ event: Event) -> Effect? {
        let effect = base.reduce(&state, event)
        log("[\(name)] \(event) → \(effect.map { "\($0)" } ?? "—")")
        return effect
    }
}

public extension Reducer {
    func logged(as name: String, log: @escaping @Sendable (String) -> Void) -> LoggingReducer<Self> {
        LoggingReducer(self, name: name, log: log)
    }
}
