package app.totum.totum_flutter

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.speech.SpeechRecognizer
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import com.dexterous.flutterlocalnotifications.ForegroundService
import io.flutter.embedding.android.FlutterFragment
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

class MainActivity : FlutterFragmentActivity() {
    private var hinge: HingeWatch? = null
    private var desk: DeskWatch? = null

    /// Chi aspetta l'immagine scelta per un agente.
    private var picture: MethodChannel.Result? = null

    /// La finestra del telefono per scegliere un'immagine: l'app riceve solo
    /// quella e non chiede l'accesso alle foto.
    private val pictures =
        registerForActivityResult(ActivityResultContracts.PickVisualMedia()) { chosen ->
            val waiting = picture ?: return@registerForActivityResult
            picture = null
            if (chosen == null) {
                waiting.success(null)
                return@registerForActivityResult
            }
            thread {
                val bytes = try {
                    readPicture(chosen)
                } catch (e: Exception) {
                    null
                } catch (e: OutOfMemoryError) {
                    null
                }
                runOnUiThread {
                    if (bytes == null) waiting.error("unreadable", null, null)
                    else waiting.success(bytes)
                }
            }
        }

    /// Null se non si legge, o se è troppo grande per essere un'immagine.
    private fun readPicture(chosen: Uri): ByteArray? =
        contentResolver.openInputStream(chosen)?.use { from ->
            val out = ByteArrayOutputStream()
            val part = ByteArray(64 * 1024)
            while (true) {
                val read = from.read(part)
                if (read < 0) break
                out.write(part, 0, read)
                if (out.size() > MAX_PICTURE) return null
            }
            out.toByteArray()
        }

