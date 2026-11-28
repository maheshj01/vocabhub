package com.vocabhub.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Locale

/**
 * Word of the day home screen widget. The Flutter app writes the word into
 * HomeWidget's SharedPreferences (see lib/services/services/home_widget_service.dart)
 * and asks for a redraw; this only renders what is stored.
 *
 * One provider, three layouts picked by the widget's size: small (2x2),
 * medium (4x2) and large (4x4).
 */
class WordOfTheDayWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = WordData.from(widgetData)
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context, data, appWidgetManager.getAppWidgetOptions(id)))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        // Below Android 12 the layout is chosen here from the new size.
        val data = WordData.from(HomeWidgetPlugin.getData(context))
        appWidgetManager.updateAppWidget(appWidgetId, buildViews(context, data, newOptions))
    }

    private fun buildViews(context: Context, data: WordData, options: Bundle): RemoteViews {
        val small = render(context, data, R.layout.widget_wod_small)
        val medium = render(context, data, R.layout.widget_wod_medium)
        val large = render(context, data, R.layout.widget_wod_large)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // The launcher picks the largest layout that fits as the user resizes.
            return RemoteViews(
                mapOf(
                    SizeF(110f, 110f) to small,
                    SizeF(250f, 110f) to medium,
                    SizeF(250f, 260f) to large,
                ),
            )
        }

        val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
        val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
        return when {
            width < 250 -> small
            height >= 260 -> large
            else -> medium
        }
    }

    private fun render(context: Context, data: WordData, layout: Int): RemoteViews {
        val views = RemoteViews(context.packageName, layout)
        val hasWord = data.word.isNotEmpty()

        views.setTextViewText(
            R.id.wod_word,
            if (hasWord) data.word.uppercase(Locale.getDefault()) else context.getString(R.string.wod_widget_empty_word),
        )
        views.setTextViewText(
            R.id.wod_meaning,
            if (hasWord) data.meaning else context.getString(R.string.wod_widget_empty_meaning),
        )

        if (layout != R.layout.widget_wod_small) {
            views.setTextViewText(R.id.wod_date, data.formattedDate)
            views.setViewVisibility(R.id.wod_date, if (data.formattedDate.isEmpty()) View.GONE else View.VISIBLE)
        }

        if (layout == R.layout.widget_wod_large) {
            val chips = intArrayOf(R.id.wod_synonym_1, R.id.wod_synonym_2, R.id.wod_synonym_3)
            chips.forEachIndexed { i, chipId ->
                val synonym = data.synonyms.getOrNull(i)
                views.setTextViewText(chipId, synonym.orEmpty())
                views.setViewVisibility(chipId, if (synonym == null) View.GONE else View.VISIBLE)
            }
            views.setViewVisibility(R.id.wod_synonyms, if (data.synonyms.isEmpty()) View.GONE else View.VISIBLE)

            views.setTextViewText(R.id.wod_example, "“${data.example}”")
            views.setViewVisibility(R.id.wod_example, if (data.example.isEmpty()) View.GONE else View.VISIBLE)
        }

        val launch = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
        views.setOnClickPendingIntent(android.R.id.background, launch)
        return views
    }

    private data class WordData(
        val word: String,
        val meaning: String,
        val synonyms: List<String>,
        val example: String,
        val formattedDate: String,
    ) {
        companion object {
            // Keys written by HomeWidgetService.
            private val whitespace = Regex("\\s+")

            // Collapse stray line breaks/spaces from the database; the widget wraps text itself.
            private fun SharedPreferences.text(key: String): String =
                getString(key, null).orEmpty().replace(whitespace, " ").trim()

            fun from(prefs: SharedPreferences): WordData {
                val synonyms = prefs.getString("wod_synonyms", null)
                    ?.split("|")
                    ?.map { it.trim() }
                    ?.filter { it.isNotEmpty() }
                    .orEmpty()
                return WordData(
                    word = prefs.text("wod_word"),
                    meaning = prefs.text("wod_meaning"),
                    synonyms = synonyms,
                    example = prefs.text("wod_example"),
                    formattedDate = formatDate(prefs.getString("wod_date", null)),
                )
            }

            private fun formatDate(iso: String?): String {
                if (iso.isNullOrEmpty()) return ""
                return try {
                    // Dart's toIso8601String() on a local DateTime: 2026-11-28T09:15:00.000
                    val parsed = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", Locale.US).parse(iso.take(19))
                    if (parsed == null) "" else SimpleDateFormat("EEE, MMM d", Locale.getDefault()).format(parsed)
                } catch (e: Exception) {
                    ""
                }
            }
        }
    }
}
