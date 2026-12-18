/// Демо-сервер: реализация `LoyaltyApi` на встроенных данных.
///
/// Цены, адреса, акции и остатки — примеры для показа. Фото и описания
/// товаров взяты из каталога и презентации АГРОЭКО.
/// Фото адресуются как `demo://<файл>`; [resolveDemoImage] отдаёт их из ассетов.
/// Замена на настоящий сервер — несколько строк в composition root.
library;

export 'src/demo_images.dart' show resolveDemoImage;
export 'src/demo_loyalty_api.dart' show DemoLoyaltyApi;
export 'src/simulated_latency_api.dart' show SimulatedLatencyApi;
