// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

/** Отваря приложението на определено място. При заключен телефон системата
 *  първо иска отключване. */
internal object QuickRecordOpen {
    const val EXTRA_TARGET = "org.ahcbg.diary.QUICK_TARGET"
    const val DAILY = "daily"

    /** Без дете или без избрано дете за бутона. */
    const val SETUP = "setup"

    fun episode(childId: String) = if (childId.isEmpty()) SETUP else "episode:$childId"

    fun intent(context: Context, target: String?): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            // Отделно действие за всяко място: иначе намеренията се сливат.
            .setAction("org.ahcbg.diary.OPEN.${target ?: "home"}")
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (target != null) intent.putExtra(EXTRA_TARGET, target)
        return PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
