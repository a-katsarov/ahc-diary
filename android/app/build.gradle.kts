plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.ahcbg.diary"
    // Иска го flutter_local_notifications 23; targetSdk остава този на Flutter.
    compileSdk = 37
    // Закован: същият NDK компилира и SQLite и libsodium (tool/release.sh). Който
    // сменя версията, я сменя само тук.
    ndkVersion = "28.2.13676358"

    compileOptions {
        // Иска го flutter_local_notifications: java.time на по-старите телефони.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.ahcbg.diary"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Списък на библиотеките, шифрован с ключ на Google. Ние не можем да го
    // прочетем, а F-Droid не приема APK с него.
    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            // Иначе в APK влиза от кое хранилище е сглобено.
            vcsInfo.include = false
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Само за проверките в src/test; не влиза в приложението.
    testImplementation("junit:junit:4.13.2")
    // На компютър org.json на Android е празен. Обществено достояние.
    testImplementation("org.json:json:20251224")
}

flutter {
    source = "../.."
}
