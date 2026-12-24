package app.vertido.vertido

import android.media.AudioManager
import android.media.ToneGenerator
import android.os.VibrationEffect
import android.os.Vibrator
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var tono: ToneGenerator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "vertido/dispositivo")
            .setMethodCallHandler { llamada, respuesta ->
                when (llamada.method) {
                    "pantallaActiva" -> {
                        pantallaActiva(llamada.arguments as Boolean)
                        respuesta.success(null)
                    }
                    "avisar" -> {
                        avisar(llamada.argument<Boolean>("paso")!!, llamada.argument<Boolean>("sonido")!!)
                        respuesta.success(null)
                    }
                    else -> respuesta.notImplemented()
                }
            }
    }

    private fun pantallaActiva(activa: Boolean) {
        val bandera = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (activa) window.addFlags(bandera) else window.clearFlags(bandera)
    }

    /** Preaviso: un pulso corto. Paso: dos pulsos y un tono más largo. */
    private fun avisar(paso: Boolean, sonido: Boolean) {
        val pulsos = if (paso) longArrayOf(0, 250, 120, 250) else longArrayOf(0, 120)
        getSystemService(Vibrator::class.java)?.vibrate(VibrationEffect.createWaveform(pulsos, -1))
        if (!sonido) return
        if (tono == null) {
            // Algunos teléfonos no entregan el generador si el audio está ocupado.
            tono = runCatching { ToneGenerator(AudioManager.STREAM_MUSIC, 90) }.getOrNull()
        }
        tono?.startTone(
            if (paso) ToneGenerator.TONE_PROP_BEEP2 else ToneGenerator.TONE_PROP_BEEP,
            if (paso) 400 else 150,
        )
    }

    override fun onDestroy() {
        tono?.release()
        tono = null
        super.onDestroy()
    }
}
