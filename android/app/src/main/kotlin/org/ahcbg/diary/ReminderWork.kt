// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/** Едно пренареждане на напомнянията без екран. Самата работа е в
 *  lib/data/device/reminder_background.dart. Вика се от главната нишка. */
internal class ReminderWork(context: Context, catchUp: Boolean, private val onDone: () -> Unit) {
    private val engine: FlutterEngine
    private val main = Handler(Looper.getMainLooper())
    var isDone = false
        private set

    init {
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        engine = FlutterEngine(app)
        engine.plugins.add(ReminderAlarmsPlugin())
        MethodChannel(engine.dartExecutor.binaryMessenger, "org.ahcbg.diary/reminders")
            .setMethodCallHandler { call, result ->
                if (call.method == "done") {
                    result.success(null)
                    main.post {
                        if (!isDone) {
                            stop()
                            onDone()
                        }
                    }
                } else {
                    result.notImplemented()
                }
            }
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:ahc_diary/data/device/reminder_background.dart",
                "replanReminders",
            ),
            if (catchUp) listOf("catchUp") else emptyList(),
        )
    }

    /** Прекъсва я, без да я брои за свършена. */
    fun stop() {
        if (isDone) return
        isDone = true
        engine.destroy()
    }
}

/** Довършва пренареждане, което не се е събрало във времето на приемника. След
 *  края му Android може да спре процеса; докато тече задача, го пази. */
class ReminderJob : JobService() {
    private var work: ReminderWork? = null

    override fun onStartJob(params: JobParameters): Boolean {
        val catchUp = params.extras.getInt(CATCH_UP) == 1
        work = ReminderWork(this, catchUp) {
            ReminderReceiver.cancelRetry(this)
            jobFinished(params, false)
        }
        return true
    }

    override fun onStopJob(params: JobParameters): Boolean {
        val unfinished = work?.isDone == false
        work?.stop()
        return unfinished
    }

    companion object {
        private const val ID = 1
        private const val CATCH_UP = "catchUp"

        /** Бързо: след рестарт до следващия прием може да има минути. */
        fun schedule(context: Context, catchUp: Boolean) {
            val jobs = context.getSystemService(JobScheduler::class.java)
            // Без квота за бърза задача остава обикновената.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
                jobs.schedule(job(context, catchUp) { setExpedited(true) }) !=
                JobScheduler.RESULT_SUCCESS
            ) {
                // Краен срок няма: от Android 15 много къс срок е грешка.
                jobs.schedule(job(context, catchUp) { setMinimumLatency(1) })
            }
        }

        private fun job(
            context: Context,
            catchUp: Boolean,
            configure: JobInfo.Builder.() -> Unit,
        ): JobInfo = JobInfo.Builder(ID, ComponentName(context, ReminderJob::class.java))
            .setExtras(PersistableBundle().apply { putInt(CATCH_UP, if (catchUp) 1 else 0) })
            .apply(configure)
            .build()

        fun cancel(context: Context) =
            context.getSystemService(JobScheduler::class.java).cancel(ID)
    }
}
