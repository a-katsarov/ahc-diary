// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.SystemClock

/** Нагласява напомнянията наново, когато телефонът е забравил алармите, часът
 *  вече не е същият или езикът е друг. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val retry = intent.action == RETRY
        val catchUp =
            if (retry) intent.getBooleanExtra(CATCH_UP, false) else ACTIONS[intent.action] ?: return
        val app = context.applicationContext
        val pending = goAsync()
        var answered = false
        val answer = {
            if (!answered) {
                answered = true
                pending.finish()
            }
        }
        val foreground = intent.flags and Intent.FLAG_RECEIVER_FOREGROUND != 0
        val limit = if (foreground) FOREGROUND_MS else BACKGROUND_MS
        // Още в началото: процесът може да бъде убит и преди да има задача.
        // Само веднъж: работа, която никога не свършва, не бива да буди телефона
        // до безкрай.
        if (!retry) retryLater(app, catchUp, limit + RETRY_MS)
        val work = ReminderWork(app, catchUp) {
            ReminderJob.cancel(app)
            cancelRetry(app)
            answer()
        }
        Handler(Looper.getMainLooper()).postDelayed({
            if (!work.isDone) {
                // Работата продължава, а ако процесът бъде спрян, задачата я
                // прави отначало. Повторението не вреди.
                ReminderJob.schedule(app, catchUp)
                answer()
            }
        }, limit)
    }

    companion object {
        // Android 13 и по-старите чакат 10 и 60 секунди, по-новите поне толкова:
        // developer.android.com/topic/performance/anrs/diagnose-and-fix-anrs
        private const val FOREGROUND_MS = 8_000L
        private const val BACKGROUND_MS = 45_000L

        private const val RETRY = "org.ahcbg.diary.RETRY_REMINDERS"
        private const val RETRY_MS = 22_000L
        private const val CATCH_UP = "catchUp"

        /** Ако процесът бъде убит, докато тече задачата, Android я насрочва пак,
         *  но без час, и тя чака, докато нещо друго го накара да прегледа
         *  задачите. Втора задача със закъснение не помага: той може да я събира
         *  с чужди до половин час. Алармата не чака никого. */
        private fun retryLater(context: Context, catchUp: Boolean, delay: Long) =
            context.getSystemService(AlarmManager::class.java).setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                SystemClock.elapsedRealtime() + delay,
                retryIntent(context, catchUp),
            )

        fun cancelRetry(context: Context) =
            context.getSystemService(AlarmManager::class.java)
                .cancel(retryIntent(context, false))

        private fun retryIntent(context: Context, catchUp: Boolean): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, ReminderReceiver::class.java)
                    .setAction(RETRY)
                    .putExtra(CATCH_UP, catchUp),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        /** Дали се казва и за пропуснатите приеми: само ако телефонът не е могъл
         *  да напомни или часът е друг. */
        private val ACTIONS = mapOf(
            Intent.ACTION_BOOT_COMPLETED to true,
            Intent.ACTION_TIMEZONE_CHANGED to true,
            Intent.ACTION_TIME_CHANGED to true,
            Intent.ACTION_MY_PACKAGE_REPLACED to false,
            // Текстът на чакащите напомняния е на езика на телефона.
            Intent.ACTION_LOCALE_CHANGED to false,
            "android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED" to false,
        )
    }
}
