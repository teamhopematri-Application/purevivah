plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.truenikaah.flutter_app"
    // Set a newer compileSdk to satisfy plugin AAR metadata (requires >= 34)
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Enable core library desugaring for newer libraries (required by some plugins)
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.truenikaah.flutter_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Required for core library desugaring (e.g., java.time APIs used by some plugins)
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

afterEvaluate {
    val copyDebugApkToFlutterBuild = tasks.register<Copy>("copyDebugApkToFlutterBuild") {
        from(layout.buildDirectory.file("outputs/apk/debug/app-debug.apk"))
        into(rootProject.projectDir.parentFile.parentFile.resolve("build/app/outputs/apk/debug"))
    }

    val copyReleaseApkToFlutterBuild = tasks.register<Copy>("copyReleaseApkToFlutterBuild") {
        from(layout.buildDirectory.file("outputs/apk/release/app-release.apk"))
        into(rootProject.projectDir.parentFile.parentFile.resolve("build/app/outputs/apk/release"))
    }

    tasks.named("assembleDebug").configure {
        finalizedBy(copyDebugApkToFlutterBuild)
    }

    tasks.named("assembleRelease").configure {
        finalizedBy(copyReleaseApkToFlutterBuild)
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
