pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") version("4.4.0") apply false
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}

// Workaround: flutter_inappwebview_android 1.1.3 (pulled in by
// youtube_player_flutter) still calls
//   getDefaultProguardFile('proguard-android.txt')
// AGP 9 rejects that file outright ("no longer supported since it includes
// -dontoptimize"), so the build fails while evaluating the plugin project.
// Rewrite the cached copy to the -optimize variant before Gradle configures it.
// Drop this block once flutter_inappwebview_android 1.2.x ships stable.
fun patchInAppWebViewProguardFile() {
    val packageConfig = file("../.dart_tool/package_config.json")
    if (!packageConfig.isFile) return

    val configText = packageConfig.readText()
    val entry =
        Regex("""\{[^{}]*"name"\s*:\s*"flutter_inappwebview_android"[^{}]*}""")
            .find(configText)
            ?.value ?: return
    val rootUri =
        Regex(""""rootUri"\s*:\s*"([^"]*)"""").find(entry)?.groupValues?.get(1) ?: return

    val pluginDir =
        when {
            rootUri.startsWith("file:") -> java.io.File(java.net.URI(rootUri))
            rootUri.startsWith("http") -> return
            else -> java.io.File(packageConfig.parentFile, rootUri).canonicalFile
        }
    val pluginBuildFile = java.io.File(pluginDir, "android/build.gradle")
    if (!pluginBuildFile.isFile) return

    val source = pluginBuildFile.readText()
    if (!source.contains("proguard-android.txt")) return

    try {
        pluginBuildFile.writeText(
            source.replace("proguard-android.txt", "proguard-android-optimize.txt")
        )
        logger.lifecycle("Patched flutter_inappwebview_android for AGP 9 (proguard-android-optimize.txt).")
    } catch (e: java.io.IOException) {
        logger.warn("Could not patch ${pluginBuildFile.path}: ${e.message}")
    }
}

patchInAppWebViewProguardFile()

include(":app")
