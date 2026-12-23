// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.os.Build
import android.os.Bundle
import android.view.WindowManager.LayoutParams
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// FragmentActivity се иска от въпроса за пръст или лице.
class MainActivity : FlutterFragmentActivity() {
    private var coveredOnPause = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Забранено, докато Dart не прочете избора за екранните снимки.
        window.addFlags(LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            setRecentsScreenshotEnabled(false)
        }
    }

    // В превключвателя на приложения съдържанието е покрито и когато
    // екранните снимки са разрешени.
    override fun onPause() {
        val secure = window.attributes.flags and LayoutParams.FLAG_SECURE != 0
        if (!secure && Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            window.addFlags(LayoutParams.FLAG_SECURE)
            coveredOnPause = true
        }
        super.onPause()
    }

    override fun onResume() {
        super.onResume()
        if (coveredOnPause) {
            window.clearFlags(LayoutParams.FLAG_SECURE)
            coveredOnPause = false
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(QuickRecordPlugin())
        flutterEngine.plugins.add(PhoneExitsPlugin())
        flutterEngine.plugins.add(VideoPlugin())
        flutterEngine.plugins.add(ArchiveOpenPlugin())
        flutterEngine.plugins.add(ReminderAlarmsPlugin())
    }
}
