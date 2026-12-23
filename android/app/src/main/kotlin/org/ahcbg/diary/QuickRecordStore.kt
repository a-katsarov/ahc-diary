// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.content.Context
import android.os.SystemClock
import android.provider.Settings
import android.system.Os
import android.system.OsConstants
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.security.SecureRandom
import java.util.TimeZone

/** Същото е и в lib/features/quick_record/quick_record_transfer.dart. */
private const val SAME_EPISODE_MS = 60 * 60_000L

internal class QuickChild(val id: String, val number: Int, val color: Int, val name: String?) {
    companion object {
        /** Няма избрано дете: докосването се пази и приложението пита чие е. */
        val LATER = QuickChild("", 0, 0xFF5B7380.toInt(), null)
    }
}

internal class QuickRunning(
    val id: String,
    val childId: String,
    val at: Long,
    val offsetMinutes: Int,
    private val undoUntil: Long?,
) {
    fun canUndo(now: Long): Boolean = undoUntil != null && now in at..undoUntil

    fun undoEndsAt(): Long? = undoUntil

    /** Докога ново докосване показва този пристъп, вместо да се пази. */
    fun recentUntil(): Long = at + SAME_EPISODE_MS

    /** Часовник, върнат малко назад, не прави пристъпа стар. */
    fun isRecent(now: Long): Boolean = kotlin.math.abs(now - at) < SAME_EPISODE_MS

    /** Часът, който родителят е видял при докосването, във вид „14:20“. */
    fun time(): String {
        val minutes = Math.floorMod(at / 60_000 + offsetMinutes, 24 * 60L)
        return "%02d:%02d".format(java.util.Locale.ROOT, minutes / 60, minutes % 60)
    }
}

internal class QuickState(
    /** null, докато човекът не избере: важи езикът на телефона. */
    val language: String?,
    val theme: String,
    /** За кого е единичният бутон; null, ако родителят трябва да избере. */
    val buttonChild: String?,
    val children: List<QuickChild>,
    val open: Map<String, QuickRunning>,
) {
    /** За кого записва единичният бутон; null при празен дневник. */
    fun forButton(): QuickChild? =
        if (children.isEmpty()) null
        else children.firstOrNull { it.id == buttonChild } ?: QuickChild.LATER
}

internal enum class QuickResult { STARTED, RUNNING, FAILED }

/**
 * Опашката на бързия запис. Видът на файловете е описан в
 * lib/data/device/quick_record_queue.dart. Базата и ключът ѝ не се пипат тук.
 *
 * Папката е в „diary“, която вече е извън системния архив.
 */
