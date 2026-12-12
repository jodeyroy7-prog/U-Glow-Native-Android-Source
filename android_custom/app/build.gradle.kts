import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
 id("com.android.application")
 id("org.jetbrains.kotlin.android")
 id("dev.flutter.flutter-gradle-plugin")
}
android {
 namespace="com.uglow.app"
 compileSdk=flutter.compileSdkVersion
 ndkVersion=flutter.ndkVersion
 defaultConfig { applicationId="com.uglow.app"; minSdk=23; targetSdk=flutter.targetSdkVersion; versionCode=1; versionName="1.0.0" }
 compileOptions { sourceCompatibility=JavaVersion.VERSION_17; targetCompatibility=JavaVersion.VERSION_17 }
}
kotlin {
 compilerOptions {
  jvmTarget.set(JvmTarget.JVM_17)
 }
}
flutter { source="../.." }
