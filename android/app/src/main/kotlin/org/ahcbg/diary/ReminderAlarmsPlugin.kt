// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Кои от насрочените известия телефонът вече не помни.
 *
 *  flutter_local_notifications пази свой списък и след принудително спиране или
 *  рестарт той остава, а алармите ги няма. Заедно с тях изчезват и техните
 *  PendingIntent, затова по тях се познава. */
internal class ReminderAlarmsPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var context: Context
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        context = engine.applicationContext
        channel = MethodChannel(engine.binaryMessenger, "org.ahcbg.diary/alarms")
            .also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "lost") return result.notImplemented()
        val ids = call.arguments<List<Int>>().orEmpty()
        result.success(ids.filterNot(::isSet))
    }

    /** Същите номер и приемник, с които пакетът насрочва. */
    private fun isSet(id: Int): Boolean = PendingIntent.getBroadcast(
        context,
        id,
        Intent().setClassName(context, RECEIVER),
        PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
    ) != null

    private companion object {
        const val RECEIVER =
            "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
    }
}
