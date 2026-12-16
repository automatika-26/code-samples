import Arch
import Testing

@MainActor
@Suite("ViewStore")
struct ViewStoreTests {
    @Test
    func send_eventWithoutEffect_updatesStateSynchronously() {
        let sut = makeSUT()

        let task = sut.send(.increment)

        #expect(sut.state == 1)
        #expect(task == nil)
    }

    @Test
    func send_eventWithEffect_feedsEffectResultBackIntoReducer() async {
        let handler = EffectHandlerSpy(reply: .increment)
        let sut = makeSUT(handler: handler)

        await sut.send(.load)?.value

        #expect(handler.receivedEffects == [.fetch])
        #expect(sut.state == 1)
    }

    @Test
    func send_effectWithoutReply_keepsState() async {
        let sut = makeSUT(handler: EffectHandlerSpy(reply: nil))

        await sut.send(.load)?.value

        #expect(sut.state == 0)
    }

    @Test
    func loggingReducer_logsEventAndEffect_withoutChangingBehaviour() {
        let log = LogSpy()
        var state = 0

        let effect = CounterReducer().logged(as: "Counter", log: log.append).reduce(&state, .load)

        #expect(effect == .fetch)
        #expect(state == 0)
        #expect(log.lines == ["[Counter] load → fetch"])
    }

    // MARK: Helpers

    private func makeSUT(handler: EffectHandlerSpy = EffectHandlerSpy(reply: nil)) -> ViewStore<Int, CounterEvent> {
        ViewStore(initial: 0, reducer: CounterReducer(), effectHandler: handler)
    }
}

enum CounterEvent: Equatable, Sendable {
    case increment
    case load
}

enum CounterEffect: Equatable, Sendable {
    case fetch
}

struct CounterReducer: Reducer {
    func reduce(_ state: inout Int, _ event: CounterEvent) -> CounterEffect? {
        switch event {
        case .increment:
            state += 1
            return nil
        case .load:
            return .fetch
        }
    }
}

final class EffectHandlerSpy: EffectHandler, @unchecked Sendable {
    private let reply: CounterEvent?
    private(set) var receivedEffects: [CounterEffect] = []

    init(reply: CounterEvent?) {
        self.reply = reply
    }

    func handle(_ effect: CounterEffect) -> AsyncStream<CounterEvent> {
        receivedEffects.append(effect)
        let reply = reply
        return .single { reply }
    }
}

final class LogSpy: @unchecked Sendable {
    private(set) var lines: [String] = []

    func append(_ line: String) {
        lines.append(line)
    }
}
