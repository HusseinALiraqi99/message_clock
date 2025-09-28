plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.message_clock"
    compileSdk = 34  // غير من 33 إلى 34

    defaultConfig {
        applicationId = "com.example.message_clock"
        minSdk = flutter.minSdkVersion
        targetSdk = 34  // غير من 33 إلى 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "11"
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.core:core-ktx:1.12.0")  // عدل الإصدار ليكون متوافق
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")  // غير من 2.0.3 إلى 2.1.4
}