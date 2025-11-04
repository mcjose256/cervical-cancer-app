plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.cervical_cancer_diagnosis"
    compileSdk = 35 // Changed from flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"  // Fixed NDK version
    
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }
    
    defaultConfig {
        applicationId = "com.example.cervical_cancer_diagnosis"
        minSdk = 21  // Changed from flutter.minSdkVersion - Firebase requires minimum 21
        targetSdk = 34  // Changed from flutter.targetSdkVersion
        versionCode = 1  // Changed from flutter.versionCode
        versionName = "1.0.0"  // Changed from flutter.versionName
        multiDexEnabled = true  // Added for Firebase
    }
    
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase dependencies
    implementation(platform("com.google.firebase:firebase-bom:32.7.0"))
    implementation("com.google.firebase:firebase-analytics")
    implementation("androidx.multidex:multidex:2.0.1")
}