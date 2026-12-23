// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math';

/// Случайни думи за парола. Шест думи от списъците са над 55 бита.
const passphraseWords = 6;

String generatePassphrase(List<String> words, Random random) => [
  for (var i = 0; i < passphraseWords; i++) words[random.nextInt(words.length)],
].join('-');

List<String> parseWords(String asset) => [
  for (final line in asset.split('\n'))
    if (line.trim() case final word when word.isNotEmpty) word,
];
