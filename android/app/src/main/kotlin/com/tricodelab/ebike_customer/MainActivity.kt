package com.tricodelab.ebike_customer

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.tricodelab.ebike_customer/device_details"
        ).setMethodCallHandler { call, result ->
            if (call.method != "getDeviceDetails") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            // Only non-unique product and software diagnostics, not hardware IDs.
            val model = clean(Build.MODEL)
            val manufacturer = clean(Build.MANUFACTURER)
            val deviceModel = model?.let {
                if (manufacturer == null || it.startsWith(manufacturer, ignoreCase = true))
                    it
                else
                    "$manufacturer $it"
            }
            val appVersion = try {
                val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    packageManager.getPackageInfo(packageName, 0)
                }
                clean(info.versionName)
            } catch (_: Exception) {
                null
            }
            result.success(
                mapOf(
                    "deviceModel" to deviceModel,
                    "osVersion" to clean(Build.VERSION.RELEASE),
                    "appVersion" to appVersion
                ).filterValues { it != null }
            )
        }
    }

    private fun clean(value: String?): String? = value?.trim()?.takeUnless {
        it.isEmpty() || it.equals(Build.UNKNOWN, ignoreCase = true)
    }
}
