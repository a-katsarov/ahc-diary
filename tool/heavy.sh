#!/bin/bash
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

# Пуска една тежка команда веднага, с таван на паметта и на времето.
#   tool/heavy.sh flutter test --concurrency=2 --timeout=60s test/features/daily
# Без опашка и без чакане за памет или натоварване (решение от 23.12.2026).
# Изход 124: командата е спряна след HEAVY_LIMIT секунди (480).
timeout --kill-after=15 "${HEAVY_LIMIT:-480}" systemd-run --user --scope -q --slice=claude.slice \
  -p MemoryMax=6G -p MemorySwapMax=0 "$@"
code=$?
# Спрян по средата тест може да остави наполовина записан кеш, от който
# следващите компилации растат до тавана на паметта. Маха се и се прави нов.
case $code in
  124|137|143) [ "$1 $2" = "flutter test" ] && rm -f build/test_cache/build/*.dill.track.dill ;;
esac
exit $code
