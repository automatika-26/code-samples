// Convention-плагины: общие настройки модулей в одном месте,
// чтобы build.gradle.kts каждого модуля описывал только его зависимости.
plugins {
    `kotlin-dsl`
}

dependencies {
    // compileOnly: сами плагины подключает корневой build.gradle.kts с версиями из каталога.
    compileOnly(libs.android.gradle.plugin)
    compileOnly(libs.kotlin.gradle.plugin)
    compileOnly(libs.compose.gradle.plugin)
}

gradlePlugin {
    plugins {
        register("jvmLibrary") {
            id = "idol.jvm.library"
            implementationClass = "JvmLibraryConventionPlugin"
        }
        register("androidLibrary") {
            id = "idol.android.library"
            implementationClass = "AndroidLibraryConventionPlugin"
        }
        register("androidFeature") {
            id = "idol.android.feature"
            implementationClass = "AndroidFeatureConventionPlugin"
        }
        register("androidApplication") {
            id = "idol.android.application"
            implementationClass = "AndroidApplicationConventionPlugin"
        }
    }
}
