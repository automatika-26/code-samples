import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:udf/udf.dart';

void main() {
  test('ответ устаревшего запроса отбрасывается, последнего — доставляется', () async {
    final sut = LatestOnly();
    final first = Completer<String>();
    final second = Completer<String>();
    final delivered = <String>[];

    final a = sut.run(() => first.future, delivered.add);
    final b = sut.run(() => second.future, delivered.add);
    second.complete('свежий');
    first.complete('устаревший');
    await Future.wait([a, b]);

    expect(delivered, ['свежий']);
  });
}
