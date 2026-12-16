import org.gradle.api.Plugin
import org.gradle.api.Project

// Фича: Android-библиотека, которой доступны только архитектура и дизайн-система.
// Каталог, корзина и другие фичи ей недоступны — их подключает :app через адаптеры.
class AndroidFeatureConventionPlugin : Plugin<Project> {
    override fun apply(target: Project): Unit = with(target) {
        pluginManager.apply("idol.android.library")
        dependencies.apply {
            add("api", project(":core:arch"))
            add("implementation", project(":core:designsystem"))
            add("implementation", libs.library("kotlinx-coroutines-core"))
            add("implementation", libs.library("androidx-lifecycle-runtime-compose"))
        }
    }
}
