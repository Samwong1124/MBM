plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.samwe.mbm"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.samwe.mbm"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
}
