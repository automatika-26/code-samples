import 'dart:async';

import 'package:flutter/foundation.dart';

import 'reducer.dart';

/// Хранит состояние экрана и прогоняет события через [Reducer].
///
/// Зависит только от `foundation.dart`: Store не знает о виджетах,
/// поэтому проверяется без отрисовки.
final class Store<State, Event, Effect> {
  Store({
    required State initial,
    required this._reducer,
    required this._effectHandler,
  }) : _state = ValueNotifier(initial);

  final ValueNotifier<State> _state;
  final Reducer<State, Event, Effect> _reducer;
  final EffectHandler<Effect, Event> _effectHandler;
  bool _isDisposed = false;

  ValueListenable<State> get state => _state;

  void send(Event event) {
    // Эффект, завершившийся после закрытия экрана, ничего не меняет.
    if (_isDisposed) return;
    final (next, effect) = _reducer.reduce(_state.value, event);
    _state.value = next;
    if (effect != null) {
      unawaited(_effectHandler.handle(effect, send));
    }
  }

  void dispose() {
    _isDisposed = true;
    _state.dispose();
  }
}
