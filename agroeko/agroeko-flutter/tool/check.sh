#!/usr/bin/env bash
# Проверка всего workspace: анализатор и тесты каждого пакета.
# С флагом --e2e дополнительно прогоняет сквозной сценарий на запущенном iOS-симуляторе.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get >/dev/null
echo "▸ flutter analyze"
flutter analyze

# Тесты запускаются из папки пакета: так в тестовую сборку попадают
# ассеты зависимостей (фирменные шрифты, фото демо-сервера).
for package in packages/udf packages/ui_kit packages/loyalty_api packages/demo_server \
               packages/home_feature packages/catalog_feature packages/product_feature app; do
  echo "▸ tests: $package"
  if [[ "$package" == packages/loyalty_api ]]; then
    (cd "$package" && dart test --reporter=compact)
  else
    (cd "$package" && flutter test --reporter=compact)
  fi
done

if [[ "${1:-}" == "--e2e" ]]; then
  echo "▸ e2e на iOS-симуляторе"
  (cd app && flutter drive \
    --driver=test_driver/integration_test.dart \
    --target=integration_test/app_flow_test.dart)
  echo "Снимки экранов: app/build/screenshots/"
fi
