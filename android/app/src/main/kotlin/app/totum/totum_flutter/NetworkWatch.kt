package app.totum.totum_flutter

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address

/// Dice all'app quando la rete del telefono cambia (`lib/state/
/// network_changes.dart`): dal wifi al mobile, o una VPN che si accende. Ne
/// manda un segno da confrontare con il precedente, vuoto senza rete; gli
/// indirizzi IPv6 non contano, perché cambiano anche restando fermi.
class NetworkWatch(context: Context, private val channel: MethodChannel) {
    private val connectivity =
        context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    private val main = Handler(Looper.getMainLooper())
    private var watching = false

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onLinkPropertiesChanged(network: Network, properties: LinkProperties) {
            val addresses = properties.linkAddresses
                .map { it.address }
                .filterIsInstance<Inet4Address>()
                .mapNotNull { it.hostAddress }
                .sorted()
            say("$network ${properties.interfaceName} $addresses")
        }

        override fun onLost(network: Network) = say("")
    }

    fun start() {
        if (watching) stop()
        connectivity.registerDefaultNetworkCallback(callback)
        watching = true
    }

    fun stop() {
        if (!watching) return
        connectivity.unregisterNetworkCallback(callback)
        watching = false
    }

    private fun say(network: String) {
        main.post { if (watching) channel.invokeMethod("changed", network) }
    }
}
