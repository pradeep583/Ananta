package app.akhada.akhada

import android.content.Context
import android.os.Build
import android.os.Debug
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Spike measurements that only Android can give: cold start, CPU time and memory. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "akhada/device").setMethodCallHandler { call, result ->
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
