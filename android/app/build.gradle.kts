import java.security.KeyStore
import java.security.cert.X509Certificate
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val signingFile = rootProject.file("key.properties")
val credentials = Properties()
if (signingFile.isFile) {
    signingFile.reader(Charsets.UTF_8).use { credentials.load(it) }
}

val checkReleaseKey = tasks.register("checkReleaseKey") {
    doLast {
        check(signingFile.isFile) { "Missing android/key.properties. See docs/deployment/android-release.md." }
        val valid = runCatching {
            val file = rootProject.file(credentials.getProperty("storeFile"))
            val alias = credentials.getProperty("keyAlias")
            val store = KeyStore.getInstance(file, credentials.getProperty("storePassword").toCharArray())
            val cert = store.getCertificate(alias) as X509Certificate
            cert.checkValidity()
            !file.name.equals("debug.keystore", ignoreCase = true) &&
                !cert.subjectX500Principal.name.contains("CN=Android Debug", ignoreCase = true) &&
                store.getKey(alias, credentials.getProperty("keyPassword").toCharArray()) is java.security.PrivateKey
        }.getOrDefault(false)
        check(valid) { "Invalid release credentials or debug certificate. Check local signing configuration." }
    }
}

tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    dependsOn(checkReleaseKey)
}

android {
    namespace = "com.saasflow.saasflow_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.saasflow.saasflow_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = credentials.getProperty("storeFile")?.let { rootProject.file(it) }
            storePassword = credentials.getProperty("storePassword")
            keyAlias = credentials.getProperty("keyAlias")
            keyPassword = credentials.getProperty("keyPassword")
        }
    }

    buildTypes {
        release {
            isDebuggable = false
            signingConfig = signingConfigs.getByName("release")
        }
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
