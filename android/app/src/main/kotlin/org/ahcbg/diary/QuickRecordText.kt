// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

package org.ahcbg.diary

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

/** Контекст с езика и темата от приложението, не само от телефона. */
internal fun Context.forQuickRecord(state: QuickState?): Context {
    if (state == null) return this
    val configuration = Configuration(resources.configuration)
    state.language?.let { configuration.setLocale(Locale.forLanguageTag(it)) }
    val night = when (state.theme) {
        "light" -> Configuration.UI_MODE_NIGHT_NO
        "dark" -> Configuration.UI_MODE_NIGHT_YES
        else -> return createConfigurationContext(configuration)
    }
    configuration.uiMode =
        (configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or night
    return createConfigurationContext(configuration)
}

/** Надпис има само при няколко деца; името е само с разрешение. */
internal fun Context.quickRecordLabel(state: QuickState, child: QuickChild): String? =
    if (child === QuickChild.LATER) getString(R.string.quick_record_later)
    else if (state.children.size < 2) null
    else child.name ?: getString(R.string.quick_record_child, child.number)

/** За екранния четец: голото число не казва какво е. */
internal fun Context.quickRecordSpokenLabel(state: QuickState, child: QuickChild): String? =
    if (child === QuickChild.LATER || state.children.size < 2 || child.name != null) {
        quickRecordLabel(state, child)
    } else {
        getString(R.string.quick_record_child_spoken, child.number)
    }
