/// Сумма в рублях из копеек: `82250 → «823 ₽»`, тысячи через неразрывный пробел.
///
/// Копейки округляются до рубля: в интерфейсе их нет.
String formatRub(int kopecks, {bool approximate = false}) {
  final prefix = approximate ? '≈\u00A0' : '';
  return '$prefix${formatThousands((kopecks / 100).round())}\u00A0₽';
}

/// Целое число с разделением тысяч неразрывным пробелом: `1250 → «1 250»`.
String formatThousands(int value) {
  final digits = value.abs().toString();
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    groups.insert(0, digits.substring(end - 3 < 0 ? 0 : end - 3, end));
  }
  return '${value < 0 ? '−' : ''}${groups.join('\u00A0')}';
}

/// Выбор формы слова для числа: 1 магазин, 2 магазина, 5 магазинов.
String pluralRu(int count, {required String one, required String few, required String many}) {
  final mod100 = count.abs() % 100;
  final mod10 = mod100 % 10;
  if (mod100 >= 11 && mod100 <= 14) return many;
  if (mod10 == 1) return one;
  if (mod10 >= 2 && mod10 <= 4) return few;
  return many;
}
