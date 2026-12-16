import AppComposition
import SwiftUI

/// Точка входа. Вся сборка зависимостей — в `AppComposition`,
/// таргет приложения остаётся тонким.
@main
struct IDOLApp: App {
    @State private var composition = AppComposition()

    var body: some Scene {
        WindowGroup {
            composition.makeRootView()
                .task { openLaunchLinkIfNeeded() }
        }
    }

    /// Запуск сразу на нужном экране: `-IDOLOpenURL idol://product/ID6421148703`.
    /// Удобно для демо и UI-тестов; аргументы запуска попадают в `UserDefaults`.
    private func openLaunchLinkIfNeeded() {
        guard
            let string = UserDefaults.standard.string(forKey: "IDOLOpenURL"),
            let url = URL(string: string)
        else { return }
        composition.open(url)
    }
}
