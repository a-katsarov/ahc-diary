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
import math
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"

# Всички цветове са от брандинга. Фонът е плътен: върху по-светло синьо червената лента се слива.
BACKGROUND = "#0B3447"
PAGE, SPINE, RIBBON = "#FFFFFF", "#8CC3DC", "#CC3446"

# Поле 108 на 108, както е при Android; всичко е в средния кръг от 66.
# Празното около тефтера е еднакво: по 14 отляво, отдясно и отгоре и 13 отдолу, защото лентата леко се подава.
LEFT, RIGHT, TOP, BOTTOM = 32, 76, 32, 77
# Лентата се подава малко, като истинска текстилна отметка. Вълната ѝ започва над видимия край.
RIBBON_TOP, WAVE_TOP, NOTCH = 29, 23.9, 8.1


def number(value):
    text = f"{value:.2f}".rstrip("0").rstrip(".")
    return "0" if text == "-0" else text


def point(x, y):
    return f"{number(x)},{number(y)}"


def curve(points):
    """Гладка крива през точките, от първата нататък."""
    out = ""
    for i in range(len(points) - 1):
        a, b = points[max(i - 1, 0)], points[i]
        c, d = points[i + 1], points[min(i + 2, len(points) - 1)]
        first = (b[0] + (c[0] - a[0]) / 6, b[1] + (c[1] - a[1]) / 6)
        second = (c[0] - (d[0] - b[0]) / 6, c[1] - (d[1] - b[1]) / 6)
        out += "C" + " ".join(point(*q) for q in (first, second, c))
    return out


def shapes(axis, wave, half, gap, tail, left_corner, right_corner, spine=0):
    """Листът, гърбът и лентата.

    axis и wave са средата и размахът на вълната, half е половината ширина на лентата,
    а gap е отстъпът около нея: истинско отместване на контура, с еднаква ширина и остри върхове.
    """
    end = tail - 6.1  # Оттук надолу лентата е права.

    def middle(y):
        return axis - wave * math.sin(1.5 * math.pi * min(max((y - WAVE_TOP) / (end - WAVE_TOP), 0), 1))

    def edge(side, away=0):
        points = []
        for i in range(49):
            y = RIBBON_TOP + (end - RIBBON_TOP) * i / 48
            slope = (middle(y + 0.05) - middle(y - 0.05)) / 0.1
            length = math.hypot(1, slope)
            points.append((middle(y) + side * (half + away / length), y - side * away * slope / length))
        return points

    def below_top(points):
        """Частта от отстъпа, която е върху листа."""
        i = next(i for i in range(48) if points[i][1] <= TOP < points[i + 1][1])
        (x1, y1), (x2, y2) = points[i], points[i + 1]
        rest = points[i + 1 :]
        start = (x1 + (TOP - y1) / (y2 - y1) * (x2 - x1), TOP)
        return [start] + [rest[round(j * (len(rest) - 1) / 12)] for j in range(1, 13)]

    x, notch = middle(end), tail - NOTCH
    left, right = edge(-1)[::4], edge(1)[::4]
    ribbon = (
        f"M{point(*left[0])}L{point(*right[0])}{curve(right)}"
        f"L{point(x + half, tail)}L{point(x, notch)}L{point(x - half, tail)}L{point(*left[-1])}{curve(left[::-1])}Z"
    )

    left, right = below_top(edge(-1, gap)), below_top(edge(1, gap))
    gap_notch = notch + gap * math.hypot(half, NOTCH) / half
    gap_tail = gap_notch + NOTCH / half * (half + gap)
    small, large = number(left_corner), number(right_corner)
    left_side = (
        f"L{point(LEFT + left_corner, BOTTOM)}A{small},{small} 0 0 1 {point(LEFT, BOTTOM - left_corner)}"
        f"L{point(LEFT, TOP + left_corner)}A{small},{small} 0 0 1 {point(LEFT + left_corner, TOP)}Z"
    )
    page = (
        f"M{point(LEFT + left_corner, TOP)}L{point(*left[0])}{curve(left)}"
        f"L{point(x - half - gap, gap_tail)}L{point(x, gap_notch)}L{point(x + half + gap, gap_tail)}"
        f"L{point(*right[-1])}{curve(right[::-1])}"
        f"L{point(RIGHT - right_corner, TOP)}A{large},{large} 0 0 1 {point(RIGHT, TOP + right_corner)}"
        f"L{point(RIGHT, BOTTOM - right_corner)}A{large},{large} 0 0 1 {point(RIGHT - right_corner, BOTTOM)}{left_side}"
    )
    back = f"M{point(LEFT + left_corner, TOP)}L{point(LEFT + spine, TOP)}L{point(LEFT + spine, BOTTOM)}{left_side}"
    return [(PAGE, page)] + ([(SPINE, back)] if spine else []) + [(RIBBON, ribbon)]


# Лентата нарочно е вдясно от средата на тефтера.
LARGE = shapes(axis=58, wave=2.9, half=6.32, gap=3.5, tail=61.8, left_corner=2.7, right_corner=8.1, spine=6.3)
# Опростеният рисунък за малки размери: по-широка и по-права лента, без гръб.
SMALL = shapes(axis=58, wave=1.36, half=7.2, gap=3.9, tail=60.9, left_corner=2.7, right_corner=8.1)

# Известието: 60 на 60 от полето, върху 24 dp.
NOTE_X, NOTE_Y, NOTE_SIDE = 24, 23, 60


def svg(corner, size=72):
    """Видимата част от полето: 72 от 18-ата точка. До 40 px е опростеният рисунък."""
    paths = "\n".join(f'  <path d="{d}" fill="{color}"/>' for color, d in (SMALL if size <= 40 else LARGE))
    return f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="18 18 72 72">
  <rect x="18" y="18" width="72" height="72" rx="{corner}" fill="{BACKGROUND}"/>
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
    <solid android:color="{BACKGROUND}"/>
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
