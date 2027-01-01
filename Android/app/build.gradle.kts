plugins {
    id("com.android.application")
}

android {
    namespace = "com.reset.sippet"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.reset.sippet"
        minSdk = 26
        targetSdk = 36
        versionCode = (System.getenv("BUILD_NUMBER") ?: "1").toInt()
        versionName = "0.2.0"
    }

    // The lake pictures are the same files that the iPhone app uses.
    sourceSets.getByName("main").assets.srcDir("../../Resources/Scenes")

    // Android only installs an update that is signed with the same key as the app it replaces.
    val key = System.getenv("SIGNING_KEY")
    if (key != null) {
        signingConfigs.create("sideload") {
            storeFile = file(key)
            storePassword = System.getenv("SIGNING_PASSWORD")
            keyAlias = "sippet"
            keyPassword = System.getenv("SIGNING_PASSWORD")
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            if (key != null) signingConfig = signingConfigs.getByName("sideload")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        abortOnError = true
        textReport = true
    }
}
