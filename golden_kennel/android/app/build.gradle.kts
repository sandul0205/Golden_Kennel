import org.gradle.api.JavaVersion

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.golden_kennel"
    compileSdk = flutter.compileSdkVersion

    // ─── Match all plugins’ NDK requirement ──────────────────────────
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.golden_kennel"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    compileOptions {
        // Use Java 8 language features
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        // Enable core-library desugaring for Java 8+ APIs
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        // Align Kotlin to use Java 8 bytecode
        jvmTarget = "1.8"
    }

    buildTypes {
        release {
            // Replace with your own signing config as needed
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Supply the desugar_jdk_libs v2.1.4 required by flutter_local_notifications & others
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
