import 'package:flutter_test/flutter_test.dart';
import 'package:home_feature/home_feature.dart';
import 'package:home_feature/src/presentation/home_reducer.dart';
import 'package:home_feature/src/presentation/home_state.dart';

import 'fixtures.dart';

void main() {
  const sut = HomeReducer();

  test('появление экрана запускает загрузку', () {
    final (state, effect) = sut.reduce(const HomeFailed('нет сети'), const HomeAppeared());

    expect(state, isA<HomeInProgress>());
    expect(effect, const LoadHome());
  });

  test('повтор после ошибки снова загружает данные', () {
    final (state, effect) = sut.reduce(const HomeFailed('нет сети'), const HomeRetried());

    expect(state, isA<HomeInProgress>());
    expect(effect, const LoadHome());
  });

  test('загруженные данные показываются с первого баннера', () {
    final (state, effect) = sut.reduce(const HomeInProgress(), const HomeLoaded(homeData));

    expect(state, isA<HomeReady>().having((s) => s.promoPage, 'promoPage', 0));
    expect(effect, isNull);
  });

  test('ошибка загрузки показывает сообщение', () {
    final (state, _) = sut.reduce(const HomeInProgress(), const HomeLoadFailed('Не удалось загрузить'));

    expect(state, isA<HomeFailed>().having((s) => s.message, 'message', 'Не удалось загрузить'));
  });

  test('листание карусели запоминает страницу', () {
    final (state, _) = sut.reduce(const HomeReady(homeData), const PromoPageChanged(1));

    expect(state, isA<HomeReady>().having((s) => s.promoPage, 'promoPage', 1));
  });

  test('листание до загрузки ничего не меняет', () {
    const initial = HomeInProgress();

    final (state, effect) = sut.reduce(initial, const PromoPageChanged(1));

    expect(state, same(initial));
    expect(effect, isNull);
  });

  test('баннер с товаром ведёт в карточку товара', () {
    final (_, effect) = sut.reduce(const HomeReady(homeData), const PromotionTapped(productPromo));

    expect(effect, const Navigate(ToProduct('goulash')));
  });

  test('баннер без товара ведёт на страницу акции', () {
    final (_, effect) = sut.reduce(const HomeReady(homeData), const PromotionTapped(generalPromo));

    expect(effect, const Navigate(ToPromotion('double-bonus')));
  });

  test('нажатие на магазин ведёт в его карточку', () {
    final (_, effect) = sut.reduce(const HomeReady(homeData), const StoreTapped(nearStore));

    expect(effect, const Navigate(ToStore('plekhanovskaya-22')));
  });
  test('кнопки-ссылки ведут туда, куда решает reducer, а не вью', () {
    expect(sut.reduce(const HomeReady(homeData), const FeedbackTapped()).$2, const Navigate(ToFeedback()));
    expect(sut.reduce(const HomeReady(homeData), const AllPromotionsTapped()).$2, const Navigate(ToAllPromotions()));
  });
}
