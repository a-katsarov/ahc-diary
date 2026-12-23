#!/usr/bin/env python3
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

"""Прави иконата на приложението и иконата за известията от едни и същи форми.

Тефтер с отметка: без лого и без нищо, което издава диагнозата.
Нужен е само Inkscape. Пише в android/ и ios/, а icon.svg до този файл е за
преглед и за магазините.
"""
import json
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"

TOP, BOTTOM = "#125C7F", "#0B3447"
PAGE, SPINE, RIBBON = "#FFFFFF", "#B3D3E4", "#F0909C"

# Поле 108 на 108, както е при Android; всичко е в средния кръг от 66.
# Тъмният отстъп около лентата е истинско отместване на контура ѝ: еднаква ширина и остри върхове.
PAGE_PATH = "M35.04,35.04L45.04,35.04C44.8,36.91 44.83,38.84 45.14,40.7C45.44,42.55 45.99,44.34 46.62,46.03C47.25,47.72 47.97,49.3 48.6,50.8C49.23,52.3 49.76,53.7 50.13,55.01C50.48,56.32 50.66,57.54 50.66,58.74L50.66,61.78L50.66,64.84L50.66,75.1L60.5,62.44L70.34,75.1L70.34,64.84L70.34,61.78L70.34,58.74C70.34,56.75 70.02,54.78 69.5,52.91C68.96,51.04 68.25,49.28 67.55,47.62C66.84,45.95 66.15,44.4 65.64,42.94C65.12,41.48 64.77,40.15 64.64,38.87C64.5,37.58 64.56,36.36 64.81,35.04L66.64,35.04A8.13,8.13 0 0 1 74.77,43.16L74.77,72.06A8.13,8.13 0 0 1 66.64,80.19L35.04,80.19A2.71,2.71 0 0 1 32.33,77.48L32.33,37.75A2.71,2.71 0 0 1 35.04,35.04Z"
SPINE_PATH = "M35.04,35.04L38.65,35.04L38.65,80.19L35.04,80.19A2.71,2.71 0 0 1 32.33,77.48L32.33,37.75A2.71,2.71 0 0 1 35.04,35.04Z"
RIBBON_PATH = "M51.29,26.91L63.93,26.91C63.17,28.68 62.42,30.45 61.89,32.21C61.35,33.98 61.04,35.75 61.04,37.52C61.04,39.29 61.35,41.06 61.89,42.82C62.42,44.59 63.17,46.36 63.93,48.13C64.69,49.9 65.44,51.67 65.97,53.43C66.52,55.2 66.82,56.97 66.82,58.74L66.82,61.78L66.82,64.84L60.5,56.71L54.18,64.84L54.18,61.78L54.18,58.74C54.18,56.97 53.87,55.2 53.33,53.43C52.8,51.67 52.05,49.9 51.29,48.13C50.53,46.36 49.78,44.59 49.25,42.82C48.71,41.06 48.4,39.29 48.4,37.52C48.4,35.75 48.71,33.98 49.25,32.21C49.78,30.45 50.53,28.68 51.29,26.91Z"
# Опростеният рисунък за малки размери: по-широка и по-права лента, без гръб.
SMALL_PAGE = "M35.04,35.04L45.21,35.04C45.11,36.69 45.14,38.36 45.28,40C45.41,41.65 45.66,43.26 45.95,44.82C46.23,46.38 46.56,47.88 46.86,49.31C47.16,50.76 47.41,52.14 47.59,53.47C47.77,54.8 47.86,56.09 47.86,57.39L47.86,60.66L47.86,63.93L47.86,74.15L58.97,61.65L70.07,74.15L70.07,63.93L70.07,60.66L70.07,57.39C70.07,55.69 69.95,53.99 69.72,52.34C69.5,50.69 69.19,49.09 68.87,47.54C68.55,46.01 68.23,44.54 67.97,43.12C67.72,41.7 67.53,40.34 67.44,39.01C67.34,37.67 67.35,36.37 67.44,35.04L66.64,35.04A8.13,8.13 0 0 1 74.77,43.16L74.77,72.06A8.13,8.13 0 0 1 66.64,80.19L35.04,80.19A2.71,2.71 0 0 1 32.33,77.48L32.33,37.75A2.71,2.71 0 0 1 35.04,35.04Z"
SMALL_RIBBON = "M50.39,26.91L64.84,26.91C64.48,28.6 64.13,30.3 63.88,31.98C63.63,33.68 63.48,35.37 63.48,37.07C63.48,38.76 63.63,40.45 63.88,42.14C64.13,43.84 64.48,45.53 64.84,47.23C65.19,48.92 65.54,50.61 65.79,52.3C66.05,54 66.19,55.69 66.19,57.39L66.19,60.66L66.19,63.93L58.97,55.81L51.74,63.93L51.74,60.66L51.74,57.39C51.74,55.69 51.6,54 51.35,52.3C51.09,50.61 50.74,48.92 50.39,47.23C50.04,45.53 49.68,43.84 49.43,42.14C49.18,40.45 49.03,38.76 49.03,37.07C49.03,35.37 49.18,33.68 49.43,31.98C49.68,30.3 50.04,28.6 50.39,26.91Z"

