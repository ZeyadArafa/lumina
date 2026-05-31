package com.example.quote_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray
import kotlin.random.Random

class QuoteWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_NEXT_QUOTE) {
            val prefs = HomeWidgetPlugin.getData(context)
            val quotesJson = prefs.getString(KEY_ALL_QUOTES, null)
            if (quotesJson != null) {
                val quotes = JSONArray(quotesJson)
                val randomIndex = Random.nextInt(quotes.length())
                val quote = quotes.getJSONObject(randomIndex)
                val text = quote.getString("text")

                prefs.edit()
                    .putString("quote_text", text)
                    .putString("widget_quote_data", quote.toString())
                    .apply()

                val manager = AppWidgetManager.getInstance(context)
                val thisWidget = ComponentName(context, QuoteWidgetProvider::class.java)
                val ids = manager.getAppWidgetIds(thisWidget)
                onUpdate(context, manager, ids)
            }
            return
        }
        super.onReceive(context, intent)
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val prefs: SharedPreferences = HomeWidgetPlugin.getData(context)
        val quoteText = prefs.getString("quote_text", "Tap to open Lumina") ?: "Tap to open Lumina"

        val views = RemoteViews(context.packageName, R.layout.quote_widget_layout)
        views.setTextViewText(R.id.widget_quote_text, quoteText)

        // Click on quote text opens the app
        val appIntent = Intent(context, MainActivity::class.java)
        val appPendingIntent = PendingIntent.getActivity(
            context, 0, appIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_quote_text, appPendingIntent)

        // Click on "Next Quote" button triggers native next-quote action
        val nextIntent = Intent(context, QuoteWidgetProvider::class.java).apply {
            action = ACTION_NEXT_QUOTE
        }
        val nextPendingIntent = PendingIntent.getBroadcast(
            context, 1, nextIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_next_button, nextPendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    companion object {
        private const val ACTION_NEXT_QUOTE = "com.example.quote_app.NEXT_QUOTE"
        private const val KEY_ALL_QUOTES = "all_quotes"
    }
}
