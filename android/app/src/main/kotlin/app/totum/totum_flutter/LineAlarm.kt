package app.totum.totum_flutter

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import io.flutter.plugin.common.MethodChannel

/// La sveglia che fa guardare la linea col computer mentre il telefono dorme
/// (`lib/state/quiet_line.dart`): i timer dell'app dormono con lui, e una linea
/// caduta non lo dice da sé. Non serve l'ora esatta, quindi nessun permesso.
class LineAlarm(private val context: Context, private val channel: MethodChannel) {
    private var on = false

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    on = true
                    schedule()
                }
                "stop" -> stop()
                "awake" -> awake((call.arguments as Number).toLong())
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }

    fun stop() {
        on = false
        alarms.cancel(ring)
    }

    /// Non lascia addormentare il telefono per [millis]: finisce da sé, anche se
    /// l'app si ferma.
    private fun awake(millis: Long) {
        val until = SystemClock.elapsedRealtime() + millis
        if (until <= awakeUntil) return
        awakeUntil = until
        lock.acquire(millis)
    }

    private var awakeUntil = 0L

    private val lock =
        (context.getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "totum:line")
            .apply { setReferenceCounted(false) }

    /// Android tiene sveglio il telefono finché [done] non è chiamato.
    fun rang(done: () -> Unit) {
        if (!on) return done()
        schedule()
        channel.invokeMethod("check", null, object : MethodChannel.Result {
            override fun success(result: Any?) = done()
            override fun error(code: String, message: String?, details: Any?) = done()
            override fun notImplemented() = done()
        })
    }

    private val alarms get() = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

    private val ring
        get() = PendingIntent.getBroadcast(
            context, 0, Intent(context, LineRings::class.java), PendingIntent.FLAG_IMMUTABLE,
        )

    private fun schedule() = alarms.setAndAllowWhileIdle(
        AlarmManager.ELAPSED_REALTIME_WAKEUP, SystemClock.elapsedRealtime() + EVERY, ring,
    )

    companion object {
        /// A telefono addormentato Android ne lascia suonare una ogni 9 minuti.
        private const val EVERY = 10 * 60_000L

        /// Presente finché l'app è viva, anche senza la schermata.
        var current: LineAlarm? = null
    }
}

class LineRings : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val waiting = goAsync()
        val main = Handler(Looper.getMainLooper())
        val alarm = LineAlarm.current
        if (alarm == null) {
            // Android ha chiuso l'app di colpo: nessuno dirà più al quadrante che
            // i numeri cambiano.
            WatchLink.give(context.applicationContext, null, WatchLink.COUNT, "?")
            main.postDelayed({ waiting.finish() }, 3_000)
            return
        }
        var finished = false
        val finish = {
            if (!finished) {
                finished = true
                main.removeCallbacksAndMessages(null)
                waiting.finish()
            }
        }
        // Oltre i dieci secondi Android se la prende con l'app.
        main.postDelayed(finish, 9_000)
        alarm.rang(finish)
    }
}
