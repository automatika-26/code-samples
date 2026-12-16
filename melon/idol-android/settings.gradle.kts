// Граф модулей (стрелка — «зависит от»):
//
//   :app ──▶ :feature:home ────┐
//        ├─▶ :feature:product ─┼──▶ :core:arch
//        │                     └──▶ :core:designsystem
//        ├─▶ :data:catalog
//        └─▶ :data:cart
//
// Фичи не знают друг о друге, о каталоге и о корзине: каждая объявляет свои
// интерфейсы-порты, а адаптеры в :app (composition root) связывают модули.

pluginManagement {
    includeBuild("build-logic")
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode = RepositoriesMode.FAIL_ON_PROJECT_REPOS
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "idol"

enableFeaturePreview("TYPESAFE_PROJECT_ACCESSORS")

include(
    ":app",
    ":core:arch",
    ":core:designsystem",
    ":feature:home",
    ":feature:product",
    ":data:catalog",
    ":data:cart",
)
