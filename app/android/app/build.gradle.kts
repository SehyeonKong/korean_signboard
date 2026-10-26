import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 업로드 키(설계서 D63): 저장소 밖 ~/.ganpan/key.properties(또는 GANPAN_KEY_PROPERTIES 경로).
// storeFile·storePassword·keyAlias·keyPassword. 없으면 디버그 키로 서명한다(로컬 시험용, Play에 올릴 수 없음).
val keyPropsFile = file(System.getenv("GANPAN_KEY_PROPERTIES") ?: "${System.getProperty("user.home")}/.ganpan/key.properties")
val keyProps = Properties().apply { if (keyPropsFile.exists()) load(FileInputStream(keyPropsFile)) }

android {
    namespace = "com.sehyeonkong.ganpan"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.sehyeonkong.ganpan"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26 // PRD NFR-COMPAT-01
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyPropsFile.exists()) {
            create("upload") {
                storeFile = file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // ML Kit 한국어 글자 인식 모델(번들: 설치 직후 오프라인으로 바로 동작, 설계서 6.1·AC-25)
    implementation("com.google.mlkit:text-recognition-korean:16.0.1")
}
