import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:udf/udf.dart';

void main() {
  group('Store', () {
    test('применяет reducer и публикует новое состояние', () {
      final sut = makeSut();

      sut.store.send(const Add(2));

      expect(sut.store.state.value, 2);
    });

    test('передаёт эффект обработчику, а его событие снова проходит через reducer', () async {
      final sut = makeSut();

      sut.store.send(const AddLater(5));
      expect(sut.handler.received, [const Delay(5)]);
      sut.handler.complete();
      await pumpEventQueue();

      expect(sut.store.state.value, 5);
    });

    test('после dispose события от эффектов отбрасываются', () async {
      final sut = makeSut();

      sut.store.send(const AddLater(5));
      sut.store.dispose();
      sut.handler.complete();
      await pumpEventQueue();

      expect(sut.handler.received, hasLength(1));
    });
  });
}

({Store<int, CounterEvent, Delay> store, SpyEffectHandler handler}) makeSut() {
  final handler = SpyEffectHandler();
  final store = Store<int, CounterEvent, Delay>(
    initial: 0,
    reducer: const CounterReducer(),
    effectHandler: handler,
  );
  return (store: store, handler: handler);
}

sealed class CounterEvent {
  const CounterEvent();
}

final class Add extends CounterEvent {
  const Add(this.value);
  final int value;
}

final class AddLater extends CounterEvent {
  const AddLater(this.value);
  final int value;
}

final class Delay {
  const Delay(this.value);
  final int value;

  @override
  bool operator ==(Object other) => other is Delay && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

final class CounterReducer implements Reducer<int, CounterEvent, Delay> {
  const CounterReducer();

  @override
  (int, Delay?) reduce(int state, CounterEvent event) => switch (event) {
    Add(:final value) => (state + value, null),
    AddLater(:final value) => (state, Delay(value)),
  };
}

final class SpyEffectHandler implements EffectHandler<Delay, CounterEvent> {
  final received = <Delay>[];
  final _gate = Completer<void>();

  void complete() => _gate.complete();

  @override
  Future<void> handle(Delay effect, Dispatch<CounterEvent> dispatch) async {
    received.add(effect);
    await _gate.future;
    dispatch(Add(effect.value));
  }
}
