import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
    // END: FlutterFire Configuration
}

val localProperties = Properties().apply {
    val f = rootProject.file("local.properties")
    if (f.exists()) f.inputStream().use(::load)
}

val flutterVersionCode = (localProperties.getProperty("flutter.versionCode") ?: "1").toInt()
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use(::load)
}

android {
    namespace = "com.anilist.android"
    compileSdk = 36
    ndkVersion = "28.0.13004108"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.anilist.android"
        minSdk = 24
        targetSdk = 36
        versionCode = flutterVersionCode
        versionName = flutterVersionName

        resValue("string", "app_name", "Anilist")
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = (keystoreProperties["storeFile"] as String?)?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true
        }
        getByName("profile") {}
        getByName("debug") {}
    }

    buildFeatures {
        resValues = true
    }

    flavorDimensions += "flavor-type"
    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "Anilist-dev")
            signingConfig = signingConfigs.getByName("debug")
        }

        create("prod") {
            dimension = "flavor-type"
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

val scProd by lazy { android.signingConfigs.getByName("release") }
val scDebug by lazy { android.signingConfigs.getByName("debug") }

androidComponents {
    // Set all build variant of flavor dev to use signinConfig debug
    onVariants(selector().withFlavor("flavor-type" to "dev")) { variant ->
        variant.signingConfig?.setConfig(scDebug)
    }

    // Set all build variant of flavor release to use signinConfig release
    onVariants(selector().withFlavor("flavor-type" to "prod")) { variant ->
        variant.signingConfig?.setConfig(scProd)
    }
}

flutter {
    source = "../.."
}

// Crashlytics 3.x cannot upload its mapping on Gradle 9 (removed
// groovy.util.XmlSlurper) and lintVital crashes on AGP 9.3. CI uploads the
// Crashlytics symbols itself, so both tasks are skipped in every build.
tasks.configureEach {
    if (name.startsWith("uploadCrashlyticsMappingFile") || name.startsWith("lintVital")) {
        enabled = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.4.0"))
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
