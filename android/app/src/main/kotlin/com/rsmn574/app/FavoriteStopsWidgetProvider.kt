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
 * 桌面小工具「收藏站牌」。
 *
 * 資料由 Flutter（`FavoriteStopsWidgetSync`）以 JSON 寫入 [PAYLOAD_KEY]；文字已依 App 語言翻譯，
 * 時間是 epoch 毫秒。這裡只負責排版，並隱藏已過站的班次（Flutter 會排程在每班車到站時重繪），
 * 不會自行聯網。
 */
class FavoriteStopsWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val payload = parse(widgetData.getString(PAYLOAD_KEY, null))
        val now = System.currentTimeMillis()
        for (id in appWidgetIds) {
            val capacity = capacityFor(appWidgetManager.getAppWidgetOptions(id))
            appWidgetManager.updateAppWidget(id, render(context, payload, now, capacity))
        }
    }

    /** 使用者調整小工具大小後，依新的高度重新排版（不需要 App 重新寫入資料）。 */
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
            render(context, payload, System.currentTimeMillis(), capacityFor(newOptions)),
        )
    }

    private fun render(context: Context, payload: Payload?, now: Long, capacity: Capacity): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_favorite_stops)

        views.setOnClickPendingIntent(
            R.id.widget_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(OPEN_URI)),
        )
        views.setOnClickPendingIntent(
            R.id.widget_refresh,
            HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse(REFRESH_URI)),
        )

        for (s in STOP_IDS.indices) views.setViewVisibility(STOP_IDS[s].container, View.GONE)

        if (payload == null) {
            // 放上桌面後、App 尚未寫入資料：顯示版面預設的「開啟 App 以載入」。
            views.setTextViewText(R.id.widget_updated, "")
            views.setViewVisibility(R.id.widget_message, View.VISIBLE)
            return views
        }

        val timeFormat = DateFormat.getTimeFormat(context)
        views.setTextViewText(R.id.widget_title, payload.label("title"))
        // labels.updated 是範本（「更新 {time}」）：依手機的 12／24 小時制填入，與班次時間一致。
        val updated = payload.updatedAt?.let {
            payload.label("updated").replace(TIME_PLACEHOLDER, timeFormat.format(Date(it)))
        }.orEmpty()
        views.setTextViewText(R.id.widget_updated, updated)

        val message = when {
            payload.state == "empty" -> payload.label("empty")
            payload.state == "error" && payload.stops.isEmpty() -> payload.label("failed")
            payload.state == "error" -> payload.label("stale")
            else -> ""
        }
        views.setTextViewText(R.id.widget_message, message)
        views.setViewVisibility(R.id.widget_message, if (message.isEmpty()) View.GONE else View.VISIBLE)

        payload.stops.take(capacity.stops).forEachIndexed { s, stop ->
            val ids = STOP_IDS[s]
            views.setViewVisibility(ids.container, View.VISIBLE)
            views.setTextViewText(ids.name, stop.name)
            // 點站牌（含其班次）開啟 App 內該站的到站詳情；沒有連結時沿用整個小工具的「開啟 App」。
            if (stop.link.isNotEmpty()) {
                views.setOnClickPendingIntent(
                    ids.container,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(stop.link)),
                )
            }

            // 已過站（超過 30 秒）的班次不顯示。
            val rows = stop.rows.filter { it.at >= now - PASSED_GRACE_MS }.take(capacity.rows)
            val stopMessage = when {
                stop.failed -> payload.label("stopFailed")
                rows.isEmpty() -> payload.label("noDeparture")
                else -> ""
            }
            views.setTextViewText(ids.message, stopMessage)
            views.setViewVisibility(ids.message, if (stopMessage.isEmpty()) View.GONE else View.VISIBLE)

            ids.rows.forEachIndexed { r, rowIds ->
                val row = rows.getOrNull(r)
                if (row == null) {
                    views.setViewVisibility(rowIds.container, View.GONE)
                } else {
                    views.setViewVisibility(rowIds.container, View.VISIBLE)
                    views.setTextViewText(rowIds.line, row.line)
                    views.setTextViewText(rowIds.head, row.head)
                    val time = timeFormat.format(Date(row.at))
                    if (row.live) {
                        views.setTextViewText(rowIds.time, time)
                        views.setTextColor(rowIds.time, ContextCompat.getColor(context, R.color.widget_accent))
                    } else {
                        // 時刻表（非即時）：加「約」並用次要文字色，不只靠顏色區分。
                        val approx = payload.label("approx")
                        views.setTextViewText(rowIds.time, if (approx.isEmpty()) time else "$approx $time")
                        views.setTextColor(rowIds.time, ContextCompat.getColor(context, R.color.widget_text_secondary))
                    }
                }
            }
        }
        return views
    }

    private data class Row(val line: String, val head: String, val at: Long, val live: Boolean)

    private data class Stop(val name: String, val failed: Boolean, val link: String, val rows: List<Row>)

    private data class Payload(
        val state: String,
        val updatedAt: Long?,
        val labels: Map<String, String>,
        val stops: List<Stop>,
    ) {
        fun label(key: String): String = labels[key].orEmpty()
    }

    /** 依小工具大小可顯示的站數與每站班次數。 */
    private data class Capacity(val stops: Int, val rows: Int)

    private class RowIds(val container: Int, val line: Int, val head: Int, val time: Int)

    private class StopIds(val container: Int, val name: Int, val message: Int, val rows: List<RowIds>)

    companion object {
        /** 與 Flutter `FavoriteStopsWidgetSync.payloadKey` 一致。 */
        const val PAYLOAD_KEY = "favorite_stops_payload"
        private const val PAYLOAD_VERSION = 1
        private const val PASSED_GRACE_MS = 30_000L

        /** 與 Flutter `FavoriteStopsWidgetPayload.timePlaceholder` 一致。 */
        private const val TIME_PLACEHOLDER = "{time}"
        private const val OPEN_URI = "taiwantransit://widget/favorite-stops"
        private const val REFRESH_URI = "taiwantransit://widget/favorite-stops/refresh"

        // 由 gen_widget_res.py 產生：4 站 × 4 班。
        private val STOP_IDS = listOf(
            StopIds(
                R.id.stop0, R.id.stop0_name, R.id.stop0_message,
                listOf(
                    RowIds(R.id.stop0_row0, R.id.stop0_row0_line, R.id.stop0_row0_head, R.id.stop0_row0_time),
                    RowIds(R.id.stop0_row1, R.id.stop0_row1_line, R.id.stop0_row1_head, R.id.stop0_row1_time),
                    RowIds(R.id.stop0_row2, R.id.stop0_row2_line, R.id.stop0_row2_head, R.id.stop0_row2_time),
                    RowIds(R.id.stop0_row3, R.id.stop0_row3_line, R.id.stop0_row3_head, R.id.stop0_row3_time),
                ),
            ),
            StopIds(
                R.id.stop1, R.id.stop1_name, R.id.stop1_message,
                listOf(
                    RowIds(R.id.stop1_row0, R.id.stop1_row0_line, R.id.stop1_row0_head, R.id.stop1_row0_time),
                    RowIds(R.id.stop1_row1, R.id.stop1_row1_line, R.id.stop1_row1_head, R.id.stop1_row1_time),
                    RowIds(R.id.stop1_row2, R.id.stop1_row2_line, R.id.stop1_row2_head, R.id.stop1_row2_time),
                    RowIds(R.id.stop1_row3, R.id.stop1_row3_line, R.id.stop1_row3_head, R.id.stop1_row3_time),
                ),
            ),
            StopIds(
                R.id.stop2, R.id.stop2_name, R.id.stop2_message,
                listOf(
                    RowIds(R.id.stop2_row0, R.id.stop2_row0_line, R.id.stop2_row0_head, R.id.stop2_row0_time),
                    RowIds(R.id.stop2_row1, R.id.stop2_row1_line, R.id.stop2_row1_head, R.id.stop2_row1_time),
                    RowIds(R.id.stop2_row2, R.id.stop2_row2_line, R.id.stop2_row2_head, R.id.stop2_row2_time),
                    RowIds(R.id.stop2_row3, R.id.stop2_row3_line, R.id.stop2_row3_head, R.id.stop2_row3_time),
                ),
            ),
            StopIds(
                R.id.stop3, R.id.stop3_name, R.id.stop3_message,
                listOf(
                    RowIds(R.id.stop3_row0, R.id.stop3_row0_line, R.id.stop3_row0_head, R.id.stop3_row0_time),
                    RowIds(R.id.stop3_row1, R.id.stop3_row1_line, R.id.stop3_row1_head, R.id.stop3_row1_time),
                    RowIds(R.id.stop3_row2, R.id.stop3_row2_line, R.id.stop3_row2_head, R.id.stop3_row2_time),
                    RowIds(R.id.stop3_row3, R.id.stop3_row3_line, R.id.stop3_row3_head, R.id.stop3_row3_time),
                ),
            ),
        )

        /**
         * 依小工具高度（dp）決定顯示量：標題列約 48dp、每站站名約 22dp、每班約 24dp。
         * 直向時桌面回報的高度是 maxHeight，橫向是 minHeight；取直向值。
         */
        private fun capacityFor(options: Bundle?): Capacity {
            val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
                ?.takeIf { it > 0 }
                ?: options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
                ?: 0
            return when {
                height <= 0 -> Capacity(stops = 2, rows = 3) // 尚未取得大小：預設 4×2 格
                height < 150 -> Capacity(stops = 1, rows = 2)
                height < 230 -> Capacity(stops = 2, rows = 3)
                height < 330 -> Capacity(stops = 3, rows = 3)
                else -> Capacity(stops = STOP_IDS.size, rows = STOP_IDS.first().rows.size)
            }
        }

        /** 解析失敗或版本不符時回傳 null（顯示「開啟 App 以載入」）。 */
        private fun parse(raw: String?): Payload? {
            if (raw.isNullOrEmpty()) return null
            return try {
                val json = JSONObject(raw)
                if (json.optInt("v") != PAYLOAD_VERSION) return null
                val labelsJson = json.optJSONObject("labels")
                val labels = buildMap {
                    labelsJson?.keys()?.forEach { key -> put(key, labelsJson.optString(key)) }
                }
                val stopsJson = json.optJSONArray("stops")
                val stops = buildList {
                    for (i in 0 until (stopsJson?.length() ?: 0)) {
                        val stop = stopsJson!!.optJSONObject(i) ?: continue
                        val rowsJson = stop.optJSONArray("rows")
                        val rows = buildList {
                            for (j in 0 until (rowsJson?.length() ?: 0)) {
                                val row = rowsJson!!.optJSONObject(j) ?: continue
                                val at = row.optLong("at", -1L)
                                if (at <= 0) continue
                                add(Row(row.optString("line"), row.optString("head"), at, row.optBoolean("live", true)))
                            }
                        }
                        add(Stop(stop.optString("name"), stop.optBoolean("failed"), stop.optString("link"), rows))
                    }
                }
                val updatedAt = json.optLong("updatedAt", -1L).takeIf { it > 0 }
                Payload(json.optString("state"), updatedAt, labels, stops)
            } catch (e: JSONException) {
                null
            }
        }
    }
}
