// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import java.io.ByteArrayInputStream
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/** Копирането на отворен отвън архив, без телефон. */
class ArchiveCopyTest {
    @get:Rule
    val folder = TemporaryFolder()

    private var now = 0L
    private val target by lazy { File(folder.root, "x.part") }
    private val archive = ArchiveCopy.MAGIC + ByteArray(200_000) { it.toByte() }

    private fun copy(space: Long = 1_000_000, open: () -> InputStream?) =
        ArchiveCopy(target, { space }, { now }, open)

    @Test
    fun `готовото копие е същото`() {
        assertNull(copy { ByteArrayInputStream(archive) }.run())
        assertArrayEquals(archive, target.readBytes())
    }

    @Test
    fun `отказаното не оставя файл`() {
        val foreign = ByteArrayInputStream("PK нещо друго".toByteArray())
        assertEquals("foreign", copy { foreign }.run())
        assertEquals("foreign", copy { ByteArrayInputStream(ByteArray(3)) }.run())
        assertEquals("noSpace", copy(space = 1000) { ByteArrayInputStream(archive) }.run())
        assertEquals("unreadable", copy { null }.run())
        assertEquals("unreadable", copy { throw SecurityException("без право") }.run())
        assertEquals("unreadable", copy { throw IOException("няма го") }.run())
        assertFalse(target.exists())
    }

    /** Дава началото и после чака, докато не го затворят. */
    private class Endless(private val start: ByteArray) : InputStream() {
        val waiting = CountDownLatch(1)
        private val closed = CountDownLatch(1)
        private var at = 0

        override fun read(): Int = throw UnsupportedOperationException()

        override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
            if (at < start.size) {
                val count = minOf(length, start.size - at)
                start.copyInto(buffer, offset, at, at + count)
                at += count
                return count
            }
            waiting.countDown()
            closed.await(20, TimeUnit.SECONDS)
            throw IOException("затворен")
        }

        override fun close() = closed.countDown()
    }

    @Test
    fun `източник, който не свършва, се познава и се изоставя`() {
        val source = Endless(archive)
        val copy = copy { source }
        var problem: String? = null
        now = 60_000
        copy.begin()
        val worker = thread { problem = copy.run() }
        assertTrue(source.waiting.await(10, TimeUnit.SECONDS))
        now += ArchiveCopy.STALL
        assertFalse(copy.isStuck())
        now++
        assertTrue(copy.isStuck())
        copy.abandon()
        worker.join(10_000)
        assertFalse(worker.isAlive)
        assertEquals("unreadable", problem)
        assertFalse(target.exists())
    }

    @Test
    fun `отказ, докато данните текат`() {
        lateinit var copy: ArchiveCopy
        var reads = 0
        copy = copy(space = Long.MAX_VALUE) {
            object : InputStream() {
                override fun read(): Int = throw UnsupportedOperationException()

                override fun read(buffer: ByteArray, offset: Int, length: Int): Int {
                    // Спира сам, ако отказът не работи.
                    if (++reads > 50) return -1
                    if (reads == 1) {
                        ArchiveCopy.MAGIC.copyInto(buffer, offset)
                        return ArchiveCopy.MAGIC.size
                    }
                    if (reads == 5) copy.abandon()
                    return length
                }
            }
        }
        assertEquals("unreadable", copy.run())
        assertEquals(5, reads)
        assertFalse(target.exists())
    }
}
