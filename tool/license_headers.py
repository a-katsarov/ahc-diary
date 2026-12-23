#!/usr/bin/env python3
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.
"""Слага лицензното каре в началото на файловете с код.

Без аргументи го добавя, където липсва. С --check само изброява липсващите.
Може да се подадат папки или файлове; иначе минава целия проект.
"""
import os
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NOTICE = [
    "AHC Diary",
    "Copyright (C) 2026 The AHC Diary authors",
    "SPDX-License-Identifier: GPL-3.0-or-later",
    "This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.",
]
MARK = "SPDX-License-Identifier: GPL-3.0-or-later"
COMMENT = {".dart": "//", ".kt": "//", ".swift": "//", ".js": "//", ".py": "#", ".sh": "#"}
DEFAULT = ["lib", "test", "tool", "android/app/src", "ios/Runner", "ios/RunnerTests", "docs/mockup/tools"]


def generated(path):
    return (
        path.name.endswith((".g.dart", ".freezed.dart"))
        or path.name.startswith("app_localizations")
        or "generated" in path.parts
        or "third_party" in path.parts
    )


def files(targets):
    for target in targets:
        base = (ROOT / target).resolve()
        for path in [base] if base.is_file() else sorted(base.rglob("*")):
            if path.is_file() and path.suffix in COMMENT and not generated(path):
                yield path


def add(path, text):
    prefix = COMMENT[path.suffix]
    notice = "".join(f"{prefix} {line}\n" for line in NOTICE)
    first = ""
    if text.startswith("#!"):
        first, _, text = text.partition("\n")
        first += "\n"
    # Записва се наведнъж, за да не остане половин файл.
    handle, temporary = tempfile.mkstemp(dir=path.parent)
    with os.fdopen(handle, "w", encoding="utf-8") as out:
        out.write(first + notice + "\n" + text)
    os.chmod(temporary, path.stat().st_mode)
    os.replace(temporary, path)


def main():
    arguments = sys.argv[1:]
    check = "--check" in arguments
    targets = [a for a in arguments if a != "--check"] or DEFAULT
    missing = []
    for path in files(targets):
        text = path.read_text(encoding="utf-8")
        if MARK in text[:600]:
            continue
        missing.append(path)
        if not check:
            add(path, text)
    for path in missing:
        print(path.relative_to(ROOT))
    print(f"{'Без каре' if check else 'Добавено'}: {len(missing)}")
    return 1 if check and missing else 0


if __name__ == "__main__":
    sys.exit(main())
