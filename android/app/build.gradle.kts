plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.ratel_wallet"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.ratel_wallet"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // ✅ Only include the ABIs you built Rust for
        ndk {
            abiFilters += listOf("arm64-v8a")  // add others if you build for them
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    buildTypes {
        release {
            // ❌ CRITICAL CORRECTION:
            // Using "debug" signing config for a production "release" build is incorrect.
            // The Play Store requires a unique, non-debug key.
            // When building for release, you must define and reference your own
            // production signingConfig (e.g., signingConfigs.getByName("release")).
            // If you omit this line, Flutter will prompt for your keystore location
            // when you run `flutter build appbundle`.
            // signingConfig = signingConfigs.getByName("debug")
        }
    }

    // ✅ Include Rust .so files
    sourceSets["main"].jniLibs.srcDirs("src/main/jniLibs")
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
}