// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.Activity
import android.view.WindowManager.LayoutParams
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Екранът не гасне, докато се снима или гледа: lib/data/video/video_device.dart. */
internal class VideoPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var activity: Activity? = null
    private var keepOn = false

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(engine.binaryMessenger, "org.ahcbg.diary/video").also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "keepScreenOn" -> {
                keepOn = call.arguments == true
                apply()
                result.success(null)
            }
            // Нужно е само на iOS: Android не спира приложението веднага.
            "beginSaving", "endSaving" -> result.success(null)
            else -> result.notImplemented()
        }
    }

    private fun apply() {
        val window = activity?.window ?: return
        if (keepOn) {
            window.addFlags(LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            window.clearFlags(LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        apply()
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
}
