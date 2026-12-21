package ir.chelle.app

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "ir.chelle.app/widget"
        ).setMethodCallHandler { call, result ->
            if (call.method == "updateWidget") {
                val prefs = applicationContext.getSharedPreferences(
                    ChelleWidgetProvider.PREFS_NAME,
                    Context.MODE_PRIVATE
                )
                prefs.edit()
                    .putString("dateLabel", call.argument<String>("dateLabel") ?: "امروز")
                    .putString("countText", call.argument<String>("countText") ?: "")
                    .putInt("progressPercent", call.argument<Int>("progressPercent") ?: 0)
                    .putString("summaryLines", call.argument<String>("summaryLines") ?: "")
                    .apply()
                ChelleWidgetProvider.updateAllWidgets(applicationContext)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }
}
