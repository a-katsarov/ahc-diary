// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

/** Widget за началния екран и, където телефонът позволява, за заключения. */
class QuickRecordWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_START -> {
                val child = intent.getStringExtra(EXTRA_CHILD) ?: return
                val failed = QuickRecordStore.of(context).start(child) == QuickResult.FAILED
                refresh(context, if (failed) child else null)
                QuickRecordPlugin.notifyApp()
            }
            ACTION_UNDO -> {
                val episode = intent.data?.lastPathSegment
                val child = intent.getStringExtra(EXTRA_CHILD) ?: return
                val store = QuickRecordStore.of(context)
                val running = store.state()?.let { store.running(it, child) }
                // Стар бутон не отменя друг пристъп.
                if (running != null && running.id == episode) store.undo(running)
                refresh(context)
                QuickRecordPlugin.notifyApp()
            }
            // Броячът се смята от часовника на телефона.
            ACTION_REFRESH,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_LOCALE_CHANGED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            -> refresh(context)
            else -> super.onReceive(context, intent)
        }
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) =
        refresh(context)

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = refresh(context)

    companion object {
        private const val ACTION_START = "org.ahcbg.diary.QUICK_START"
        private const val ACTION_UNDO = "org.ahcbg.diary.QUICK_UNDO"
        private const val ACTION_REFRESH = "org.ahcbg.diary.QUICK_REFRESH"
        private const val EXTRA_CHILD = "child"

        /** Най-малката ширина на бутон за едно дете и височина на ред, в dp. */
        private const val CELL_WIDTH = 140
        private const val ROW_HEIGHT = 64
        private const val DAILY_HEIGHT = 56
        private const val PADDING = 16

        internal fun refresh(context: Context, failedChild: String? = null) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, QuickRecordWidget::class.java))
            if (ids.isEmpty()) return
            val store = QuickRecordStore.of(context)
            val state = store.state()
            if (state != null) scheduleNextChange(context, store, state)
            for (id in ids) {
                manager.updateAppWidget(
                    id,
                    render(context, store, state, manager.getAppWidgetOptions(id), failedChild),
                )
            }
        }

        /** Когато отмяната изтече или пристъпът стане отдавнашен, бутонът до
         *  него се сменя. Без будене. */
        private fun scheduleNextChange(context: Context, store: QuickRecordStore, state: QuickState) {
            val now = System.currentTimeMillis()
            val next = (state.children + QuickChild.LATER)
                .mapNotNull { store.running(state, it.id) }
                .flatMap { listOfNotNull(it.undoEndsAt(), it.recentUntil()) }
                .filter { it > now }
                .minOrNull() ?: return
            context.getSystemService(AlarmManager::class.java)?.setAndAllowWhileIdle(
                AlarmManager.RTC,
                next + 1_000,
                broadcast(context, Intent(ACTION_REFRESH)),
            )
        }

        private fun broadcast(context: Context, intent: Intent): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                intent.setClass(context, QuickRecordWidget::class.java),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )

        private fun render(
            context: Context,
            store: QuickRecordStore,
            state: QuickState?,
            options: Bundle,
            failedChild: String?,
        ): RemoteViews {
            val look = QuickRecordLook(context, state)
            val views = RemoteViews(context.packageName, R.layout.quick_record_widget)
            look.panel(views, android.R.id.background)
            views.removeAllViews(R.id.quick_record_rows)

            val width = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
                .let { if (it > 0) it else 180 }
            val height = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
                .let { if (it > 0) it else 110 }
            val daily = height >= PADDING + DAILY_HEIGHT + 40
            views.setViewVisibility(R.id.quick_record_daily, if (daily) View.VISIBLE else View.GONE)
            views.setTextViewText(
                R.id.quick_record_daily,
                look.text.getString(R.string.quick_record_daily),
            )
            look.soft(views, R.id.quick_record_daily)
            look.textColor(views, R.id.quick_record_daily)
            views.setOnClickPendingIntent(
                R.id.quick_record_daily,
                QuickRecordOpen.intent(context, QuickRecordOpen.DAILY),
            )

            val children = state?.children.orEmpty()
            val rowsHeight = height - PADDING - if (daily) DAILY_HEIGHT else 0
            val columns = (width / CELL_WIDTH).coerceIn(1, children.size.coerceAtLeast(1))
            val rows = (rowsHeight / ROW_HEIGHT).coerceAtLeast(1)
            val fits = columns * rows
            // Без избрано дете тесният widget записва, а приложението пита чие е.
            val undecided = children.size > fits && state?.buttonChild == null
            if (state == null || children.isEmpty()) {
                val row = RemoteViews(context.packageName, R.layout.quick_record_row)
                row.addView(R.id.quick_record_row, emptyCell(context, look))
                views.addView(R.id.quick_record_rows, row)
                return views
            }
            // Детето на бутона е първо и остава, когато за другите няма място.
            val shown = if (undecided) listOf(QuickChild.LATER) else children.sortedBy { it.id != state.buttonChild }
                .take(fits)
                .sortedBy { it.number }
            for (group in shown.chunked(columns)) {
                val row = RemoteViews(context.packageName, R.layout.quick_record_row)
                for (child in group) {
                    val running = store.running(state, child.id)
                    row.addView(
                        R.id.quick_record_row,
                        if (running == null) {
                            startCell(context, look, state, child, child.id == failedChild)
                        } else {
                            runningCell(context, look, state, child, running, child.id == failedChild)
                        },
                    )
                }
                views.addView(R.id.quick_record_rows, row)
            }
            return views
        }

        private fun emptyCell(context: Context, look: QuickRecordLook): RemoteViews {
            val cell = RemoteViews(context.packageName, R.layout.quick_record_start)
            val text = look.text.getString(R.string.quick_record_setup)
            look.button(cell, R.id.quick_record_start)
            look.buttonTextColor(cell, R.id.quick_record_start_text)
            cell.setTextViewText(R.id.quick_record_start_text, text)
            cell.setContentDescription(R.id.quick_record_start, text)
            cell.setOnClickPendingIntent(
                R.id.quick_record_start,
                QuickRecordOpen.intent(context, QuickRecordOpen.SETUP),
            )
            return cell
        }

        private fun startCell(
            context: Context,
            look: QuickRecordLook,
            state: QuickState,
            child: QuickChild,
            failed: Boolean,
        ): RemoteViews {
            val cell = RemoteViews(context.packageName, R.layout.quick_record_start)
            val title = look.text.getString(
                if (failed) R.string.quick_record_failed else R.string.quick_record_episode,
            )
            val label = look.text.quickRecordLabel(state, child)
            look.button(cell, R.id.quick_record_start)
            look.buttonTextColor(cell, R.id.quick_record_start_text)
            look.buttonTextColor(cell, R.id.quick_record_start_name)
            cell.setTextViewText(R.id.quick_record_start_text, title)
            if (label != null) {
                cell.setViewVisibility(R.id.quick_record_start_child, View.VISIBLE)
                cell.setTextViewText(R.id.quick_record_start_name, label)
                cell.setInt(R.id.quick_record_start_dot, "setColorFilter", child.color)
            }
            cell.setContentDescription(
                R.id.quick_record_start,
                listOfNotNull(title, look.text.quickRecordSpokenLabel(state, child))
                    .joinToString(", "),
            )
            cell.setOnClickPendingIntent(R.id.quick_record_start, start(context, child))
            return cell
        }

        private fun start(context: Context, child: QuickChild): PendingIntent {
            val uri = Uri.Builder().scheme("diary").authority("start").appendPath(child.id).build()
            return broadcast(context, Intent(ACTION_START, uri).putExtra(EXTRA_CHILD, child.id))
        }

        private fun runningCell(
            context: Context,
            look: QuickRecordLook,
            state: QuickState,
            child: QuickChild,
            running: QuickRunning,
            failed: Boolean,
        ): RemoteViews {
            val cell = RemoteViews(context.packageName, R.layout.quick_record_running)
            val label = look.text.quickRecordLabel(state, child)
            val since = look.text.getString(R.string.quick_record_since, running.time())
            look.soft(cell, R.id.quick_record_running_panel)
            look.textColor(cell, R.id.quick_record_clock)
            look.textColor(cell, R.id.quick_record_running_text)
            val elapsed = System.currentTimeMillis() - running.at
            cell.setChronometer(
                R.id.quick_record_clock,
                SystemClock.elapsedRealtime() - elapsed.coerceAtLeast(0),
                null,
                true,
            )
            // Двете заедно не се събират; колко тече, казва броячът отгоре.
            val failure = if (failed) look.text.getString(R.string.quick_record_failed) else null
            cell.setTextViewText(R.id.quick_record_running_text, failure ?: label ?: since)
            if (failed) cell.setInt(R.id.quick_record_running_text, "setMaxLines", 3)
            if (label != null) {
                cell.setViewVisibility(R.id.quick_record_running_dot, View.VISIBLE)
                cell.setInt(R.id.quick_record_running_dot, "setColorFilter", child.color)
            }
            cell.setContentDescription(
                R.id.quick_record_running,
                listOfNotNull(
                    failure,
                    look.text.getString(R.string.quick_record_running),
                    look.text.quickRecordSpokenLabel(state, child),
                    since,
                ).joinToString(", "),
            )
            cell.setOnClickPendingIntent(
                R.id.quick_record_running,
                QuickRecordOpen.intent(context, QuickRecordOpen.episode(child.id)),
            )
            if (running.canUndo(System.currentTimeMillis())) {
                look.button(cell, R.id.quick_record_undo)
                look.buttonTextColor(cell, R.id.quick_record_undo)
                cell.setTextViewText(
                    R.id.quick_record_undo,
                    look.text.getString(R.string.quick_record_undo),
                )
                cell.setContentDescription(
                    R.id.quick_record_undo,
                    listOfNotNull(
                        look.text.getString(R.string.quick_record_undo_label, running.time()),
                        look.text.quickRecordSpokenLabel(state, child),
                    ).joinToString(", "),
                )
                val uri = Uri.Builder().scheme("diary").authority("undo")
                    .appendPath(running.id).build()
                cell.setOnClickPendingIntent(
                    R.id.quick_record_undo,
                    broadcast(context, Intent(ACTION_UNDO, uri).putExtra(EXTRA_CHILD, child.id)),
                )
            } else if (!running.isRecent(System.currentTimeMillis())) {
                // Старият може да е забравен отворен: нов пристъп пак се записва.
                val text = look.text.getString(R.string.quick_record_new)
                look.button(cell, R.id.quick_record_undo)
                look.buttonTextColor(cell, R.id.quick_record_undo)
                cell.setTextViewText(R.id.quick_record_undo, text)
                cell.setContentDescription(
                    R.id.quick_record_undo,
                    listOfNotNull(text, look.text.quickRecordSpokenLabel(state, child))
                        .joinToString(", "),
                )
                cell.setOnClickPendingIntent(R.id.quick_record_undo, start(context, child))
            } else {
                cell.setViewVisibility(R.id.quick_record_undo, View.GONE)
            }
            return cell
        }
    }
}

