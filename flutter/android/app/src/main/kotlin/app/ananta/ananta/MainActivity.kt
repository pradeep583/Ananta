package app.ananta.ananta

import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.Debug
import android.os.Process
import android.os.SystemClock
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Spike measurements that only Android can give: cold start, CPU time and memory. */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Android 12+ fades its splash screen out over the app, which would hide the start of the
        // opening animation. Both are the same plain colour, so it is removed at once instead.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { it.remove() }
        }
    }

    override fun onResume() {
        super.onResume()
        askForFastScreen()
    }

    // Phones with 90 or 120 Hz screens often leave an app at 60 unless it asks. Same resolution,
    // highest rate; the phone may still refuse, for example in battery saver.
    private fun askForFastScreen() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        @Suppress("DEPRECATION")
        val screen = windowManager.defaultDisplay
        val now = screen.mode
        val fastest = screen.supportedModes
            .filter { it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.also {
            it.preferredDisplayModeId = fastest.modeId
            it.preferredRefreshRate = fastest.refreshRate
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "ananta/device").setMethodCallHandler { call, result ->
            val store = getSharedPreferences("spike", Context.MODE_PRIVATE)
            when (call.method) {
                "recordColdStart" -> {
                    // Only the first screen of a new process is a cold start.
                    if (!recorded) {
                        recorded = true
                        val ms = SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()
                        val history = (store.getString("cold", "")!!.split(",").filter { it.isNotEmpty() } + ms.toString()).takeLast(6)
                        store.edit().putString("cold", history.joinToString(",")).apply()
                    }
                    result.success(null)
                }
                // The screen stays on while a workout is open, so the rest buzz can be felt.
                "keepScreenOn" -> {
                    if (call.arguments == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                    result.success(null)
                }
                "info" -> result.success(
                    mapOf(
                        "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
                        "android" to Build.VERSION.RELEASE,
                        "sdk" to Build.VERSION.SDK_INT,
                        "abi" to Build.SUPPORTED_ABIS.first(),
                        "coldStarts" to store.getString("cold", ""),
                    )
                )
                "usage" -> result.success(
                    mapOf("cpuMs" to Process.getElapsedCpuTime().toInt(), "pssKb" to Debug.getPss().toInt())
                )
                else -> result.notImplemented()
            }
        }
    }

    private companion object {
        var recorded = false
    }
}
