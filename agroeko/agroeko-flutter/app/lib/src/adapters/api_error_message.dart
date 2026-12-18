import 'package:loyalty_api/loyalty_api.dart';

/// Текст ошибки для покупателя. Технические подробности остаются в журнале.
String userMessage(ApiException error) => switch (error) {
  ApiUnavailableException() => 'Нет связи с сервером. Проверьте интернет и попробуйте снова.',
  ApiNotFoundException() => 'Не нашли такой страницы. Возможно, товар сняли с продажи.',
  ApiFormatException() => 'Не удалось показать данные. Мы уже разбираемся.',
};