# Известието: 66 на 66 от полето, върху 24 dp.
NOTE_X, NOTE_Y, NOTE_SIDE = 22, 21, 66

LARGE = [(PAGE, PAGE_PATH), (SPINE, SPINE_PATH), (RIBBON, RIBBON_PATH)]
SMALL = [(PAGE, SMALL_PAGE), (RIBBON, SMALL_RIBBON)]


def svg(corner, size=72):
    """Видимата част от полето: 72 от 18-ата точка. До 40 px е опростеният рисунък."""
    paths = "\n".join(f'  <path d="{d}" fill="{color}"/>' for color, d in (SMALL if size <= 40 else LARGE))
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="18 18 72 72">
  <defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{TOP}"/><stop offset="1" stop-color="{BOTTOM}"/>
  </linearGradient></defs>
  <rect x="18" y="18" width="72" height="72" rx="{corner}" fill="url(#g)"/>
{paths}
</svg>
"""


def vector(size, viewport, paths, shift=None):
    body = "\n".join(
        f'    <path android:fillColor="{color}"\n        android:pathData="{data}"/>' for color, data in paths
    )
    if shift:
        body = f'    <group android:translateX="{shift[0]}" android:translateY="{shift[1]}">\n{body}\n    </group>'
    return f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Създава се от tool/icon/make_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{viewport}"
    android:viewportHeight="{viewport}">
{body}
</vector>
"""


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def png(folder, target, size, corner=0, opaque=False):
    source = Path(folder) / "i.svg"
    source.write_text(svg(corner, size), encoding="utf-8")
    target.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["inkscape", str(source), "--export-type=png", f"--export-filename={target}", "-w", str(size), "-h", str(size)],
        check=True,
        capture_output=True,
    )
    if opaque:
        # App Store отказва икона с прозрачност.
        subprocess.run(["convert", str(target), "-alpha", "off", str(target)], check=True)


def main():
    white = "#FFFFFF"
    write(RES / "drawable/ic_launcher_foreground.xml", vector(108, 108, LARGE))
    write(RES / "drawable/ic_launcher_monochrome.xml", vector(108, 108, [(white, d) for _, d in LARGE]))
    write(
        RES / "drawable/ic_notification.xml",
        vector(24, NOTE_SIDE, [(white, d) for _, d in SMALL], (-NOTE_X, -NOTE_Y)),
    )
    write(
        RES / "drawable/ic_launcher_background.xml",
        f"""<?xml version="1.0" encoding="utf-8"?>
<!-- Създава се от tool/icon/make_icons.py. -->
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient android:angle="270" android:startColor="{TOP}" android:endColor="{BOTTOM}"/>
</shape>
""",
    )
    write(ROOT / "tool/icon/icon.svg", svg(0))
    with tempfile.TemporaryDirectory() as folder:
        for name, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
            png(folder, RES / f"mipmap-{name}/ic_launcher.png", size, corner=14)
        contents = json.loads((IOS / "Contents.json").read_text())
        for image in contents["images"]:
            size = float(image["size"].split("x")[0]) * int(image["scale"][0])
            png(folder, IOS / image["filename"], round(size), opaque=True)
        for language in ("en-US", "bg"):
            png(folder, ROOT / f"fastlane/metadata/android/{language}/images/icon.png", 512)
        readme = Path(folder) / "readme.png"
        png(folder, readme, 256, corner=14)
        (ROOT / "docs/images").mkdir(parents=True, exist_ok=True)
        subprocess.run(["convert", str(readme), "-define", "webp:lossless=true", str(ROOT / "docs/images/icon.webp")], check=True)


if __name__ == "__main__":
    main()
