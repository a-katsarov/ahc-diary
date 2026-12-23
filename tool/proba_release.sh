#!/bin/bash
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

# Проба на готовата release сглобка в собствен емулатор, само с измислени данни.
#   tool/proba_release.sh app-x86_64-release.apk [проба …]
# Пробите са install, icon, tile, reminders, archive, import, intents, leave, video,
# share и broken, в този ред; от leave нататък искат дневника от install. import иска
# архивите от tool/arhiv_proba_test.dart в $D/arhivi. OLD=стара.apk проверява и
# обновяване (същият подпис и идентификатор).
# Емулаторът е без прозорец, с изтрити данни и на свой порт; другите не се пипат.
# Държи около 4,6 GB: спира се сам накрая, затова STAY=1 е само за дописване на
# самия скрипт. С RUNNING=1 се ползва вече пуснат от предишно викане със STAY=1.
# Снимките, екраните и logcat остават в $D.
set -u
apk=$1; shift
tests=("$@"); [ $# -eq 0 ] && tests=(install icon tile reminders archive import intents leave video share broken)
D=${D:-$HOME/.cache/ahctracker-proba}; mkdir -p "$D/avd" "$D/out"
sdk=${ANDROID_SDK:-$HOME/Android/Sdk}
export ANDROID_AVD_HOME=$D/avd ANDROID_SDK_ROOT=$sdk ANDROID_HOME=$sdk
pkg=org.ahcbg.diary; port=5590; device=emulator-$port; mark=ProbaMarker; pin=1234
image="system-images;android-35;google_apis;x86_64"
source=$(cd "$(dirname "$0")/.." && pwd)
failed=0; count=0
exec 3>&1 # проверките крият изхода си, находките не

adb() { "$sdk/platform-tools/adb" -s $device "$@"; }
ok() { echo "ДА    $1"; }
no() { echo "НЕ    $1"; failed=$((failed + 1)); }
check() { local text=$1; shift; if "$@" >/dev/null 2>&1; then ok "$text"; else no "$text"; fi; }

# --- екранът
dump() { # екранът като XML; няколко опита, защото анимация го проваля
  local wait_at
  # Без това при неуспех остава предишният екран и проверката съди по него.
  echo '<hierarchy/>' > "$D/u.xml"
  for _ in 1 2 3 4 5 6; do
    adb shell rm -f /sdcard/u.xml
    adb shell uiautomator dump /sdcard/u.xml 2>/dev/null | grep -q dumped || { sleep 2; continue; }
    adb exec-out cat /sdcard/u.xml > "$D/u.xml"
    # Натоварена машина: прозорецът покрива всичко, докато не се натисне „Wait“.
    grep -qE "(isn't|isn&apos;t|is not|keeps) (responding|stopping)" "$D/u.xml" || return 0
    if grep -qE "AHC Diary (isn't|isn&apos;t|is not|keeps)" "$D/u.xml"; then
      no "НАХОДКА: Android казва, че дневникът не отговаря" >&3; cp "$D/u.xml" "$D/out/ne-otgovarya-$SECONDS.xml"
    else echo "      (System UI не отговаря, натискам Wait)" >&3; fi
    wait_at=$(place '^Wait$'); [ -n "$wait_at" ] && adb shell input tap $wait_at; sleep 5
  done
}
shot() { # снимка и текст; забранените екрани излизат черни на снимката
  count=$((count + 1)); local name; name=$(printf '%02d-%s' $count "$1")
  adb exec-out screencap -p > "$D/out/$name.png"; dump; cp "$D/u.xml" "$D/out/$name.xml"
}
sees() { dump; python3 -I - "$1" "$D/u.xml" <<'P'
import re, sys, xml.etree.ElementTree as E
nodes = E.parse(sys.argv[2]).iter('node')
sys.exit(not any(re.search(sys.argv[1], n.get(k, '')) for n in nodes for k in ('text', 'content-desc', 'hint')))
P
}
# При един профил името не е на „Днес“, а в спешната карта.
whole() { press '^Emergency card' 4 && awaits $mark; local found=$?; adb shell input keyevent 4; sleep 2; return $found; }
hides() { ! sees "$1" && grep -q '<node' "$D/u.xml"; } # непрочетен екран не е доказателство
place() { python3 -I - "$1" "$D/u.xml" <<'P'
import re, sys, xml.etree.ElementTree as E
for n in E.parse(sys.argv[2]).iter('node'):
    texts = [n.get(k, '') for k in ('text', 'content-desc', 'hint')]
    if (sys.argv[1] == 'EDIT' and 'EditText' in n.get('class', '')) or \
            any(re.search(sys.argv[1], t) for t in texts if t):
        a, b, c, d = map(int, re.findall(r'\d+', n.get('bounds')))
        if c > a and d > b:
            print((a + c) // 2, (b + d) // 2)
            break
P
}
press() { # press текст [чакане след това]; чака го до минута и превърта надолу
  local at end=$((SECONDS + 60)) tries=0
  while [ $SECONDS -lt $end ]; do
    dump; at=$(place "$1")
    [ -n "$at" ] && { adb shell input tap $at; sleep "${2:-2}"; return 0; }
    tries=$((tries + 1))
    # Първо се чака екранът да се нареди, после се търси по-надолу и пак отгоре.
    case $((tries % 10)) in
      1 | 2) sleep 2 ;;
      9 | 0) adb shell input swipe 540 700 540 1900 200; sleep 1 ;;
      *) adb shell input swipe 540 1700 540 900 300; sleep 1 ;;
    esac
  done
  echo "      няма: $1"; return 1
}
awaits() { wait_for "$1" 60; }
fields() { # поред във всяко поле: стойност; празна се прескача
  local index=0 value at
  for value in "$@"; do
    index=$((index + 1)); [ -n "$value" ] || continue
    at=
    for _ in $(seq 20); do
      dump; at=$(python3 -I - $index "$D/u.xml" <<'P'
import re, sys, xml.etree.ElementTree as E
found = [n for n in E.parse(sys.argv[2]).iter('node') if 'EditText' in n.get('class', '')]
if len(found) >= int(sys.argv[1]):
    a, b, c, d = map(int, re.findall(r'\d+', found[int(sys.argv[1]) - 1].get('bounds')))
    print((a + c) // 2, (b + d) // 2)
P
      ); [ -n "$at" ] && break; sleep 2
    done
    [ -n "$at" ] || { echo "      няма поле №$index"; return 1; }
    adb shell input tap $at; sleep 1; adb shell input text "$value"; adb shell input keyevent 111; sleep 1
  done
}
texts() { dump; python3 -I - "$D/u.xml" <<'P'
import sys, xml.etree.ElementTree as E
print([t for n in E.parse(sys.argv[1]).iter('node') for t in [n.get('text') or n.get('content-desc')] if t][:30])
P
}
front() { adb shell dumpsys activity activities | grep -m1 -E "topResumedActivity|mResumedActivity"; }
# Както от началния екран: с иконата, а не направо с името на екрана.
icon() { adb shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep "${1:-6}"; }
home() { adb shell input keyevent 3; sleep "${1:-5}"; }
wait_for() { # wait_for текст секунди
  local end=$((SECONDS + $2))
  while [ $SECONDS -lt $end ]; do sees "$1" && return 0; sleep 1; done; return 1
}
start() { adb shell am start -W -n $pkg/.MainActivity >/dev/null 2>&1; sleep "${1:-6}"; }
stop() { adb shell am force-stop $pkg; }
crashes() { adb logcat -d -b crash | grep -c "Process: $pkg"; }
calm() { [ "$(crashes)" = 0 ]; }
enter_pin() { adb shell input text $pin; adb shell input keyevent 66; sleep "${1:-4}"; }
wake() { adb shell input keyevent KEYCODE_WAKEUP; sleep 1; adb shell wm dismiss-keyguard; sleep 2; }

# --- емулаторът
booted() {
  timeout 180 "$sdk/platform-tools/adb" -s $device wait-for-device || exit 1
  for _ in $(seq 120); do
    [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 2
  done
  # Иначе „System UI isn't responding“ покрива екрана.
  sleep 50; wake
}
if [ -z "${RUNNING:-}" ]; then
  [ -d "$D/avd/proba.avd" ] || echo no | "$sdk/cmdline-tools/latest/bin/avdmanager" \
    create avd -n proba -k "$image" -d pixel_6 >/dev/null 2>&1
  setsid "$sdk/emulator/emulator" -avd proba -port $port -wipe-data -no-window -no-audio \
    -no-snapshot -no-boot-anim -gpu swiftshader_indirect -memory 2560 -cores 3 \
    > "$D/emu.log" 2>&1 < /dev/null &
  emulator=$!
  [ -n "${STAY:-}" ] || trap 'adb emu kill >/dev/null 2>&1; sleep 4; kill $emulator 2>/dev/null' EXIT
  booted
fi

# --- пробите
test_install() {
  adb uninstall $pkg >/dev/null 2>&1
  adb install "${OLD:-$apk}" | tail -1
  adb shell pm grant $pkg android.permission.POST_NOTIFICATIONS
  adb logcat -b all -c
  start 10; shot purvo-otvaryane
  check "първото отваряне пита за профил" awaits 'Add a profile'
  press 'Add a profile$' 3; fields $mark 5 6 2020; press '^Save( and continue)?$' 2
  adb exec-out screencap -p > "$D/out/saobshtenie.png"; shot profil
  check "съобщението има бутон за затваряне" grep -qE '(content-desc|text)="(Close|Dismiss)' "$D/u.xml"
  # След първия профил идва настройката стъпка по стъпка.
  if awaits 'Finish later|Episode now' && sees 'Finish later'; then
    shot nastroyka; ok "след профила идва настройката"
    press '^Finish later$' 4; shot sled-nastroykata
    check "„Днес“ предлага тя да се довърши" awaits 'Finish the setup'
  fi
  sleep 8; check "съобщението изчезва само" hides 'The profile has been added'
  if awaits 'Episode now'; then ok "профилът е записан и „Днес“ се отваря"
  else no "профилът не е създаден; останалото няма смисъл"; texts; exit 1; fi
  stop; start 8; check "и след ново отваряне е цял" whole
  if [ -n "${OLD:-}" ]; then
    press 'Episode now' 6; adb shell input keyevent 4; sleep 3; stop; sleep 3
    adb install -r "$apk" | tail -1
    check "обновяване, без отваряне: напомнянията са насрочени" all_set "след обновяване от старата версия"
    start 10; shot sled-obnovyavane
    check "новата версия отваря стария дневник" whole
    check "и записаният пристъп е в него" awaits 'Episode in progress'
  fi
  check "няма срив" calm
}

alarms() { adb shell dumpsys -t 60 alarm | grep -cE "^ *RTC_WAKEUP.*$pkg"; }
all_set() { # всичките напомняния: по две за 14 дни и двете „скоро спират“
  local count end=$((SECONDS + ${2:-120}))
  while [ $SECONDS -lt $end ]; do count=$(alarms); [ "$count" -ge 28 ] && break; sleep 5; done
  echo "      $1: $count" >&3; [ "$count" -ge 28 ]
}
test_reminders() {
  icon 8; check "насрочени са всички" all_set "при отваряне"
  stop; sleep 2; echo "      веднага след принудително спиране: $(alarms)"; icon 8
  check "и след принудително спиране" all_set "след принудително спиране"
  adb reboot; sleep 8; booted
  check "и след рестарт, без отваряне" all_set "след рестарт"
  adb install -r "$apk" | tail -1
  check "и след обновяване, без отваряне" all_set "след обновяване"
  # Друг език, докато приложението е затворено: чакащите текстове се сменят.
  adb root >/dev/null; sleep 3
  adb shell "setprop persist.sys.locale bg-BG; stop; start"; sleep 5; booted
  local end=$((SECONDS + 120)) bulgarian=1
  while [ $SECONDS -lt $end ]; do
    adb shell cat /data/data/$pkg/shared_prefs/scheduled_notifications.xml | grep -q "Как мина денят" &&
      { bulgarian=0; break; }; sleep 5
  done
  check "смяна на езика при затворено приложение: чакащите са на новия" [ $bulgarian = 0 ]
  adb shell "setprop persist.sys.locale en-US; stop; start"; sleep 5; booted; icon 8
  check "и пак са всички" all_set "след смяна на езика"
  # Часът се мести точно преди напомнянето в 20:30.
  adb root >/dev/null; sleep 3
  adb shell settings put global auto_time 0
  adb shell "date $(date +%m%d)2029$(date +%Y).30" >/dev/null; sleep 100
  adb shell cmd statusbar expand-notifications; sleep 3; shot napomnyane
  check "напомнянето идва и след рестарт" awaits 'How was the day'
  check "в него няма име" hides $mark
  adb shell cmd statusbar collapse; sleep 1
  adb shell settings put global auto_time 1; adb unroot >/dev/null; sleep 3
  check "няма срив" calm
}

# open_archive файл: пуска „Отвори с“, както го прави приложението за файлове
open_archive() {
  adb push "$1" /sdcard/Download/ >/dev/null
  adb shell content call --method scan_volume --uri content://media --arg external_primary >/dev/null; sleep 3
  local id; id=$(adb shell content query --uri content://media/external/file --projection _id \
    --where "\"_display_name='$(basename "$1")'\"" | grep -oE '[0-9]+$' | tail -1)
  adb shell am start -a android.intent.action.VIEW -t application/octet-stream --grant-read-uri-permission \
    -d content://media/external/file/$id -n $pkg/.OpenArchiveActivity >/dev/null
}
# При текущ пристъп архивът чака на „Днес“ и се отваря оттам.
review() { # review секунди: стига до паролата
  wait_for 'Backup password|A backup is waiting' "$1" || return 1
  sees 'A backup is waiting' && press '^Review$' 4
  wait_for 'Backup password' "$1"
}
test_archive() {
  cp "$source/test/data/backup/fixtures/archive-v1.diary" "$D/proba.diary"
  # От root правото за четене не се предава и дневникът с право отказва файла.
  adb unroot >/dev/null 2>&1; sleep 3
  stop; adb logcat -b crash -c; open_archive "$D/proba.diary"; review 90; shot arhiv-spryano
  check "спряно приложение: пита за паролата на архива" awaits 'Backup password'
  check "показва името на файла" awaits 'proba.diary'
  fields wrong-password-123
  press '^Open$' 8; shot arhiv-greshna-parola
  check "грешна парола: остава на екрана" awaits 'Backup password'
  # Първото „Назад“ може само да скрие клавиатурата.
  adb shell input keyevent 4; sleep 3; sees 'Backup password' && { adb shell input keyevent 4; sleep 3; }
  check "след „Назад“ няма копие" no_copies
  # Чакащ архив, отказан от „Днес“.
  awaits 'Episode (now|in progress)'; sees 'Episode in progress' || { press 'Episode now' 6; adb shell input keyevent 4; sleep 3; }
  open_archive "$D/proba.diary"; check "при текущ пристъп чака на „Днес“" awaits 'A backup is waiting'
  # Съобщението долу покрива бутона, докато не изчезне.
  for _ in $(seq 15); do sees 'waiting in Today' || break; sleep 1; done
  press 'Do not import' 4; check "след „Do not import“ няма копие" no_copies
  check "няма срив" calm
}

no_copies() { # временните копия в папката на приложението
  adb root >/dev/null; sleep 3
  local left; left=$(adb shell "ls -d /data/data/$pkg/cache/{diary-open,diary-import,file_picker}/* 2>/dev/null")
  adb unroot >/dev/null; sleep 3
  [ -z "$left" ] || { echo "$left"; return 1; }
}
test_import() {
  local name file
  for name in malak golyam; do
    file=$D/arhivi/$name.diary; [ -f "$file" ] || { no "няма $file"; continue; }
    echo "      $name: $(($(stat -c %s "$file") / 1000000)) MB"
    stop; adb logcat -b crash -c; open_archive "$file"
    if [ $name = golyam ]; then
      check "голям файл, спряно приложение: казва, че се отваря" wait_for 'Opening the file' 30; shot golyam-otvarya-se
    fi
    check "$name: стига до паролата" review 240
    fields cloud-bridge-pear-lamp-north-hammer; press '^Open$' 3
    wait_for '^My profile$' 180 && press '^My profile$' 3
    wait_for 'Import [0-9]+ record' 120
    sees 'Another profile, add it' && press 'Another profile, add it' 2
    shot $name-pregled
    check "$name: вярната парола отваря прегледа" awaits 'Import [0-9]+ record'
    [ $name = golyam ] && press 'Import the videos and photos too' 2
    press '^Import [0-9]+ record' 4; wait_for 'imported' 240; shot $name-vneseno
    check "$name: внесено" awaits 'imported'
    check "$name: няма останало копие" no_copies
    check "няма срив" calm
  done
}

step() { grep -oE 'Step [0-9]+ of' "$D/u.xml" | head -1 | grep -oE '[0-9]+'; }
test_setup() { # началната настройка докрай, на нов дневник
  adb shell pm clear $pkg >/dev/null; adb logcat -b crash -c; start 10
  press 'Add a profile$' 3; fields $mark 5 6 2020; press '^Save' 4
  local before now
  for _ in $(seq 14); do
    awaits 'Step [0-9]+ of|^Go to' || break
    now=$(step); sees '^Go to' && { shot nastroyka-gotovo; break; }
    shot nastroyka-$now; echo "      стъпка $now: $(texts | cut -c1-90)"
    before=$now
    # „Takes nothing“ сам води напред.
    if sees '^Takes nothing$'; then press '^Takes nothing$' 2; else press '^(Next|Skip)$' 2; fi
    for _ in $(seq 15); do dump; now=$(step); [ "$now" != "$before" ] && break; sleep 2; done
    [ "$now" = "$before" ] && { no "стъпка $before не продължава"; break; }
  done
  check "настройката стига до края" awaits '^Go to'
  press '^Go to' 5; check "и води в „Днес“" awaits 'Episode now'
  check "„Днес“ вече не предлага настройката" hides 'Finish the setup'
  stop; start 8; check "след ново отваряне дневникът е цял" whole
  check "няма срив" calm
}

test_job() { # работа, която не се събира във времето на приемника
  adb root >/dev/null; sleep 3; adb logcat -b crash -c
  local dir=/data/data/$pkg/files/diary/reminders taken=1 before
  # Принудително спряно: нито една аларма. 0x20 го буди, 0x10000000 дава 8 секунди.
  stop; sleep 2; echo "      преди: $(alarms)"
  # Празна ключалка се чака 20 секунди, тоест повече от времето на приемника.
  adb shell "rm -f $dir/lock; : > $dir/lock; chown \$(stat -c %u:%g $dir) $dir/lock"
  adb shell am broadcast -n $pkg/.ReminderReceiver -a android.intent.action.BOOT_COMPLETED -f 0x10000020 >/dev/null 2>&1 &
  for _ in $(seq 18); do
    adb shell dumpsys jobscheduler > "$D/out/zadachi.txt"
    grep -aq "JOB #.*$pkg/.ReminderJob" "$D/out/zadachi.txt" && { taken=0; break; }; sleep 1
  done
  grep -a "$pkg/.ReminderJob" "$D/out/zadachi.txt" | head -3 | cut -c1-150
  check "работата е поета от задачата" [ $taken = 0 ]
  # И ако Android спре процеса, преди да е насрочил нещо, задачата я прави отначало.
  adb shell "kill -9 \$(pidof $pkg)"; before=$(alarms); echo "      след убития процес: $before"
  check "процесът е спрян, преди да е насрочил" [ "$before" = 0 ]
  # Резервната аларма е неточна: до около две минути след началото.
  check "и всички напомняния са насрочени, без отваряне" all_set "след задачата" 180
  adb unroot >/dev/null; sleep 3; check "няма срив" calm
}

test_icon() { # снимките се гледат с очи
  adb unroot >/dev/null 2>&1; home; shot nachalen-ekran
  adb shell input swipe 540 1900 540 500 300; sleep 3; shot vsichki-prilozheniya
  adb shell input keyevent 4; start 5; home; adb shell input keyevent KEYCODE_APP_SWITCH; sleep 4; shot skoroshni; home
  # Нашата икона на началния екран, с името на двата езика.
  local at language
  adb shell input swipe 540 1900 540 500 300; sleep 4; dump; at=$(place '^AHC Diary$')
  [ -n "$at" ] && ok "името в списъка е „AHC Diary“" || no "името в списъка е „AHC Diary“"
  [ -n "$at" ] && adb shell input draganddrop $at 300 700 2500; sleep 3
  adb root >/dev/null; sleep 3
  for language in bg-BG en-US; do
    adb shell "setprop persist.sys.locale $language; stop; start"; sleep 5; booted; home; shot ime-$language
    # Името се гледа на снимката: часовникът се движи и текстът на списъка понякога не се чете.
    adb shell input swipe 540 1900 540 500 300; sleep 4; shot spisak-$language; home
  done
  # Тематичните икони на Pixel Launcher.
  adb root >/dev/null; sleep 3
  adb shell content update --uri content://com.google.android.apps.nexuslauncher.grid_control/icon_themed \
    --bind boolean_value:b:true; sleep 5; home; shot tematichna
  adb unroot >/dev/null; sleep 3
}

test_leave() { # връщане през иконата: какво се затваря и какво остава
  adb logcat -b crash -c; stop; icon 9
  awaits 'Episode (now|in progress)'; sees 'Episode in progress' || { press 'Episode now' 6; adb shell input keyevent 4; sleep 3; }
  press 'Episode in progress' 5; home; icon; shot tekusht
  check "текущият пристъп остава отворен" awaits 'What do you see|Episode ended'
  adb shell input keyevent 4; sleep 3
  press '^More' 3; press '^Profiles' 4; press 'Add a profile' 4; fields Nedopisano
  home; icon; shot nedopisano
  check "недописаната форма остава" awaits 'Nedopisano'
  adb shell input keyevent 4; sleep 2; adb shell input keyevent 4; sleep 2
  sees 'Discard|Leave' && press 'Discard|Leave' 3
  stop; icon 9; press '^More' 3; press 'Import' 4; press 'Choose a file' 7
  shot izbor-na-fayl; home; icon; shot izbor-sled-ikonata
  # Android пази прозорец, от който приложението чака отговор.
  front | grep -q "$pkg" && no "изборът на файл остава отворен" || ok "изборът на файл остава отворен"
  adb shell input keyevent 4; sleep 3
  check "„Назад“ от избора се приема за отказ" awaits 'Choose a file'
  check "няма останало копие" no_copies
  check "няма срив" calm
}

test_tile() { # плочката: „Записано“ с часа до 3 с, после само „Пристъп сега“
  adb logcat -b crash -c; stop; icon 8; home
  adb shell cmd statusbar add-tile $pkg/.QuickRecordTile; sleep 3
  adb shell cmd statusbar expand-settings; sleep 5; shot plochka-predi
  local at; at=$(place '^Episode now'); [ -n "$at" ] || { no "плочката се вижда в панела"; return; }
  adb shell input tap $at; sleep 1.5; adb exec-out screencap -p > "$D/out/plochka-3s.png"
  sleep 5; shot plochka-sled-5s
  check "след 5 секунди пише само „Пристъп сега“" awaits '^Episode now'
  check "и няма час от записа" hides 'Saved'
  adb shell cmd statusbar collapse; sleep 2; icon 9; shot plochka-v-dnevnika
  check "записът е в дневника" awaits 'Episode in progress'
  # Widget-ът: системният въпрос идва от приложението.
  press '^More' 3; press 'Lock screen' 4; press 'Add the widget' 5
  sees 'Add to home|Add automatically' && press 'Add to home|Add automatically' 4; home; home; shot widget
  check "няма срив" calm
}

test_video() { # системният въпрос за камерата и запис, прекъснат през иконата
  adb logcat -b crash -c; stop; icon 9
  awaits 'Episode (now|in progress)'; sees 'Episode in progress' || { press 'Episode now' 6; adb shell input keyevent 4; sleep 3; }
  press 'Episode in progress' 5; press 'Record video' 6; press 'Start recording' 6; shot vapros-kamera
  home; icon; shot vapros-sled-ikonata; echo "      след иконата: $(texts | cut -c1-160)"
  adb shell pm grant $pkg android.permission.CAMERA; adb shell pm grant $pkg android.permission.RECORD_AUDIO
  stop; icon 9; check "пристъпът още тече" awaits 'Episode in progress'
  press 'Episode in progress' 5; press 'Record video' 6; press 'Start recording' 8; shot snima
  check "снима се" awaits 'Recording:|Stop and save'
  home; icon 10; shot snima-sled-ikonata; echo "      след иконата: $(texts | cut -c1-200)"
  sees 'Stop and save' && press 'Stop and save' 10
  stop; icon 9; press 'Episode in progress' 6; press 'Videos' 1; shot sled-videoto
  check "заснетото не е загубено" awaits 'Video|Play'
  adb root >/dev/null; sleep 3
  adb shell "find /data/data/$pkg/cache -name '*.mp4' -o -name '*.temp'" | grep -q . &&
    no "няма незащитено видео в cache" || ok "няма незащитено видео в cache"
  adb unroot >/dev/null; sleep 3
  check "няма срив" calm
}

test_intents() {
  adb unroot >/dev/null 2>&1; sleep 3; adb logcat -b crash -c; stop
  local open="-n $pkg/.OpenArchiveActivity" refused='did not hand over the file'
  adb shell am start -a android.intent.action.VIEW -t application/octet-stream \
    -d content://com.android.contacts/contacts/1 $open >/dev/null 2>&1; sleep 9; review 10; shot bez-pravo
  check "адрес без право: обяснява, че файлът не е даден" awaits "$refused"
  stop
  adb shell am start -a android.intent.action.VIEW -d file:///data/data/$pkg/files/diary/diary.db \
    $open >/dev/null 2>&1; sleep 9; review 10; shot fail
  check "file:// към базата се отказва" awaits "$refused"
  stop
  adb shell am start -a $pkg.OPEN_ARCHIVE -d content://$pkg.flutter.share_provider/cache/x \
    -n $pkg/.MainActivity >/dev/null 2>&1; sleep 9; review 10; shot sobstven
  check "адрес на самото приложение се отказва" awaits "$refused"
  adb shell am startservice -n $pkg/.QuickRecordTile 2>&1 | grep -qiE "error|exception|denial|requires" &&
    ok "плочката не се пуска отвън" || no "плочката не се пуска отвън"
  adb shell am broadcast -n $pkg/.ReminderReceiver -a android.intent.action.BOOT_COMPLETED 2>&1 |
    grep -qiE "exception|denial" && ok "чужд BOOT_COMPLETED се отказва" || no "чужд BOOT_COMPLETED се отказва"
  check "няма срив" calm
}

test_share() { # споделяне и печат, оставени отворени, и връщане в заключен дневник
  adb shell locksettings set-pin $pin >/dev/null; stop; start 8; shot sistemno-otklyuchvane
  check "с код на телефона дневникът иска отключване" awaits "Confirm that it is you|diary is locked"
  check "и под него нищо не се вижда" hides "Episode (now|in progress)"
  enter_pin 5; check "кодът го отключва" awaits "Episode (now|in progress)"
  awaits 'Episode (now|in progress)'; sees 'Episode in progress' || { press 'Episode now' 6; adb shell input keyevent 4; sleep 3; }
  local kind button
  for kind in share print; do
    [ $kind = share ] && button='Share the PDF' || button='Print or save as PDF'
    # Код, въведен преди системния прозорец, се губи и дневникът остава заключен.
    stop; icon 8; awaits "Confirm that it is you"; sleep 3; enter_pin 6
    awaits '^Reports' || { no "$kind: кодът отключва дневника"; continue; }
    press '^Reports' 3; press "Doctor's report" 5; press "$button" 14; shot $kind-otvoreno
    front | grep -q "$pkg" && no "$kind: прозорецът на Android се отвори" || ok "$kind: прозорецът на Android се отвори"
    home; icon; shot $kind-ikona
    check "$kind: през иконата дневникът е заключен" awaits "Confirm that it is you|diary is locked"
    check "$kind: през иконата нищо от дневника не се вижда" hides "$mark|Episode (now|in progress)|Doctor|Page 1"
  done
  adb shell locksettings clear --old $pin >/dev/null
  check "няма срив" calm
}

test_broken() { # повредена база, докато приложението работи и при старт
  adb root >/dev/null; sleep 4
  local db=/data/data/$pkg/files/diary/diary.db size file found
  check "базата е на мястото си" adb shell "[ -f $db ]"
  stop
  # И -wal: там може да са последните записи.
  adb shell "for f in $db $db-wal; do [ -f \$f ] && cp \$f /data/local/tmp/\$(basename \$f).copy; done"
  start 10; adb logcat -b all -c
  size=$(adb shell stat -c %s $db | tr -d '\r')
  adb shell "dd if=/dev/urandom of=$db bs=4096 seek=1 count=$((size / 4096 - 1)) conv=notrunc" >/dev/null 2>&1
  # Прочетеното вече е в паметта, затова се развалят и -wal, и -shm, и се пише.
  adb shell "for f in $db-wal $db-shm; do [ -s \$f ] && dd if=/dev/urandom of=\$f bs=4096 count=\$(((\$(stat -c %s \$f) + 4095) / 4096)) conv=notrunc; done" >/dev/null 2>&1
  for tab in Reports Treatment More Today; do press "^$tab" 4; done
  press 'Add a past episode' 4; press 'Save' 5; shot povredena-raboti
  adb logcat -d -b all > "$D/out/logcat-raboti.txt"
  stop; adb logcat -b all -c; start 10; shot povredena-start
  adb logcat -d -b all > "$D/out/logcat-start.txt"
  check "повреден дневник: спокойно обяснение" awaits 'has not deleted or overwritten anything'
  for file in raboti start; do
    # Редовете на самото приложение: по номера на процеса му и по името.
    found=$(grep -aE "$mark|SqliteException|[^A-Za-z](SELECT|INSERT|UPDATE) |package:(ahc_diary|drift|sqlite3)|diary\.db" \
      "$D/out/logcat-$file.txt" | grep -avE "adbd|uiautomator|am_|wm_" | head -5)
    if [ -z "$found" ]; then ok "logcat ($file): без данни, заявки и следи от кода"
    else no "logcat ($file): без данни, заявки и следи от кода"; echo "$found" | cut -c1-220; fi
  done
  stop
  adb shell "rm -f $db-shm $db-wal; cd /data/local/tmp; cat diary.db.copy > $db
    if [ -f diary.db-wal.copy ]; then cat diary.db-wal.copy > $db-wal; chown \$(stat -c %u:%g $db) $db-wal; chmod 600 $db-wal; restorecon $db-wal; fi
    rm -f diary.db*.copy"
  start 10; shot varnata; check "след връщане на файла дневникът е цял" whole
  adb unroot >/dev/null; sleep 3
}

for name in "${tests[@]}"; do echo; echo "== $name ($(date +%H:%M:%S))"; "test_$name"; done
echo; [ $failed = 0 ] && echo "Всичко мина" || echo "Неминали: $failed"
echo "Снимки, екрани и logcat: $D/out"
exit $((failed > 0))
