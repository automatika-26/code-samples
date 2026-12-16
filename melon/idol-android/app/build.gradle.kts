plugins {
    alias(libs.plugins.idol.android.application)
}

android {
    namespace = "ru.automatika.idol"

    defaultConfig {
        applicationId = "ru.automatika.idol.demo"
        versionCode = 1
        versionName = "0.1"
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
            // Демо подписывается отладочным ключом, чтобы release-сборку можно было поставить.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation(projects.core.arch)
    implementation(projects.core.designsystem)
    implementation(projects.feature.home)
    implementation(projects.feature.product)
    implementation(projects.data.catalog)
    implementation(projects.data.cart)

    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.lifecycle.viewmodel.navigation3)
    implementation(libs.androidx.navigation3.runtime)
    implementation(libs.androidx.navigation3.ui)
    implementation(libs.kotlinx.coroutines.android)
}
