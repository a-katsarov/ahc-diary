// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper

/** Нагласява напомнянията наново, когато телефонът е забравил алармите, часът
 *  вече не е същият или езикът е друг. */
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val catchUp = ACTIONS[intent.action] ?: return
        val app = context.applicationContext
        val pending = goAsync()
        var answered = false
        val answer = {
            if (!answered) {
                answered = true
                pending.finish()
            }
        }
        val work = ReminderWork(app, catchUp) {
            ReminderJob.cancel(app)
            answer()
        }
        val foreground = intent.flags and Intent.FLAG_RECEIVER_FOREGROUND != 0
        Handler(Looper.getMainLooper()).postDelayed({
            if (!work.isDone) {
                // Работата продължава, а ако процесът бъде спрян, задачата я
                // прави отначало. Повторението не вреди.
                ReminderJob.schedule(app, catchUp)
                answer()
            }
        }, if (foreground) FOREGROUND_MS else BACKGROUND_MS)
    }

    private companion object {
        // Android 13 и по-старите чакат 10 и 60 секунди, по-новите поне толкова:
        // developer.android.com/topic/performance/anrs/diagnose-and-fix-anrs
        const val FOREGROUND_MS = 8_000L
        const val BACKGROUND_MS = 45_000L

        /** Дали се казва и за пропуснатите приеми: само ако телефонът не е могъл
         *  да напомни или часът е друг. */
        val ACTIONS = mapOf(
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
