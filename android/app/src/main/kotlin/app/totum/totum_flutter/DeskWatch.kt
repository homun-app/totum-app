package app.totum.totum_flutter

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.plugin.common.MethodChannel

/// Il telefono come display da scrivania (`lib/state/desk.dart`): dice se è in
/// carica e, quando l'app lo chiede, tiene acceso lo schermo finché lei è
/// davanti e toglie la barra dei gesti. Nessun permesso.
class DeskWatch(private val activity: Activity, private val channel: MethodChannel) :
    BroadcastReceiver() {
    private var listening = false
    private var charging: Boolean? = null

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "keepOn" -> {
                    keepOn = call.arguments == true
                    apply()
                    result.success(null)
                }
                "fills" -> {
                    fills = call.arguments == true
                    apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun start() {
        // La schermata può essere nuova e l'app, nel motore, quella di prima.
        apply()
        if (listening) return
        listening = true
        charging = null
        // L'ultimo stato della batteria arriva subito.
        activity.registerReceiver(this, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
    }

    fun stop() {
        if (!listening) return
        listening = false
        activity.unregisterReceiver(this)
    }

    override fun onReceive(context: Context, intent: Intent) {
        val now = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) != 0
        if (now == charging) return
        charging = now
        channel.invokeMethod("charging", now)
    }

    private fun apply() {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (keepOn) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
        // Va via solo la barra dei gesti: quella in alto porta gli avvisi delle
        // altre app.
        val bars = WindowCompat.getInsetsController(activity.window, activity.window.decorView)
        val gestures = WindowInsetsCompat.Type.navigationBars()
        if (fills) {
            bars.systemBarsBehavior =
                WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            bars.hide(gestures)
        } else {
            bars.show(gestures)
        }
    }

    private companion object {
        var keepOn = false
        var fills = false
    }
}
