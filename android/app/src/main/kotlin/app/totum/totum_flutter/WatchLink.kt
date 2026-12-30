package app.totum.totum_flutter

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.Wearable
import com.google.android.gms.wearable.WearableListenerService
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/// Il filo con l'orologio (`lib/state/watch_link.dart`). Solo messaggi, che non
/// si conservano da nessuna parte, e solo da e verso un orologio vicino: uno
/// lontano passerebbe dai server di Google.
class WatchLink(private val context: Context, private val channel: MethodChannel) {
    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "send" -> give(context, call.argument("node"), BOARD, call.argument("board"))
                "mark" -> give(context, call.argument("node"), MARK, call.argument("mark"))
                "done" -> give(context, call.argument("node"), DONE, call.argument("done"))
                "notice" -> give(context, null, NOTICE, call.arguments as? String)
                "count" -> give(context, null, COUNT, call.arguments as? String)
                else -> return@setMethodCallHandler result.notImplemented()
            }
            result.success(null)
        }
    }

    fun asked(node: String, secure: Boolean) =
        channel.invokeMethod("ask", mapOf("node" to node, "secure" to secure))

    /// Lo chiede il quadrante: gli bastano i numeri.
    fun counted(node: String) =
        channel.invokeMethod("ask", mapOf("node" to node, "count" to true))

    fun acted(node: String, act: String) =
        channel.invokeMethod("act", mapOf("node" to node, "act" to act))

    companion object {
        const val ASK = "/totum/ask"
        const val ACT = "/totum/act"
        const val BOARD = "/totum/board"
        const val MARK = "/totum/mark"
        const val DONE = "/totum/done"
        const val NOTICE = "/totum/notice"
        const val COUNT = "/totum/count"

        /// Presente finché l'app è viva, anche senza la schermata.
        var current: WatchLink? = null

        /// Manda [text] a [node], o a ogni orologio vicino se è nullo.
        fun give(context: Context, node: String?, path: String, text: String?) {
            if (text == null) return
            near(context) { nodes ->
                nodes.filter { node == null || it == node }.forEach {
                    Wearable.getMessageClient(context).sendMessage(it, path, text.toByteArray())
                }
            }
        }

        fun near(context: Context, use: (List<String>) -> Unit) {
            Wearable.getNodeClient(context).connectedNodes.addOnSuccessListener { nodes ->
                use(nodes.filter { it.isNearby }.map { it.id })
            }
        }
    }
}

/// L'orologio chiede i lavori o manda una risposta. Se l'app è chiusa non la si
/// apre: glielo si dice.
class WatchAsks : WearableListenerService() {
    override fun onMessageReceived(event: MessageEvent) {
        val app = applicationContext
        val node = event.sourceNodeId
        val data = event.data
        Handler(Looper.getMainLooper()).post {
            val link = WatchLink.current
            when (event.path) {
                WatchLink.ASK -> when {
                    link == null ->
                        WatchLink.give(app, node, WatchLink.BOARD, """{"v":1,"closed":true}""")
                    data.firstOrNull() == 2.toByte() -> link.counted(node)
                    else -> link.asked(node, data.firstOrNull() == 1.toByte())
                }
                WatchLink.ACT -> WatchLink.near(app) { nodes ->
                    if (node in nodes) act(app, link, node, String(data))
                }
            }
        }
    }

    private fun act(app: Context, link: WatchLink?, node: String, text: String) {
        if (link != null) return link.acted(node, text)
        val id = runCatching { JSONObject(text).getString("cid") }.getOrNull() ?: return
        val done = JSONObject(mapOf("cid" to id, "ok" to "no", "why" to "closed"))
        WatchLink.give(app, node, WatchLink.DONE, done.toString())
    }
}
