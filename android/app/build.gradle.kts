import java.security.KeyStore
import java.security.MessageDigest

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// La firma definitiva (tool/crea_firma.sh): la chiave sta fuori dal repo, la
// password nel Portachiavi, che chiede conferma a ogni lettura, e nel repo c'è
// l'impronta. Si legge soltanto per una versione da pubblicare; quella di prova
// di questo Mac non la sostituisce mai.
class Firma(val file: File, val password: String)

val firma: Firma? = run {
    val store = File(System.getProperty("user.home"), ".totum-firma/totum.p12")
    val expected = rootProject.file("firma.sha256")
    val released = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }
    if (!released || !store.isFile || !expected.isFile) return@run null
    logger.quiet(
        "Serve la firma di Totum: se il Mac chiede di leggere «totum-firma», premi «Consenti». " +
            "La costruzione aspetta la risposta.",
    )
    val asked = providers.exec {
        commandLine("security", "find-generic-password", "-s", "totum-firma", "-a", "totum", "-w")
        isIgnoreExitValue = true
    }
    val password = asked.standardOutput.asText.get().trim()
    if (asked.result.get().exitValue != 0 || password.isEmpty()) {
        throw GradleException(
            "Il Portachiavi non ha dato la password: rilancia e premi «Consenti».",
        )
    }
    val keys = KeyStore.getInstance("PKCS12")
    store.inputStream().use { keys.load(it, password.toCharArray()) }
    val found = MessageDigest.getInstance("SHA-256")
        .digest(keys.getCertificate("totum").encoded)
        .joinToString("") { "%02x".format(it) }
    if (found != expected.readText().trim()) {
        throw GradleException("$store non è la chiave di Totum: l'impronta è $found.")
    }
    Firma(store, password)
}

android {
    namespace = "app.totum.totum_flutter"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Il plugin delle notifiche usa le API di java.time (desugaring),
        // che qui servono perché il minSdk di Flutter è 24.
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Definitivo dopo la prima pubblicazione. L'orologio usa lo stesso, con la
        // stessa firma: senza, i due non si parlano. `namespace` e i nomi dei
        // canali sono interni e restano com'erano.
        applicationId = "app.homun.totum"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Richiesto dal plugin delle notifiche assieme al desugaring.
        multiDexEnabled = true
    }

    signingConfigs {
        firma?.let {
            create("totum") {
                storeFile = it.file
                storeType = "PKCS12"
                storePassword = it.password
                keyAlias = "totum"
                keyPassword = it.password
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("totum")
        }
    }
}

// «Fuori casa» esiste solo per ARM a 64 bit: i componenti dei plugin per gli
// altri processori farebbero credere a Google Play che l'app ci funzioni.
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        variant.packaging.jniLibs.excludes.addAll(
            "lib/armeabi-v7a/**", "lib/x86/**", "lib/x86_64/**",
        )
    }
}

// Una versione da installare è completa e porta un numero che cresce: la
// prepara `tool/build_apk.sh`. Qui ci si ferma, comunque la si lanci.
gradle.taskGraph.whenReady {
    val released = setOf("assembleRelease", "bundleRelease", "packageRelease", "signReleaseBundle")
    if (allTasks.none { it.project == project && it.name in released }) {
        return@whenReady
    }
    if (firma == null) {
        throw GradleException(
            "Manca la firma definitiva, con la sua copia verificata: tool/crea_firma.sh.",
        )
    }
    val tunnel = file("src/main/jniLibs/arm64-v8a/libtotum_tunnel.so")
    if (!tunnel.isFile || tunnel.length() == 0L) {
        throw GradleException(
            "Manca il componente del «Fuori casa» ($tunnel): crealo con tool/build_tunnel.sh.",
        )
    }
    if (flutter.versionCode < 1_000_000) {
        throw GradleException("Manca il numero che cresce: usa tool/build_apk.sh.")
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Il filo con l'orologio (`WatchLink.kt`).
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
