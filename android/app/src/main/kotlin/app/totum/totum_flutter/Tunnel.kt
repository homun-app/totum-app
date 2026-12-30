package app.totum.totum_flutter

import android.content.Context

/**
 * Dà al componente per il fuori casa (`crates/totum-tunnel` del daemon) il
 * contesto con cui legge le reti del telefono. Il resto lo chiama Dart.
 */
object Tunnel {
    private var ready = false

    fun prepare(context: Context) {
        if (ready) return
        try {
            System.loadLibrary("totum_tunnel")
            start(context)
            ready = true
        } catch (_: UnsatisfiedLinkError) {
            // L'app costruita senza il componente: la voce non compare.
        }
    }

    @JvmStatic
    private external fun start(context: Context)
}
