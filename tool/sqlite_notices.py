#!/usr/bin/env python3
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

"""Вади бележките за чуждите части от sqlite3mc_amalgamation.c.

Текстовете са точно както стоят в .c файла, само без знаците за коментар.
Пуска се при всяка нова версия и пише assets/licenses/sqlite3mc_parts.txt.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "third_party/sqlite3mc/sqlite3mc_amalgamation.c"
TARGET = ROOT / "assets/licenses/sqlite3mc_parts.txt"

# Какво е, първи и последен ред на бележката (като част от реда).
PARTS = [
    ("SHA-2", "Copyright (C) 2005, 2007 Olivier Gay", "SUCH DAMAGE."),
    ("AES with vector permutations, from Botan", "The code is a C port of Botan's", "WARRANTIES ARE DISCLAIMED."),
    ("AES, from BearSSL", "Copyright (c) 2016 Thomas Pornin", " * SOFTWARE."),
    ("Argon2", " * Copyright 2015", "https://www.apache.org/licenses/LICENSE-2.0"),
    # Първите два реда от бележката са над този.
    ("miniz", "Copyright 2016 Martin Raiber", " * THE SOFTWARE."),
    ("MD5", "This software was written by Alexander Peslyak", '(This is a heavily cut-down "BSD license".)'),
    ("PBKDF2", "Written in 2015 by Joseph Birr-Pixton", "publicdomain/zero/1.0/"),
    ("AEGIS", "(c) 2023-2024 Frank Denis", "SPDX-License-Identifier: MIT"),
]


def clean(line):
    line = line.rstrip()
    text = line.lstrip()
    for mark in ("/**", "**", "/*", "*"):
        if text.startswith(mark):
            return text[len(mark):].removeprefix(" ")
    return line


def main():
    lines = SOURCE.read_text(encoding="utf-8", errors="replace").split("\n")
    parts = [
        "Parts of SQLite3 Multiple Ciphers come from other projects. Their notices, as they\n"
        "stand in the source file:"
    ]
    for title, first, last in PARTS:
        start = next(i for i, line in enumerate(lines) if first in line)
        while clean(lines[start - 1]).startswith("Copyright"):
            start -= 1
        end = next(i for i in range(start, start + 60) if last in lines[i])
        body = "\n".join(clean(line) for line in lines[start : end + 1])
        parts.append(f"{title}\n\n{body}")
    TARGET.write_text("\n\n----------------------------------------\n\n".join(parts) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
