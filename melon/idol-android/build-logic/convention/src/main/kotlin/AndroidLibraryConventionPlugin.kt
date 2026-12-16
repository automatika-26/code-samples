import com.android.build.api.dsl.LibraryExtension
import org.gradle.api.Plugin
import org.gradle.api.Project
import org.gradle.kotlin.dsl.configure

// Android-библиотека с Compose: дизайн-система и основа для фич.
class AndroidLibraryConventionPlugin : Plugin<Project> {
    override fun apply(target: Project): Unit = with(target) {
        pluginManager.apply("com.android.library")
        extensions.configure<LibraryExtension> {
            configureAndroid(this)
            configureCompose(this)
            testOptions.unitTests.isReturnDefaultValues = true
        }
        addUnitTestDependencies()
    }
}
