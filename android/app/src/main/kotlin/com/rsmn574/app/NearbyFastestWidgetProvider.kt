package com.rsmn574.app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.Bundle
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import androidx.core.content.ContextCompat
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONException
import org.json.JSONObject
import java.util.Date

/**
 * 桌面小工具「附近最快」。
 *
 * 資料由 Flutter（`NearbyFastestWidgetSync`）以 JSON 寫入 [PAYLOAD_KEY]：文字已依 App 語言翻譯，
 * 時間是 epoch 毫秒。這裡只負責排版，並隱藏「最晚出門時間」已過（走過去已經來不及）的班次；
 * Flutter 會排程在這些時間點重繪。不會自行聯網或定位。
 */
class NearbyFastestWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val payload = parse(widgetData.getString(PAYLOAD_KEY, null))
        val now = System.currentTimeMillis()
        for (id in appWidgetIds) {
            val rows = rowsFor(appWidgetManager.getAppWidgetOptions(id))
            appWidgetManager.updateAppWidget(id, render(context, payload, now, rows))
        }
    }

    /** 使用者調整小工具大小後，依新的高度重新排版。 */
    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val payload = parse(HomeWidgetPlugin.getData(context).getString(PAYLOAD_KEY, null))
        appWidgetManager.updateAppWidget(
            appWidgetId,
            render(context, payload, System.currentTimeMillis(), rowsFor(newOptions)),
        )
    }

    private fun render(context: Context, payload: Payload?, now: Long, maxRows: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_nearby_fastest)
        val link = payload?.link?.takeIf { it.isNotEmpty() } ?: DEFAULT_LINK
        views.setOnClickPendingIntent(
            R.id.nearby_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(link)),
        )
        views.setOnClickPendingIntent(
            R.id.nearby_refresh,
            HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse(REFRESH_URI)),
        )
        for (ids in ROW_IDS) views.setViewVisibility(ids.container, View.GONE)

        if (payload == null) {
            views.setTextViewText(R.id.nearby_updated, "")
            views.setViewVisibility(R.id.nearby_message, View.VISIBLE)
            return views
        }

        val timeFormat = DateFormat.getTimeFormat(context)
        views.setTextViewText(R.id.nearby_title, payload.label("title"))
        views.setTextViewText(R.id.nearby_updated, subtitle(payload, timeFormat))

        // 走過去已經來不及的班次（最晚出門時間已過 30 秒以上）不顯示。
        val rows = payload.rows.filter { it.leaveBy >= now - PASSED_GRACE_MS }.take(maxRows)
        val message = when {
            payload.state == "noLocation" -> payload.label("noLocation")
            payload.state == "error" && payload.rows.isEmpty() -> payload.label("failed")
            payload.state == "error" -> payload.label("stale")
            rows.isEmpty() -> payload.label("empty")
            payload.notice.isNotEmpty() -> payload.notice
            else -> ""
        }
        views.setTextViewText(R.id.nearby_message, message)
        views.setViewVisibility(R.id.nearby_message, if (message.isEmpty()) View.GONE else View.VISIBLE)

        ROW_IDS.forEachIndexed { index, ids ->
            val row = rows.getOrNull(index) ?: return@forEachIndexed
            views.setViewVisibility(ids.container, View.VISIBLE)
            views.setTextViewText(ids.line, row.line)
            views.setTextViewText(ids.head, row.head)
            views.setTextViewText(ids.sub, row.sub)
            val time = timeFormat.format(Date(row.at))
            if (row.live) {
                views.setTextViewText(ids.time, time)
                views.setTextColor(ids.time, ContextCompat.getColor(context, R.color.widget_accent))
            } else {
                // 時刻表（非即時）：加「約」並用次要文字色，不只靠顏色區分。
                val approx = payload.label("approx")
                views.setTextViewText(ids.time, if (approx.isEmpty()) time else "$approx $time")
                views.setTextColor(ids.time, ContextCompat.getColor(context, R.color.widget_text_secondary))
            }
        }
        return views
    }

    /** 「更新 上午8:15 · 位置 上午8:10」（依手機 12／24 小時制）。 */
    private fun subtitle(payload: Payload, timeFormat: java.text.DateFormat): String {
        val parts = mutableListOf<String>()
        payload.updatedAt?.let {
            parts += payload.label("updated").replace(TIME_PLACEHOLDER, timeFormat.format(Date(it)))
        }
        payload.locationAt?.let {
            parts += payload.label("location").replace(TIME_PLACEHOLDER, timeFormat.format(Date(it)))
        }
        return parts.filter { it.isNotBlank() }.joinToString(" · ")
    }

    private data class Row(
        val line: String,
        val head: String,
        val sub: String,
        val at: Long,
        val leaveBy: Long,
        val live: Boolean,
    )

    private data class Payload(
        val state: String,
        val updatedAt: Long?,
        val locationAt: Long?,
        val link: String,
        val notice: String,
        val labels: Map<String, String>,
        val rows: List<Row>,
    ) {
        fun label(key: String): String = labels[key].orEmpty()
    }

    private class RowIds(val container: Int, val line: Int, val head: Int, val time: Int, val sub: Int)

    companion object {
        /** 與 Flutter `NearbyFastestWidgetSync.payloadKey` 一致。 */
        const val PAYLOAD_KEY = "nearby_fastest_payload"
        private const val PAYLOAD_VERSION = 1
        private const val PASSED_GRACE_MS = 30_000L

        /** 與 Flutter `FavoriteStopsWidgetPayload.timePlaceholder` 一致。 */
        private const val TIME_PLACEHOLDER = "{time}"
        private const val DEFAULT_LINK = "taiwantransit://widget/nearby"

        /** 與 Flutter `NearbyFastestWidgetSync.refreshPath` 一致（背景入口依此分派）。 */
        private const val REFRESH_URI = "taiwantransit://widget/nearby-fastest/refresh"

        // 由 gen_nearby_widget_res.py 產生：5 列。
        private val ROW_IDS = listOf(
            RowIds(R.id.nearby_row0, R.id.nearby_row0_line, R.id.nearby_row0_head, R.id.nearby_row0_time, R.id.nearby_row0_sub),
            RowIds(R.id.nearby_row1, R.id.nearby_row1_line, R.id.nearby_row1_head, R.id.nearby_row1_time, R.id.nearby_row1_sub),
            RowIds(R.id.nearby_row2, R.id.nearby_row2_line, R.id.nearby_row2_head, R.id.nearby_row2_time, R.id.nearby_row2_sub),
            RowIds(R.id.nearby_row3, R.id.nearby_row3_line, R.id.nearby_row3_head, R.id.nearby_row3_time, R.id.nearby_row3_sub),
            RowIds(R.id.nearby_row4, R.id.nearby_row4_line, R.id.nearby_row4_head, R.id.nearby_row4_time, R.id.nearby_row4_sub),
        )

        /** 依小工具高度（dp）決定顯示幾班：標題列約 52dp、每班兩行約 44dp。 */
        private fun rowsFor(options: Bundle?): Int {
            val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
                ?.takeIf { it > 0 }
                ?: options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
                ?: 0
            return when {
                height <= 0 -> 3
                height < 150 -> 2
                height < 200 -> 3
                height < 260 -> 4
                else -> ROW_IDS.size
            }
        }

        private fun parse(raw: String?): Payload? {
            if (raw.isNullOrEmpty()) return null
            return try {
                val json = JSONObject(raw)
                if (json.optInt("v") != PAYLOAD_VERSION) return null
                val labelsJson = json.optJSONObject("labels")
                val labels = buildMap {
                    labelsJson?.keys()?.forEach { key -> put(key, labelsJson.optString(key)) }
                }
                val rowsJson = json.optJSONArray("rows")
                val rows = buildList {
                    for (i in 0 until (rowsJson?.length() ?: 0)) {
                        val row = rowsJson!!.optJSONObject(i) ?: continue
                        val at = row.optLong("at", -1L)
                        if (at <= 0) continue
                        add(
                            Row(
                                line = row.optString("line"),
                                head = row.optString("head"),
                                sub = row.optString("sub"),
                                at = at,
                                leaveBy = row.optLong("leaveBy", at),
                                live = row.optBoolean("live", true),
                            ),
                        )
                    }
                }
                Payload(
                    state = json.optString("state"),
                    updatedAt = json.optLong("updatedAt", -1L).takeIf { it > 0 },
                    locationAt = json.optLong("locationAt", -1L).takeIf { it > 0 },
                    link = json.optString("link"),
                    notice = json.optString("notice"),
                    labels = labels,
                    rows = rows,
                )
            } catch (e: JSONException) {
                null
            }
        }
    }
}
