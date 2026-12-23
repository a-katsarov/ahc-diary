// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import java.io.File
import java.io.IOException
import java.io.InputStream
import kotlin.concurrent.thread

/** Едно копиране на отворен отвън файл. Без Android, за да се проверява на
 *  компютър. [run] е на отделна нишка, останалото се вика от главната. */
internal class ArchiveCopy(
    private val target: File,
    private val space: () -> Long,
    private val now: () -> Long,
    private val open: () -> InputStream?,
) {
    @Volatile private var progressAt = now()
    @Volatile private var source: InputStream? = null

    @Volatile var abandoned = false
        private set

    /** Чакането на ред не се брои. */
    fun begin() {
        progressAt = now()
    }

    /** Източникът не дава нищо ново от [STALL] насам. */
    fun isStuck(): Boolean = now() - progressAt > STALL

    /** Не може да се прекъсне четене, което чака: нишката се оставя, а файлът
     *  се изтрива, ако четенето все пак свърши. */
    fun abandon() {
        abandoned = true
        // Затварянето често освобождава чакащото четене, но и то може да чака.
        thread(name = "close-archive", isDaemon = true) {
            try {
                source?.close()
            } catch (_: IOException) {
                // Вече е затворен.
            }
        }
    }

    /** `null`, ако копието е готово; иначе защо не е. */
    fun run(): String? {
        val problem = try {
            write()
        } catch (_: IOException) {
            UNREADABLE
        } catch (_: RuntimeException) {
            // Отнето право или счупен чужд източник.
            UNREADABLE
        }
        if (problem != null) target.delete()
        return problem
    }

    private fun write(): String? {
        val input = open() ?: return UNREADABLE
        source = input
        input.use {
            progressAt = now()
            val start = ByteArray(MAGIC.size)
            var read = 0
            while (read < start.size) {
                val count = it.read(start, read, start.size - read)
                if (count < 0) break
                read += count
            }
            // Чужд файл се отказва, преди да е копиран.
            if (!start.contentEquals(MAGIC)) return FOREIGN
            var left = space()
            target.outputStream().use { output ->
                output.write(start)
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    val count = it.read(buffer)
                    if (abandoned) return UNREADABLE
                    if (count < 0) break
                    // Празно четене не е напредък.
                    if (count > 0) progressAt = now()
                    left -= count
                    if (left < 0) return NO_SPACE
                    output.write(buffer, 0, count)
                }
            }
        }
        return null
    }

    companion object {
        const val UNREADABLE = "unreadable"
        const val FOREIGN = "foreign"
        const val NO_SPACE = "noSpace"

        /** Толкова милисекунди без нови данни, и файлът се отказва. */
        const val STALL = 30_000L

        /** „DIARYBK\0“: archiveMagic в lib/data/backup/archive_format.dart. */
        val MAGIC = byteArrayOf(0x44, 0x49, 0x41, 0x52, 0x59, 0x42, 0x4b, 0x00)
    }
}
