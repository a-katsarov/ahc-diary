// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.annotation.SuppressLint
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/**
 * „Пристъп сега“ в бързите настройки, за детето, избрано за бутона. Записва и
 * при заключен телефон: на екрана излиза само часът на началото.
 *
 * Плочката е „активна“: системата помни вида ѝ и я връзва само при докосване.
 * Нарочно не се обновява отвън с requestListeningState: ако тогава връзката с
 * процеса се провали, системата губи и следващото докосване. Затова след
 * няколкото секунди „Записано“ не остава нищо, което остарява: нито час, нито
 * за кого е. Иначе стар час минава за нов запис, когато докосването е загубено.
 */
class QuickRecordTile : TileService() {
    private val handler = Handler(Looper.getMainLooper())
    private val idle = Runnable { show(lit = false) }

    /** Без първи вид плочката е недостъпна и докосването се губи. */
    override fun onTileAdded() = show(lit = false)

    /**
     * Идва и точно преди докосване. Обновена веднага, активната плочка се
     * смята за приключила и докосването след нея се изхвърля
     * (TileLifecycleManager.handlePendingMessages). Затова се изчаква.
     */
    override fun onStartListening() {
        handler.removeCallbacks(idle)
        handler.postDelayed(idle, UPDATE_DELAY_MS)
    }

    /**
     * Повторно докосване никога не отменя: само показва, че е записано.
     * Отмяната е на widget-а и в приложението.
     */
    override fun onClick() {
        handler.removeCallbacks(idle)
        val store = QuickRecordStore.of(this)
        val child = store.state()?.forButton() ?: return open(QuickRecordOpen.SETUP)
        val failed = store.start(child.id) == QuickResult.FAILED
        show(lit = true, failed = failed)
        handler.postDelayed(idle, LIT_MS)
        QuickRecordWidget.refresh(this)
        QuickRecordPlugin.notifyApp()
    }

    override fun onDestroy() {
        handler.removeCallbacks(idle)
        super.onDestroy()
    }

    /**
     * [lit]: след докосване светва и пише „Записано 14:20“, за да се види, че е
     * прието. После само кани.
     */
    private fun show(lit: Boolean, failed: Boolean = false) {
        val tile = qsTile ?: return
        val state = QuickRecordStore.of(this).state()
        val text = forQuickRecord(state)
        val title = text.getString(R.string.quick_record_episode)
        if (lit) {
            val child = state?.forButton()
            val running = if (child == null) null else QuickRecordStore.of(this).running(state, child.id)
            if (failed || child == null || running == null) {
                write(tile, title, text.getString(R.string.quick_record_failed))
            } else {
                val saved = text.getString(R.string.quick_record_saved, running.time())
                write(tile, saved, text.quickRecordLabel(state, child))
                tile.contentDescription =
                    listOfNotNull(saved, text.quickRecordSpokenLabel(state, child)).joinToString(", ")
            }
        } else {
            write(tile, title, null)
        }
        tile.icon = Icon.createWithResource(this, R.drawable.quick_record_icon)
        tile.state = if (lit && !failed) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        tile.updateTile()
    }

    private fun write(tile: Tile, title: String, detail: String?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.label = title
            tile.subtitle = detail
        } else {
            tile.label = listOfNotNull(title, detail).joinToString(" ")
        }
        tile.contentDescription = listOfNotNull(title, detail).joinToString(", ")
    }

    /** Първо отключване, после приложението. */
    private fun open(target: String) = unlockAndRun { launch(target) }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun launch(target: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(QuickRecordOpen.intent(this, target))
        } else {
            val intent = Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            intent.putExtra(QuickRecordOpen.EXTRA_TARGET, target)
            @Suppress("DEPRECATION")
            startActivityAndCollapse(intent)
        }
    }

    private companion object {
        /** Докосването идва до милисекунди след началото на слушането. */
        const val UPDATE_DELAY_MS = 700L

        /** По-късно системата може да замрази процеса и плочката да остане светнала. */
        const val LIT_MS = 4_000L
    }
}