/**
 * Видът: светъл или тъмен според избора в приложението. При „Като на
 * телефона“ цветовете идват от ресурсите и се сменят сами.
 */
internal class QuickRecordLook(context: Context, state: QuickState?) {
    val text: Context = context.forQuickRecord(state)
    private val forced = when (state?.theme) {
        "light" -> false
        "dark" -> true
        else -> null
    }

    fun panel(views: RemoteViews, id: Int) =
        background(views, id, R.drawable.quick_record_panel_light, R.drawable.quick_record_panel_dark)

    fun button(views: RemoteViews, id: Int) =
        background(views, id, R.drawable.quick_record_button_light, R.drawable.quick_record_button_dark)

    fun soft(views: RemoteViews, id: Int) =
        background(views, id, R.drawable.quick_record_soft_light, R.drawable.quick_record_soft_dark)

    fun textColor(views: RemoteViews, id: Int) = color(views, id, R.color.quick_record_text)

    fun buttonTextColor(views: RemoteViews, id: Int) =
        color(views, id, R.color.quick_record_button_text)

    private fun background(views: RemoteViews, id: Int, light: Int, dark: Int) {
        if (forced != null) {
            views.setInt(id, "setBackgroundResource", if (forced) dark else light)
        }
    }

    private fun color(views: RemoteViews, id: Int, resource: Int) {
        if (forced != null) views.setTextColor(id, text.getColor(resource))
    }
}
