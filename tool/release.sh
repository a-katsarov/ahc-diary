#!/bin/bash
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

# Повторяема release сглобка за Android в чисто копие, без мрежа, и проверка на
# готовите APK.
#   tool/release.sh [папка]
# Взимат се само файловете, които влизат в хранилището, затова липсващ файл се
# вижда тук, а не при F-Droid. Подписът е debug, докато няма истински ключ.
#   ABIS="arm64-v8a x86_64"   само тези архитектури; иначе и трите.
#   ONLINE=1   Gradle може да сваля от Google и Maven (първа сглобка).
#   RESUME=1   довършва сглобка, спряна от ограничението по време, от същото
#              копие; промените след него не влизат.
set -euo pipefail
source=$(cd "$(dirname "$0")/.." && pwd)
work=${1:-$HOME/.cache/ahctracker-release}
tree=$work/src
mkdir -p "$tree"

if [ -z "${RESUME:-}" ]; then
# Кешът на Gradle и на hook-овете не минава: всяка сглобка е отначало.
( cd "$source" && git ls-files -co --exclude-standard -z |
    while IFS= read -r -d '' file; do [ -e "$file" ] && printf '%s\0' "$file"; done ) |
  rsync -a --delete --delete-excluded --from0 --files-from=- "$source/" "$work/new/"
rm -rf "$tree" && mv "$work/new" "$tree"
fi
cd "$tree"

# Един NDK за всичко: версията е в build.gradle.kts, а hook-овете на sqlite3 и
# sodium иначе взимат най-новия инсталиран.
ndk=$(sed -n 's/^ *ndkVersion = "\(.*\)"$/\1/p' android/app/build.gradle.kts)
sdk=${ANDROID_SDK:-$(flutter config --machine | sed -n 's/.*"android-sdk": *"\([^"]*\)".*/\1/p')}
export ANDROID_NDK_HOME=$sdk/ndk/$ndk ANDROID_NDK_ROOT=$sdk/ndk/$ndk
# Без следене на файловете: на някои машини Gradle пада с NullPointerException,
# докато изброява файловите системи.
export GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.vfs.watch=false"
[ -d "$ANDROID_NDK_HOME" ] || { echo "Няма NDK $ndk в $sdk/ndk"; exit 2; }

# Сглобява се на еднакво място при всеки: пътят на папката влиза в APK, а в него е
# името на потребителя. Мястото е празна папка и само за този процес показва
# копието, затова в /tmp не се пише. Без ONLINE мрежата е само вътрешна (Gradle
# иска localhost).
place=/tmp/ahc-diary-build; mkdir -p $place
separate=--net; [ -n "${ONLINE:-}" ] && separate=
inside() { # inside подпапка команда…
  local folder=$1; shift
  command=(unshare --map-root-user --mount $separate bash -c '
    mount --bind "$1" "$2" && { [ -z "$3" ] || ip link set lo up; } && cd "$2/$4" &&
    exec unshare --user --map-user="$5" --map-group="$6" "${@:7}"'
    - "$tree" $place "$separate" "$folder" "$(id -u)" "$(id -g)" "$@")
}

inside . flutter pub get --offline --enforce-lockfile
"${command[@]}"

# Без --obfuscate и --split-debug-info: иначе описанията на грешки не се четат.
# sdkDownload=false: липсваща част на Android SDK е грешка, не сваляне.
grep -q sdkDownload android/gradle.properties ||
  echo android.builder.sdkDownload=false >> android/gradle.properties
# По една архитектура, за да се събира всяка в ограничението по време и на
# натоварена машина. APK са същите, както от една обща команда. С RESUME=1 вече
# готовите се прескачат.
apks=$work/apk; [ -n "${RESUME:-}" ] || rm -f "$apks"/app-*-release.apk
mkdir -p "$apks"
for pair in arm64:arm64-v8a arm:armeabi-v7a x64:x86_64; do
  name=app-${pair#*:}-release.apk
  [[ " ${ABIS:-arm64-v8a armeabi-v7a x86_64} " == *" ${pair#*:} "* ]] || continue
  [ -f "$apks/$name" ] && continue
  inside . flutter build apk --release --split-per-abi --no-pub \
    --target-platform "android-${pair%%:*}"
  HEAVY_LIMIT=${HEAVY_LIMIT:-1800} tool/heavy.sh "${command[@]}"
  cp "build/app/outputs/flutter-apk/$name" "$apks/.$name"
  mv "$apks/.$name" "$apks/$name"
done

inside android ./gradlew --offline -q :app:dependencies \
  --configuration releaseRuntimeClasspath
tool/heavy.sh "${command[@]}" > "$work/gradle.txt"

python3 tool/check_release.py --sdk "$sdk" --ndk "$ndk" --gradle "$work/gradle.txt" \
  --mapping build/app/outputs/mapping/release/mapping.txt \
  "$apks"/app-*-release.apk
echo "Готово: $apks"
