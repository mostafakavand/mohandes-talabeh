package ir.chelle.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class ChelleWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateSingleWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "chelle_widget_prefs"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, ChelleWidgetProvider::class.java)
            )
            for (id in ids) {
                updateSingleWidget(context, manager, id)
            }
        }

        private fun updateSingleWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val dateLabel = prefs.getString("dateLabel", "امروز") ?: "امروز"
            val countText = prefs.getString("countText", "مهندس طلبه • ثبت عادت‌ها")
                ?: "مهندس طلبه • ثبت عادت‌ها"
            val percent = prefs.getInt("progressPercent", 0).coerceIn(0, 100)
            val summary = prefs.getString(
                "summaryLines",
                "برای مشاهده و ثبت وضعیت عادت‌های امروز لمس کنید"
            ) ?: "برای مشاهده و ثبت وضعیت عادت‌های امروز لمس کنید"

            val views = RemoteViews(context.packageName, R.layout.chelle_widget)
            views.setTextViewText(R.id.widget_date, dateLabel)
            views.setTextViewText(R.id.widget_count, countText)
            views.setTextViewText(R.id.widget_percent, "${toPersianDigits(percent)}٪")
            views.setProgressBar(R.id.widget_progress_bar, 100, percent, false)
            views.setTextViewText(R.id.widget_summary, summary)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        private fun toPersianDigits(num: Int): String {
            val en = charArrayOf('0', '1', '2', '3', '4', '5', '6', '7', '8', '9')
            val fa = charArrayOf('۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹')
            val sb = StringBuilder()
            for (ch in num.toString()) {
                val idx = en.indexOf(ch)
                sb.append(if (idx >= 0) fa[idx] else ch)
            }
            return sb.toString()
        }
    }
}
