plugins {
    id("com.android.application")
}

android {
    namespace = "com.fastlottie.androidbench"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.fastlottie.androidbench"
        minSdk = 29
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
        ndk {
            abiFilters += listOf("arm64-v8a")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("com.airbnb.android:lottie:6.7.1")
    implementation("com.github.LottieFiles:dotlottie-android:0.18.1")
    implementation("androidx.recyclerview:recyclerview:1.4.0")
}
