// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.OpenableColumns
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

/** Копира отворения отвън архив в частната временна папка. Нищо не се внася
 *  тук: Dart решава кога да покаже екрана (lib/data/device/opened_archive.dart). */
internal class ArchiveOpenPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.NewIntentListener {
    private lateinit var context: Context
    private var channel: MethodChannel? = null
    private var binding: ActivityPluginBinding? = null
    private var arrived: Map<String, String?>? = null

    /** Копиранията поред; тече само първото. */
    private val copies = ArrayDeque<Copying>()
    private val main = Handler(Looper.getMainLooper())

    /** [work] е `null`, когато няма какво да се чете. */
    private class Copying(val uri: Uri?, val target: File, val work: ArchiveCopy?)

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        context = engine.applicationContext
        channel = MethodChannel(engine.binaryMessenger, "org.ahcbg.diary/archive")
            .also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        cancel()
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

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "cancel") {
            cancel()
            result.success(null)
        } else if (call.method == "take") {
            val taken = arrived?.let { handOver(it) }.orEmpty()
            arrived = null
            result.success(taken + mapOf("copying" to copies.isNotEmpty()))
        } else {
            result.notImplemented()
        }
    }

    private fun read(intent: Intent?) {
        // От списъка с последни приложения старото намерение идва пак.
        val history = Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY
        if (intent?.action != ACTION || intent.flags and history != 0) return
        val uri = intent.data
        intent.action = Intent.ACTION_MAIN
        intent.data = null
        copies.addLast(prepare(uri))
        // Екранът казва, че файлът се отваря.
        channel?.invokeMethod("arrived", null)
        if (copies.size == 1) startNext()
    }

    private fun prepare(uri: Uri?): Copying {
        // Без адрес: OpenArchiveActivity не е получила право да го предаде. Друго
        // приложение не бива да ни подаде и адрес на нашите собствени файлове.
        val own = uri?.authority.orEmpty().substringAfter('@').startsWith(context.packageName)
        val folder = File(context.cacheDir, FOLDER)
        // Името от другото приложение е само за показване, никога за път.
        val target = File(folder, UUID.randomUUID().toString() + PART)
        if (uri?.scheme != "content" || own) return Copying(uri, target, null)
        val work = ArchiveCopy(
            target,
            space = { folder.usableSpace - RESERVE },
            now = SystemClock::elapsedRealtime,
        ) { context.contentResolver.openInputStream(uri) }
        return Copying(uri, target, work)
    }

    private fun startNext() {
        val next = copies.firstOrNull() ?: return
        val work = next.work ?: return finish(next, failed(UNREADABLE))
        next.target.parentFile?.mkdirs()
        work.begin()
        // Източникът може да е бавен, например папка в облака, или да не свърши.
        thread(name = "open-archive", isDaemon = true) {
            val problem = work.run()
            val result = if (problem != null) failed(problem) else
                mapOf("path" to next.target.path, "name" to nameOf(next.uri!!))
            main.post {
                if (copies.firstOrNull() === next) finish(next, result) else next.target.delete()
            }
        }
        watch(next, work)
    }

    private fun watch(copy: Copying, work: ArchiveCopy) {
        main.postDelayed({
            if (copies.firstOrNull() !== copy) return@postDelayed
            if (work.isStuck()) {
                work.abandon()
                finish(copy, failed(UNREADABLE))
            } else {
                watch(copy, work)
            }
        }, 5_000)
    }

    private fun finish(copy: Copying, result: Map<String, String?>) {
        copies.remove(copy)
        // Отказан втори файл не измества добрия, който чака.
        if (arrived?.containsKey("path") != true || result.containsKey("path")) arrived = result
        channel?.invokeMethod("arrived", null)
        startNext()
    }

    /** Родителят се е отказал. */
    private fun cancel() {
        copies.firstOrNull()?.work?.abandon()
        copies.clear()
    }

    /** Крайното име идва чак тук: дотогава Dart вижда .part и не го чисти. */
    private fun handOver(result: Map<String, String?>): Map<String, String?> {
        val part = File(result["path"] ?: return result)
        val ready = File(part.path.removeSuffix(PART))
        return if (part.renameTo(ready)) result + ("path" to ready.path) else failed(UNREADABLE)
    }

    private fun failed(problem: String) = mapOf<String, String?>("problem" to problem)

    private fun nameOf(uri: Uri): String? = try {
        context.contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
    } catch (_: RuntimeException) {
        null
    }

    companion object {
        const val ACTION = "org.ahcbg.diary.OPEN_ARCHIVE"
        private const val FOLDER = "diary-open"
        private const val PART = ".part"
        private const val UNREADABLE = ArchiveCopy.UNREADABLE

        /** Толкова остава свободно за самата база. */
        private const val RESERVE = 100L * 1000 * 1000
    }
}
