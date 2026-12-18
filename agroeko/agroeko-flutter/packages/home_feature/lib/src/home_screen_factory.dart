import 'package:flutter/widgets.dart';
import 'package:udf/udf.dart';
import 'package:udf/widgets.dart';

import 'domain/home_ports.dart';
import 'presentation/home_effect_handler.dart';
import 'presentation/home_reducer.dart';
import 'presentation/home_state.dart';
import 'presentation/home_view.dart';

/// Собирает экран главной из внешних зависимостей.
Widget buildHomeScreen({required HomeLoader loader, required HomeNavigate navigate}) =>
    StoreHost<HomeState, HomeEvent, HomeEffect>(
      create: () => Store(
        initial: const HomeInProgress(),
        reducer: const HomeReducer(),
        effectHandler: HomeEffectHandler(loader: loader, navigate: navigate),
      ),
      onStart: const HomeAppeared(),
      builder: (context, state, send) => HomeView(state: state, onEvent: send),
    );
