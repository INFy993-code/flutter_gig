import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// ── читаем key.properties ──────────────────────────────────────────────────────
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) {
        f.inputStream().use { load(it) }
    }
}

dependencies {
    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:33.15.0"))
    implementation("com.google.firebase:firebase-messaging")

    // десугаринг Java API
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")

    // сюда добавляй прочие зависимости по мере необходимости
}

android {
    namespace = "com.infy93.gigabyte"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.1.13356709"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.infy93.gigabyte"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ── конфиг подписи релиза ──────────────────────────────────────────────────
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storePassword = keystoreProperties.getProperty("storePassword")
            val path = keystoreProperties.getProperty("storeFile")
            if (!path.isNullOrBlank()) {
                storeFile = file(path)
            }
        }
    }

    buildTypes {
        getByName("release") {
            // включишь, когда подготовишь правила минификации
            isMinifyEnabled = false
            isShrinkResources = false
            // используем наш релизный ключ
            signingConfig = signingConfigs.getByName("release")
        }

        // debug остаётся как есть (подписывается debug-ключом Android Studio)
    }
}

flutter {
    source = "../.."
}
