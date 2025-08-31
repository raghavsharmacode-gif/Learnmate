// android/build.gradle.kts (Root Gradle file)

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Google Services plugin (Firebase)
        classpath("com.google.gms:google-services:4.4.2")

        // Android Gradle Plugin (AGP) version compatible with Flutter
        classpath("com.android.tools.build:gradle:8.3.2")

        // Kotlin Gradle Plugin version compatible with Flutter
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.22")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()

        // Flutter's Maven repository (used for Flutter-specific dependencies)
        maven {
            url = uri("https://storage.googleapis.com/download.flutter.io")
        }
    }
}

// Optional: Relocate build outputs to a shared root build folder
val rootBuildDir = layout.buildDirectory.dir("../build").get()
layout.buildDirectory.set(rootBuildDir)

// Clean task: Delete the root build directory
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