    private fun pickPicture(result: MethodChannel.Result) {
        picture?.success(null)
        picture = result
        try {
            pictures.launch(
                PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)
            )
        } catch (e: Exception) {
            picture = null
            result.error("unavailable", null, null)
        }
    }

    /// Chi aspettava non resta in attesa: il motore vive più della schermata.
    override fun onDestroy() {
        picture?.success(null)
        picture = null
        super.onDestroy()
    }

    override fun onResume() {
        super.onResume()
        hinge?.start()
        desk?.start()
    }

    override fun onPause() {
        hinge?.stop()
        desk?.stop()
        super.onPause()
    }

    /// Il canale al computer vive nel motore. Il motore vive quanto il
    /// processo, non quanto questa schermata: con Indietro sulla home o con
    /// l'app tolta dalle recenti il servizio in primo piano resta
    /// (`lib/notifications/`), e un permesso chiesto dopo si annuncia lo
    /// stesso. Alla riapertura la schermata si riaggancia a lui, bloccata come
    /// al ritorno dal background.
    override fun provideFlutterEngine(context: Context): FlutterEngine {
        val engines = FlutterEngineCache.getInstance()
        engines.get(ENGINE)?.let { return it }
        val app = context.applicationContext
        val engine = FlutterEngine(app)
        engines.put(ENGINE, engine)
        // Se il motore va via, nessuno deve ritrovarlo, e la notifica
        // «collegato» non deve restare.
        engine.addEngineLifecycleListener(object : FlutterEngine.EngineLifecycleListener {
            override fun onPreEngineRestart() {}

            override fun onEngineWillDestroy() {
                engines.remove(ENGINE)
                networkWatch?.stop()
                networkWatch = null
                WatchLink.current = null
                // Da qui nessuno dirà più al quadrante che i numeri cambiano.
                WatchLink.give(app, null, WatchLink.COUNT, "?")
                LineAlarm.current?.stop()
                LineAlarm.current = null
                app.stopService(Intent(app, ForegroundService::class.java))
            }
        })
        return engine
    }

    /// La schermata, andando via, lascia il motore.
    override fun createFlutterFragment(): FlutterFragment =
        super.createFlutterFragment().apply {
            requireArguments().putBoolean("destroy_engine_with_fragment", false)
        }

    /// Canale dei servizi vocali dell'app (`lib/voice/voice_platform.dart`):
    /// dice che cosa sa fare il telefono prima che il motore di dettatura
    /// ascolti, e apre le impostazioni dell'app quando manca un permesso.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        hinge?.stop()
        hinge = HingeWatch(
            this,
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/hinge"
            )
        )
        desk?.stop()
        desk = DeskWatch(
            this,
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/desk"
            )
        )
        MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/voice"
            )
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speechSupport" -> result.success(speechSupport())
                    "openAppSettings" -> result.success(openAppSettings())
                    else -> result.notImplemented()
                }
            }

        // L'orologio che guarda i lavori (`lib/state/watch_link.dart`).
        WatchLink.current = WatchLink(
            applicationContext,
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/watch"
            )
        )

        // La linea col computer mentre il telefono dorme
        // (`lib/state/quiet_line.dart`).
        LineAlarm.current?.stop()
        LineAlarm.current = LineAlarm(
            applicationContext,
            MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/line"
            )
        )

        // L'app di un agente (`lib/state/other_app.dart`): si apre come dalla
        // schermata delle app.
        MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/apps"
            )
            .setMethodCallHandler { call, result ->
                val launch = (call.arguments as? String)
                    ?.let { packageManager.getLaunchIntentForPackage(it) }
                when (call.method) {
                    "canOpen" -> result.success(launch != null)
                    "open" -> {
                        launch?.let { startActivity(it) }
                        result.success(launch != null)
                    }
                    else -> result.notImplemented()
                }
            }

        // La rete del telefono cambia: l'app cerca subito il computer
        // (`lib/state/network_changes.dart`).
        val network = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.totum.totum_flutter/network"
        )
        network.setMethodCallHandler { call, result ->
            when (call.method) {
                "watch" -> {
                    networkWatch?.stop()
                    networkWatch = NetworkWatch(applicationContext, network).also { it.start() }
                    result.success(null)
                }
                // Dove sta il componente per il fuori casa
                // (`lib/state/away.dart`): fuori dalle copie di sicurezza.
                "privateFolder" -> {
                    val folder = java.io.File(noBackupFilesDir, "away")
                    folder.mkdirs()
                    Tunnel.prepare(applicationContext)
                    result.success(folder.path)
                }
                else -> result.notImplemented()
            }
        }

        // Il nome del telefono (`lib/pairing/controller_name.dart`): è con
        // questo nome che il telefono si presenta al pairing e compare
        // nell'elenco dei computer. Nessun permesso: sono impostazioni e
        // costanti del sistema.
        MethodChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "app.totum.totum_flutter/device"
            )
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "deviceName" -> result.success(deviceName())
                    // La pagina sulla privacy (`lib/state/privacy_page.dart`).
                    "openPage" -> result.success(openPage(call.arguments as? String))
                    // L'immagine di un agente (`lib/state/agent_pictures.dart`).
                    "pickPicture" -> pickPicture(result)
                    else -> result.notImplemented()
                }
            }
    }

    /// Il nome del dispositivo: quello che comparisce nelle impostazioni del
    /// telefono (`DEVICE_NAME`, quando il produttore lo espone e non è
    /// vuoto; per esempio «Galaxy Z Flip6», o il nome scelto dalla persona).
    /// Non serve un permesso. Altrimenti marchio e modello come li dichiara
    /// il telefono («Samsung SM-F741B»: Android non espone il nome di
    /// mercato; se il modello già porta il marchio, il modello da solo).
    /// Null solo se il telefono non ne ha.
    private fun deviceName(): String? {
        val chosen = try {
            Settings.Global.getString(contentResolver, Settings.Global.DEVICE_NAME)
        } catch (e: Exception) {
            // Non ogni produttore espone l'impostazione, e alcuni la negano:
            // vale il nome dichiarato da Build.
            null
        }
        if (!chosen.isNullOrBlank()) return chosen.trim()
        val manufacturer = Build.MANUFACTURER.trim()
        val model = Build.MODEL.trim()
        if (manufacturer.isEmpty()) return model.ifBlank { null }
        if (model.isEmpty()) return manufacturer
        if (model.contains(manufacturer, ignoreCase = true)) return model
        // Il marchio con l'iniziale maiuscola («samsung» → «Samsung»).
        return "${manufacturer.replaceFirstChar { it.uppercaseChar() }} $model"
    }

    /// Dice se il telefono ha un servizio di riconoscimento vocale e se lo fa
    /// sul dispositivo, senza rete. Non chiede alcun permesso. Su Android la
    /// risposta vale per tutto il telefono: non dipende dalla lingua.
    ///
    /// "Disponibile" conta anche il solo riconoscimento sul posto, come fa il
    /// plugin: un telefono senza il servizio di rete può comunque dettare.
    private fun speechSupport(): Map<String, Boolean> {
        val onDevice =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                SpeechRecognizer.isOnDeviceRecognitionAvailable(this)
        val available = SpeechRecognizer.isRecognitionAvailable(this) || onDevice
        return mapOf("available" to available, "onDevice" to onDevice)
    }

    private fun openAppSettings(): Boolean {
        return try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", packageName, null)
                )
            )
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun openPage(address: String?): Boolean {
        val page = address?.let(Uri::parse)?.takeIf { it.scheme == "https" } ?: return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, page))
            true
        } catch (e: Exception) {
            false
        }
    }

    private companion object {
        const val ENGINE = "totum"
        const val MAX_PICTURE = 40 * 1024 * 1024

        /// Ascolta la rete per il motore, anche senza la schermata.
        var networkWatch: NetworkWatch? = null
    }
}
