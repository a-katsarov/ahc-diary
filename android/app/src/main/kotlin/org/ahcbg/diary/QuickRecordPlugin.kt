// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.Activity
import android.app.StatusBarManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/** Връзката на бързия запис с Dart: lib/data/device/quick_record_device.dart. */
internal class QuickRecordPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.NewIntentListener {
    private lateinit var context: Context
    private var channel: MethodChannel? = null
    private var binding: ActivityPluginBinding? = null
    private var target: String? = null

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        context = engine.applicationContext
        channel = MethodChannel(engine.binaryMessenger, "org.ahcbg.diary/quick_record").also {
            it.setMethodCallHandler(this)
            app = it
        }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        if (app === channel) app = null
        channel = null
    }

    override fun onAttachedToActivity(activity: ActivityPluginBinding) {
        attach(activity)
        read(activity.activity.intent)
    }

    override fun onReattachedToActivityForConfigChanges(activity: ActivityPluginBinding) =
        attach(activity)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onDetachedFromActivity() {
        binding?.removeOnNewIntentListener(this)
        binding = null
    }

    private fun attach(activity: ActivityPluginBinding) {
        binding = activity
        activity.addOnNewIntentListener(this)
    }

    override fun onNewIntent(intent: Intent): Boolean {
        read(intent)
        return false
    }

    private fun read(intent: Intent?) {
        // От списъка с последни приложения старото намерение идва пак.
        val history = Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY
        if (intent == null || intent.flags and history != 0) return
        target = intent.getStringExtra(QuickRecordOpen.EXTRA_TARGET) ?: return
        intent.removeExtra(QuickRecordOpen.EXTRA_TARGET)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "directory" -> result.success(QuickRecordStore.of(context).directory.path)
            "refresh" -> {
                QuickRecordWidget.refresh(context)
                result.success(null)
            }
            "takeTarget" -> {
                result.success(target)
                target = null
            }
            "uptime" -> result.success(
                QuickRecordStore.uptimeOf(context)?.let { (up, boot) -> mapOf("up" to up, "boot" to boot) },
            )
            "canAddWidget" -> result.success(canAddWidget())
            "canAddTile" -> result.success(
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU,
            )
            "addWidget" -> {
                addWidget()
                result.success(null)
            }
            "addTile" -> {
                binding?.activity?.let(::addTile)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun canAddWidget() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
        AppWidgetManager.getInstance(context)?.isRequestPinAppWidgetSupported == true

    private fun addWidget() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            AppWidgetManager.getInstance(context)?.requestPinAppWidget(
                ComponentName(context, QuickRecordWidget::class.java),
                null,
                null,
            )
        }
    }

    /** Системата пита родителя; отговорът ѝ се вижда веднага, без отчет тук. */
    private fun addTile(activity: Activity) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.getSystemService(StatusBarManager::class.java)?.requestAddTileService(
                ComponentName(activity, QuickRecordTile::class.java),
                activity.forQuickRecord(QuickRecordStore.of(activity).state())
                    .getString(R.string.quick_record_episode),
                Icon.createWithResource(activity, R.drawable.quick_record_icon),
                activity.mainExecutor,
            ) {}
        }
    }

    companion object {
        private var app: MethodChannel? = null

        /** Ако приложението работи, докосването влиза в базата веднага. */
        fun notifyApp() {
            Handler(Looper.getMainLooper()).post { app?.invokeMethod("changed", null) }
        }
    }
}
