// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import java.io.File
import java.util.TimeZone
import java.util.UUID
import java.util.concurrent.ConcurrentLinkedQueue
import org.json.JSONObject
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/** Опашката на компютър, без телефон. */
class QuickRecordStoreTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val zone = TimeZone.getDefault()
    private val minute = 60_000L
    private val now = 1_797_942_000_000L // 22.12.2026, 14:20 в София
    private val fixtures = File("../../test/fixtures/quick_record")
    private lateinit var store: QuickRecordStore

    @Before
    fun prepare() {
        TimeZone.setDefault(TimeZone.getTimeZone("Europe/Sofia"))
        store = QuickRecordStore(File(folder.root, "quick_record"))
    }

    @After
    fun restore() = TimeZone.setDefault(zone)

    private fun state(open: String = "") {
        store.directory.mkdirs()
        File(store.directory, "state.json").writeText(
            """{"version":1,"language":"bg","theme":"dark","buttonChild":"a","children":[
            {"id":"a","number":1,"color":4288619052}],"open":{$open}}""",
        )
    }

    @Test
    fun `без избран език важи езикът на телефона`() {
        state()
        assertEquals("bg", store.state()!!.language)
        val file = File(store.directory, "state.json")
        file.writeText(file.readText().replace("\"language\":\"bg\",", ""))
        assertEquals(null, store.state()!!.language)
    }

    private fun running(at: Long = now) = store.running(store.state()!!, "a", at)

    private fun starts() = store.directory.listFiles { file -> file.name.endsWith(".start") }!!

    @Test
    fun `общият пример се чете и докосването има същия вид`() {
        store.directory.mkdirs()
        File(fixtures, "state.json").copyTo(File(store.directory, "state.json"))
        val state = store.state()!!
        assertEquals("child-2", state.buttonChild)
        assertEquals(listOf("Първо", "Второ"), state.children.map { it.name })
        assertEquals(listOf(1, 3), state.children.map { it.number })
        assertEquals("14:10", state.open.getValue("child-2").time())
        assertTrue(state.open.getValue("child-2").canUndo(now - 6 * minute))
        assertFalse(state.open.getValue("child-2").canUndo(now))

        val sample = fixtures.listFiles { file -> file.name.endsWith(".start") }!!.single()
        assertEquals(QuickResult.STARTED, store.start("child-1", now))
        val expected = JSONObject(sample.readText())
        val written = JSONObject(starts().single().readText())
        assertEquals(expected.keys().asSequence().toSet(), written.keys().asSequence().toSet())
        for (key in listOf("version", "child", "at", "offset")) {
            assertEquals(expected[key].toString(), written[key].toString())
        }
    }

    @Test
    fun `номерът е UUIDv7 с часа на докосването и е името на файла`() {
        state()
        store.start("a", now)
        val id = running()!!.id
        assertTrue(Regex("[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}").matches(id))
        assertEquals(now, UUID.fromString(id).mostSignificantBits ushr 16)
        assertEquals("$id.start", starts().single().name)
    }

    @Test
    fun `едновременни докосвания правят един запис`() {
        state()
        val results = ConcurrentLinkedQueue<QuickResult>()
        List(8) { Thread { results.add(store.start("a", now)) } }
            .onEach { it.start() }
            .forEach { it.join() }
        assertEquals(1, results.count { it == QuickResult.STARTED })
        assertEquals(1, starts().size)
    }

    @Test
    fun `повторно докосване до един час само потвърждава и не отменя`() {
        state()
        store.start("a", now)
        for (later in listOf(300L, 3_001L, 4 * minute, 59 * minute)) {
            assertEquals(QuickResult.RUNNING, store.start("a", now + later))
        }
        assertEquals(1, starts().size)
        assertEquals(now, running(now + 59 * minute)!!.at)
    }

    @Test
    fun `след час течащ пристъп докосването се пази отделно`() {
        state(""""a":{"id":"db","at":${now - 60 * minute},"offset":120}""")
        assertEquals("db", running()!!.id)
        assertEquals(QuickResult.STARTED, store.start("a", now))
        assertEquals(now, running()!!.at)
        assertEquals(QuickResult.RUNNING, store.start("a", now + 5_000))
        assertEquals(1, starts().size)
    }

    @Test
    fun `отмяна има след третата секунда и до петата минута`() {
        state()
        store.start("a", now)
        val current = running()!!
        for (wrong in listOf(-1L, 0L, 2_999L, 5 * minute + 1)) {
            assertFalse(store.undo(current, now + wrong))
        }
        assertNotNull(running())
        assertTrue(store.undo(current, now + 3_000))
        assertNull(running())
        // Началото остава: приложението пита дали да се върне.
        assertEquals(1, starts().size)
        assertEquals(QuickResult.STARTED, store.start("a", now + 10_000))
    }

    @Test
    fun `без избрано дете докосването се пази без дете`() {
        state()
        val later = store.state()!!.let {
            QuickState(it.language, it.theme, null, it.children, it.open).forButton()!!
        }
        assertEquals("", later.id)
        assertEquals(QuickResult.STARTED, store.start(later.id, now))
        assertEquals(QuickResult.RUNNING, store.start(later.id, now + 1_000))
        assertEquals("", JSONObject(starts().single().readText()).getString("child"))
        // Другото дете не е засегнато.
        assertNull(running())
    }

    @Test
    fun `празният дневник няма за кого да запише`() {
        assertNull(QuickState("bg", "dark", null, emptyList(), emptyMap()).forButton())
    }

    @Test
    fun `пази часовника от включването, когато го има`() {
        QuickRecordStore(store.directory, uptime = { 5_000L to 7 }).start("a", now)
        val json = JSONObject(starts().single().readText())
        assertEquals(5_000L, json.getLong("up"))
        assertEquals(7, json.getInt("boot"))
    }

    @Test
    fun `без място на диска казва, че не е записано`() {
        val blocked = folder.newFile("not-a-folder")
        assertEquals(QuickResult.FAILED, QuickRecordStore(File(blocked, "x")).start("a", now))
        // Записът тръгва, но не може да стане на мястото си.
        state()
        val full = QuickRecordStore(File("/dev/full"))
        assertEquals(QuickResult.FAILED, full.start("a", now))
        assertEquals(0, starts().size)
    }

    @Test
    fun `развален файл и сгрешен бъдещ час не пречат на новото`() {
        state()
        File(store.directory, "x.start").writeText("{")
        assertEquals(QuickResult.STARTED, store.start("a", now + 24 * 60 * minute))
        assertEquals(QuickResult.STARTED, store.start("a", now))
        assertEquals(now, running()!!.at)
        assertEquals(QuickResult.RUNNING, store.start("a", now + 1_000))
    }
}
