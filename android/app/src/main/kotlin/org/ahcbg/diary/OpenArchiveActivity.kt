// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/** Поема „Отвори с“ от поща, чат и файлове. Няма екран: предава адреса на
 *  MainActivity, за да не се отвори втори дневник в чуждото приложение. */
class OpenArchiveActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (intent?.action == Intent.ACTION_VIEW) {
            try {
                open(intent.data?.takeIf { it.scheme == "content" })
            } catch (_: SecurityException) {
                // Другото приложение е дало адрес без право за четене.
                open(null)
            }
        }
        finish()
    }

    /** Без адрес дневникът казва, че другото приложение не е дало файла. */
    private fun open(uri: Uri?) {
        val target = Intent(this, MainActivity::class.java)
            .setAction(ArchiveOpenPlugin.ACTION)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (uri != null) {
            // Правото за четене е само за този файл и се предава нататък.
            target.setData(uri).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(target)
    }
}
