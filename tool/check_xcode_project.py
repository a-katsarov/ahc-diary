#!/usr/bin/env python3
# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

"""Проверява ios/Runner.xcodeproj без Mac: чете файла докрай, следи всяка
препратка да има обект, всеки файл да е на диска и разширенията да се вграждат
преди Thin Binary. Не замества сглобката в Xcode."""
import plistlib
import re
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parent.parent / "ios"
TOKEN = re.compile(r'\s+|/\*.*?\*/|//[^\n]*|"(?:[^"\\]|\\.)*"|[\w./$]+|[{}()=;,]', re.S)
ID = re.compile(r"^[0-9A-F]{24}$")


def parse(text):
    tokens, at = [], 0
    while at < len(text):
        match = TOKEN.match(text, at)
        if not match:
            sys.exit(f"неразпознат знак на ред {text[:at].count(chr(10)) + 1}")
        token = match[0]
        if not (token.isspace() or token.startswith(("/*", "//"))):
            tokens.append(token)
        at = match.end()
    tokens.reverse()

    def take(expected):
        token = tokens.pop()
        if token != expected:
            sys.exit(f"очаквано {expected}, има {token}")

    def value():
        token = tokens.pop()
        if token == "{":
            result = {}
            while tokens[-1] != "}":
                key = tokens.pop().strip('"')
                if key in result:
                    sys.exit(f"повторен ключ {key}")
                take("=")
                result[key] = value()
                take(";")
            tokens.pop()
            return result
        if token == "(":
            result = []
            while tokens[-1] != ")":
                result.append(value())
                if tokens[-1] != ")":
                    take(",")
            tokens.pop()
            return result
        if token in "})=;,":
            sys.exit(f"неочаквано {token}")
        return token.strip('"')

    root = value()
    if tokens:
        sys.exit("има текст след края")
    return root


def references(value):
    if isinstance(value, dict):
        for item in value.values():
            yield from references(item)
    elif isinstance(value, list):
        for item in value:
            yield from references(item)
    elif ID.match(value):
        yield value


def main():
    project = parse((IOS / "Runner.xcodeproj/project.pbxproj").read_text(encoding="utf8"))
    objects, errors, used = project["objects"], [], {project["rootObject"]}
    for name, item in objects.items():
        for reference in references(item):
            used.add(reference)
            if reference not in objects:
                errors.append(f"{name} сочи към липсващ {reference}")
    errors += [f"никой не ползва {name}" for name in objects if name not in used]

    paths, seen = {}, []

    def walk(group, folder):
        for child in objects[group]["children"]:
            item = objects[child]
            seen.append(child)
            path = folder / item["path"] if "path" in item else folder
            if "children" in item:
                walk(child, path)
            elif item["sourceTree"] == "<group>":
                paths[child] = path
                generated = "ephemeral" in path.parts or path.name == "Generated.xcconfig"
                if not generated and not path.exists():
                    errors.append(f"няма файл {path.relative_to(IOS)}")

    root = objects[project["rootObject"]]
    walk(root["mainGroup"], IOS)
    errors += [f"{c} е в две групи" for c in set(seen) if seen.count(c) > 1]

    for target in (objects[t] for t in root["targets"]):
        name = target["name"]
        phases = [objects[p] for p in target["buildPhases"]]
        order = [p.get("name", p["isa"]) for p in phases]
        embed = "Embed Foundation Extensions"
        if embed in order and order.index(embed) > order.index("Thin Binary"):
            errors.append(f"{embed} трябва да е преди Thin Binary")
        for phase in phases:
            for file in phase["files"]:
                reference = objects[file].get("fileRef")
                if reference and reference not in seen:
                    errors.append(f"{name}: {reference} не е в група")
        for reference in objects[target["buildConfigurationList"]]["buildConfigurations"]:
            settings = objects[reference]["buildSettings"]
            for key in ("INFOPLIST_FILE", "CODE_SIGN_ENTITLEMENTS"):
                if key not in settings:
                    continue
                file = IOS / settings[key]
                if file.exists():
                    plistlib.loads(file.read_bytes())
                else:
                    errors.append(f"{name}: няма {settings[key]}")
        sources = [
            paths[objects[f]["fileRef"]].name
            for p in phases
            if p["isa"] == "PBXSourcesBuildPhase"
            for f in p["files"]
        ]
        print(f"{name}: {', '.join(sources)}")

    ids = {
        c["buildSettings"].get("PRODUCT_BUNDLE_IDENTIFIER")
        for c in objects.values()
        if c["isa"] == "XCBuildConfiguration"
    } - {None}
    app = min(ids, key=len)
    errors += [f"{i} не започва с {app}." for i in ids - {app} if not i.startswith(app + ".")]
    groups = {
        tuple(plistlib.loads(f.read_bytes())["com.apple.security.application-groups"])
        for f in IOS.glob("*/*.entitlements")
    }
    store = (IOS / "QuickRecordWidget/QuickRecordStore.swift").read_text(encoding="utf8")
    if len(groups) != 1 or f'"{next(iter(groups))[0]}"' not in store:
        errors.append("App Group не е една и съща навсякъде")
    # Всеки target, който ползва UserDefaults, казва защо.
    for folder in ("Runner", "QuickRecordWidget"):
        file = IOS / folder / "PrivacyInfo.xcprivacy"
        if not file.exists() or file not in paths.values():
            errors.append(f"{folder}: няма PrivacyInfo.xcprivacy в проекта")
            continue
        reasons = {
            t["NSPrivacyAccessedAPIType"].removeprefix("NSPrivacyAccessedAPICategory"):
                t["NSPrivacyAccessedAPITypeReasons"]
            for t in plistlib.loads(file.read_bytes())["NSPrivacyAccessedAPITypes"]
        }
        print(f"{folder}: причини {reasons}")
        if "1C8F.1" not in reasons.get("UserDefaults", []):
            errors.append(f"{folder}: липсва причина за UserDefaults")
    for error in errors:
        print("ГРЕШКА:", error)
    print(f"обекти: {len(objects)}, грешки: {len(errors)}")
    sys.exit(bool(errors))


main()
