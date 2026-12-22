#!/usr/bin/env python3
"""Builds locales/<lang>.json from the Unicode CLDR emoji annotations.

Each output file maps a character from data/emojis.txt or data/math.txt to a
list: first the character's CLDR name in that language (original casing, shown
in the launcher), then its lowercase CLDR search keywords. The launcher loads only the file for
the language selected in its settings.

Annotations come from https://github.com/unicode-org/cldr-json, licensed under
the Unicode License v3 (see locales/LICENSE-CLDR.txt).

Usage: python3 scripts/generate_locales.py [--cldr-dir DIR]
  --cldr-dir  read <lang>.annotations.json / <lang>.annotationsDerived.json
              from DIR instead of downloading them.
"""

from __future__ import annotations

import argparse
import json
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
OUTPUT = ROOT / "locales"

CLDR_VERSION = "49.0.0"
CLDR_URL = (
    "https://raw.githubusercontent.com/unicode-org/cldr-json/{version}/cldr-json/"
    "cldr-{package}-full/{kind}/{lang}/annotations.json"
)

# Output file name -> CLDR locale id. Keep in sync with EmojiLauncherSettings.qml
# and supportedLanguages in EmojiLauncher.qml.
LANGUAGES = {
    "nl": "nl",
    "de": "de",
    "fr": "fr",
    "es": "es",
    "pt": "pt",
    "it": "it",
    "pl": "pl",
    "ru": "ru",
    "tr": "tr",
    "ja": "ja",
    "ko": "ko",
    "zh": "zh",
    "zh-Hant": "zh-Hant",
}

VARIATION_SELECTOR = "\ufe0f"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--cldr-dir", type=Path)
    args = parser.parse_args()

    characters = read_characters(DATA / "emojis.txt") + read_characters(DATA / "math.txt")
    OUTPUT.mkdir(exist_ok=True)

    for name, cldr_id in LANGUAGES.items():
        annotations = load_annotations(cldr_id, args.cldr_dir)
        result = {}
        for character in characters:
            keywords = keywords_for(annotations.get(normalize(character)))
            if keywords:
                result[character] = keywords
        path = OUTPUT / f"{name}.json"
        path.write_text(json.dumps(result, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
        print(f"{path.relative_to(ROOT)}: {len(result)} characters")


def read_characters(path: Path) -> list[str]:
    characters = []
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        symbol = line.split(" ", 1)[0]
        if symbol and ".." not in symbol and symbol not in characters:
            characters.append(symbol)
    return characters


def normalize(character: str) -> str:
    # CLDR keys mostly omit U+FE0F, the catalog sometimes includes it.
    return character.replace(VARIATION_SELECTOR, "")


def load_annotations(cldr_id: str, cldr_dir: Path | None) -> dict:
    merged = {}
    # Derived annotations (skin tones, flags, sequences) first, so base entries win.
    for kind, package in (("annotationsDerived", "annotations-derived"), ("annotations", "annotations")):
        if cldr_dir:
            document = json.loads((cldr_dir / f"{cldr_id}.{kind}.json").read_text(encoding="utf-8"))
        else:
            url = CLDR_URL.format(version=CLDR_VERSION, package=package, kind=kind, lang=cldr_id)
            with urllib.request.urlopen(url, timeout=60) as response:
                document = json.load(response)
        for key, value in document[kind]["annotations"].items():
            merged[normalize(key)] = value
    return merged


def keywords_for(annotation: dict | None) -> list[str]:
    if not annotation or not annotation.get("tts"):
        return []
    name = annotation["tts"][0].strip()
    seen = {name.lower()}
    keywords = [name]
    for keyword in annotation.get("default", []):
        lowered = keyword.strip().lower()
        if lowered and lowered not in seen:
            seen.add(lowered)
            keywords.append(lowered)
    return keywords


if __name__ == "__main__":
    main()
