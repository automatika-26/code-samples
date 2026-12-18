import '../api_exception.dart';

typedef Json = Map<String, Object?>;

/// Типизированное чтение полей ответа: несовпадение типа — [ApiFormatException],
/// а не `TypeError` где-то в интерфейсе.
extension JsonRead on Json {
  T read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw ApiFormatException('Поле «$key»: ожидался $T, получено ${value.runtimeType}');
  }

  T? readOptional<T>(String key) => this[key] == null ? null : read<T>(key);

  List<T> readList<T>(String key, T Function(Json json) parse) =>
      read<List<Object?>>(key).map((item) => parse(_asJson(item, key))).toList(growable: false);

  List<String> readStrings(String key) => read<List<Object?>>(key).map((item) {
    if (item is String) return item;
    throw ApiFormatException('Поле «$key»: ожидался список строк');
  }).toList(growable: false);

  Json readObject(String key) => _asJson(this[key], key);

  Json? readOptionalObject(String key) => this[key] == null ? null : readObject(key);

  E readEnum<E extends Enum>(String key, List<E> values) {
    final name = read<String>(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw ApiFormatException('Поле «$key»: неизвестное значение «$name»');
  }

  DateTime readDate(String key) {
    final raw = read<String>(key);
    return DateTime.tryParse(raw) ?? (throw ApiFormatException('Поле «$key»: неверная дата «$raw»'));
  }
}

Json _asJson(Object? value, String key) {
  if (value is Map<String, Object?>) return value;
  throw ApiFormatException('Поле «$key»: ожидался объект');
}
