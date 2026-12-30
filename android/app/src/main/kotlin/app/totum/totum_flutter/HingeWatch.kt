package app.totum.totum_flutter

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import io.flutter.plugin.common.MethodChannel

/// Dice all'app quanto è aperto il telefono, in gradi (`lib/state/hinge.dart`):
/// serve quando il sistema non le segnala la piega. Alcuni telefoni danno solo
/// 0, 90 e 180. Ascolta soltanto con l'app davanti, e non chiede permessi;
/// dove non c'è una cerniera non dice nulla.
class HingeWatch(context: Context, private val channel: MethodChannel) : SensorEventListener {
    private val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val hinge: Sensor? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            sensors.getDefaultSensor(Sensor.TYPE_HINGE_ANGLE)
        } else {
            null
        }

    fun start() {
        hinge?.let { sensors.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL) }
    }

    fun stop() = sensors.unregisterListener(this)

    override fun onSensorChanged(event: SensorEvent) {
        channel.invokeMethod("angle", event.values[0].toDouble())
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
}
