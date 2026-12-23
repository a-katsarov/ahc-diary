// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.ActivityManager
import android.app.ActivityManager.RunningAppProcessInfo.IMPORTANCE_VISIBLE
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Защо Android е спрял приложението: lib/data/device/crash_log_exits.dart.
 * Подават се само причината и кога. Описанието и trace не се четат: в тях
 * може да има данни от дневника.
 */
internal class PhoneExitsPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        context = engine.applicationContext
        channel = MethodChannel(engine.binaryMessenger, "org.ahcbg.diary/exits").also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "read") result.success(read()) else result.notImplemented()
    }

    private fun read(): List<Map<String, Any>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        val manager = context.getSystemService(ActivityManager::class.java) ?: return emptyList()
        return manager.getHistoricalProcessExitReasons(context.packageName, 0, 10).mapNotNull {
            val reason = when (it.reason) {
                ApplicationExitInfo.REASON_CRASH -> "crash"
                ApplicationExitInfo.REASON_CRASH_NATIVE -> "native"
                ApplicationExitInfo.REASON_ANR -> "notResponding"
                else -> null
            }
            // Спиране на заден план родителят не е видял.
            if (reason == null || it.importance > IMPORTANCE_VISIBLE) {
                null
            } else {
                mapOf("reason" to reason, "at" to it.timestamp)
            }
        }
    }
}
