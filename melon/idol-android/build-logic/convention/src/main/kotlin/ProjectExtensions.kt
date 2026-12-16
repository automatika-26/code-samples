import com.android.build.api.dsl.CommonExtension
import org.gradle.api.JavaVersion
import org.gradle.api.Project
import org.gradle.api.artifacts.VersionCatalog
import org.gradle.api.artifacts.VersionCatalogsExtension
import org.gradle.kotlin.dsl.getByType
import org.gradle.kotlin.dsl.withType
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.tasks.KotlinCompile

internal val Project.libs: VersionCatalog
    get() = extensions.getByType<VersionCatalogsExtension>().named("libs")

internal fun VersionCatalog.version(alias: String): String =
    findVersion(alias).get().requiredVersion

internal fun VersionCatalog.library(alias: String) =
    findLibrary(alias).get()

internal val javaVersion = JavaVersion.VERSION_17

// Общие настройки Android-модулей: SDK, Java и Kotlin.
internal fun Project.configureAndroid(android: CommonExtension) {
    android.compileSdk = libs.version("compileSdk").toInt()
    android.compileSdkMinor = libs.version("compileSdkMinor").toInt()
    android.defaultConfig.minSdk = libs.version("minSdk").toInt()
    android.compileOptions.sourceCompatibility = javaVersion
    android.compileOptions.targetCompatibility = javaVersion
    configureKotlin()
}

internal fun Project.configureKotlin() {
    tasks.withType<KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
            allWarningsAsErrors.set(false)
        }
    }
}

// Compose: компилятор, BOM и базовые библиотеки.
internal fun Project.configureCompose(android: CommonExtension) {
    pluginManager.apply("org.jetbrains.kotlin.plugin.compose")
    android.buildFeatures.compose = true
    dependencies.apply {
        val bom = dependencies.platform(libs.library("compose-bom"))
        add("implementation", bom)
        add("implementation", libs.library("compose-ui"))
        add("implementation", libs.library("compose-foundation"))
        add("implementation", libs.library("compose-material3"))
        add("implementation", libs.library("compose-material-icons-extended"))
        add("implementation", libs.library("compose-ui-tooling-preview"))
        add("debugImplementation", libs.library("compose-ui-tooling"))
    }
}

internal fun Project.addUnitTestDependencies() {
    dependencies.apply {
        add("testImplementation", libs.library("kotlin-test"))
        add("testImplementation", libs.library("junit"))
        add("testImplementation", libs.library("kotlinx-coroutines-test"))
    }
}
