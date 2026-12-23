// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

/// Най-дългото видео. Стига, за да се види как тече пристъпът, и държи файла
/// под 70 MB.
const maxVideoDuration = Duration(minutes: 3);

/// Под толкова снимането няма смисъл и не започва.
const minVideoDuration = Duration(seconds: 20);

/// Остават винаги свободни: за базата и за самия телефон.
const _reserve = 100 * 1000 * 1000;

/// За секунда снимане: 2,6 Mbit с половин отгоре, защото телефонът не спазва
/// зададеното точно. По два пъти: оригиналът и шифрованото са заедно за малко.
const _bytesPerSecond = 2600 * 1000 ~/ 8 * 3 ~/ 2 * 2;

/// Колко може да се снима при [free] свободни байта; [Duration.zero] значи, че
/// няма място. Неизвестното място не пречи.
Duration allowedVideoDuration(int? free) {
  if (free == null) return maxVideoDuration;
  final allowed = Duration(seconds: (free - _reserve) ~/ _bytesPerSecond);
  if (allowed < minVideoDuration) return Duration.zero;
  return allowed > maxVideoDuration ? maxVideoDuration : allowed;
}
