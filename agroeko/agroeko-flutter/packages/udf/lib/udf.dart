/// Однонаправленный поток данных: `Event → Reducer → (State, Effect?) → EffectHandler → Event`.
///
/// Reducer — чистая синхронная функция, её проверяют обычным вызовом.
/// Асинхронная работа (загрузка, навигация) живёт в EffectHandler.
library;

export 'src/latest_only.dart' show LatestOnly;
export 'src/reducer.dart' show Dispatch, EffectHandler, Reducer;
export 'src/store.dart' show Store;
