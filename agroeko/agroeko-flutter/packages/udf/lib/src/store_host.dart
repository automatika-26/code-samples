import 'package:flutter/widgets.dart';

import 'reducer.dart';
import 'store.dart';

/// Создаёт Store на время жизни экрана, отправляет стартовое событие
/// и перерисовывает [builder] при каждом новом состоянии.
///
/// Store приходит фабрикой (её собирает фабрика экрана фичи): хост им
/// владеет и закрывает его, но не знает, из чего он собран.
class StoreHost<S, E, F> extends StatefulWidget {
  const StoreHost({super.key, required this.create, required this.builder, this.onStart});

  final Store<S, E, F> Function() create;
  final E? onStart;
  final Widget Function(BuildContext context, S state, Dispatch<E> send) builder;

  @override
  State<StoreHost<S, E, F>> createState() => _StoreHostState<S, E, F>();
}

class _StoreHostState<S, E, F> extends State<StoreHost<S, E, F>> {
  late final Store<S, E, F> _store = widget.create();

  @override
  void initState() {
    super.initState();
    if (widget.onStart case final event?) _store.send(event);
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<S>(
    valueListenable: _store.state,
    builder: (context, state, _) => widget.builder(context, state, _store.send),
  );
}