internal class QuickRecordStore(
    val directory: File,
    private val syncDirectory: (File) -> Unit = {},
    /** Милисекунди от включването и кое поред включване е. */
    private val uptime: () -> Pair<Long, Int>? = { null },
) {

    /** null, ако приложението още не е отваряно или файлът не се чете. */
    fun state(): QuickState? = try {
        val json = JSONObject(File(directory, "state.json").readText())
        val children = json.getJSONArray("children")
        val open = json.getJSONObject("open")
        QuickState(
            language = json.optString("language").ifEmpty { null },
            theme = json.optString("theme", "system"),
            buttonChild = json.optString("buttonChild").ifEmpty { null },
            children = List(children.length()) {
                val child = children.getJSONObject(it)
                QuickChild(
                    child.getString("id"),
                    child.getInt("number"),
                    child.getLong("color").toInt(),
                    child.optString("name").ifEmpty { null },
                )
            },
            open = open.keys().asSequence().associateWith {
                val episode = open.getJSONObject(it)
                QuickRunning(
                    episode.getString("id"),
                    it,
                    episode.getLong("at"),
                    episode.getInt("offset"),
                    if (episode.has("undoUntil")) episode.getLong("undoUntil") else null,
                )
            },
        )
    } catch (_: Exception) {
        null
    }

    /** Текущият пристъп: още в опашката или вече в базата. */
    fun running(
        state: QuickState,
        childId: String,
        now: Long = System.currentTimeMillis(),
    ): QuickRunning? =
        pending(childId, now) ?: state.open[childId]?.takeUnless { isCancelled(it.id) }

    /**
     * Записва началото. Ако пристъпът тече отскоро, докосването само го
     * показва; при отдавна течащ се пази като може би нов и приложението пита.
     */
    fun start(childId: String, now: Long = System.currentTimeMillis()): QuickResult =
        synchronized(LOCK) {
            val state = state()
            val current = if (state != null) running(state, childId, now) else pending(childId, now)
            if (current != null && current.isRecent(now)) return QuickResult.RUNNING
            val id = newId(now)
            val content = JSONObject()
                .put("version", 1)
                .put("id", id)
                .put("child", childId)
                .put("at", now)
                .put("offset", TimeZone.getDefault().getOffset(now) / 60_000)
            // Не се мести със сменен час: така приложението поправя сгрешения.
            uptime()?.let { (up, boot) -> content.put("up", up).put("boot", boot) }
            if (write("$id.start", content.toString())) QuickResult.STARTED else QuickResult.FAILED
        }

    /**
     * Отменя пристъпа, докато е възможно. Второто от две бързи докосвания не
     * е отмяна: иначе уплашен родител би загубил записа.
     */
    fun undo(running: QuickRunning, now: Long = System.currentTimeMillis()): Boolean =
        synchronized(LOCK) {
            if (now - running.at in 0 until DOUBLE_TAP_MS || !running.canUndo(now)) return false
            write("${running.id}.cancel", "{}")
        }

    private fun isCancelled(id: String) = File(directory, "$id.cancel").exists()

    /** Най-близкото до сега: докосване със сгрешен бъдещ час не скрива новото. */
    private fun pending(childId: String, now: Long): QuickRunning? =
        directory.listFiles { file -> file.name.endsWith(".start") }
            .orEmpty()
            .mapNotNull { file ->
                // Развален файл се показва на родителя в приложението.
                try {
                    val json = JSONObject(file.readText())
                    val at = json.getLong("at")
                    QuickRunning(
                        json.getString("id"),
                        json.getString("child"),
                        at,
                        json.getInt("offset"),
                        at + UNDO_MS,
                    )
                } catch (_: Exception) {
                    null
                }
            }
            .filter { it.childId == childId && !isCancelled(it.id) }
            .minByOrNull { kotlin.math.abs(now - it.at) }

    /** Файлът се появява наведнъж и е на диска, преди да се потвърди. */
    private fun write(name: String, content: String): Boolean = try {
        directory.mkdirs()
        val temporary = File(directory, "$name.tmp")
        FileOutputStream(temporary).use {
            it.write(content.toByteArray())
            it.fd.sync()
        }
        temporary.renameTo(File(directory, name)).also { if (it) syncDirectory(directory) }
    } catch (_: Exception) {
        false
    }

    companion object {
        fun of(context: Context) =
            QuickRecordStore(File(context.filesDir, "diary/quick_record"), ::syncOnDevice) {
                uptimeOf(context)
            }

        fun uptimeOf(context: Context): Pair<Long, Int>? = try {
            val boot = Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT)
            SystemClock.elapsedRealtime() to boot
        } catch (_: Settings.SettingNotFoundException) {
            null
        }

        /** Без това преименуването може да се загуби при внезапно изключване. */
        private fun syncOnDevice(directory: File) {
            try {
                val descriptor = Os.open(directory.path, OsConstants.O_RDONLY, 0)
                try {
                    Os.fsync(descriptor)
                } finally {
                    Os.close(descriptor)
                }
            } catch (_: Exception) {
                // Записът вече е направен.
            }
        }

        /** Същото е и в lib/features/quick_record/quick_record_transfer.dart. */
        private const val UNDO_MS = 5 * 60_000L
        private const val DOUBLE_TAP_MS = 3_000L
        private val LOCK = Any()
        private val random = SecureRandom()

        /** UUIDv7, като номерата в базата. */
        private fun newId(now: Long): String {
            val a = random.nextLong()
            val b = random.nextLong()
            val high = (now shl 16) or 0x7000L or (a and 0x0FFFL)
            val low = (b and 0x3FFFFFFFFFFFFFFFL) or Long.MIN_VALUE
            return java.util.UUID(high, low).toString()
        }
    }
}
