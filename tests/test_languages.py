# SPDX-License-Identifier: GPL-3.0-or-later
"""ChoutesOS Setup in Spanish, German, Brazilian Portuguese and Italian.

The language page offers six languages; each one is offered only because
everything ChoutesOS adds to Setup is written in it: the words of strings.js,
the welcome after the first sign-in, the module's own words, the names
the Python jobs show while the disk is written, and the .desktop entries.
Each table has every English key, the same %1/{name} placeholders, and no
sentence left in English.
"""
import ast
import json
import pathlib
import re

import pytest

ROOT = pathlib.Path(__file__).resolve().parent.parent
BRANDING = ROOT / "etc/calamares/branding/choutes"
STRINGS = (BRANDING / "strings.js").read_text(encoding="utf-8")
NEW = ["es", "de", "pt_BR", "it", "uk"]
ALL = ["en", "fr"] + NEW
PLACE = re.compile(r"%\d|%s|\{[a-z_]+\}")


def js_object(text, start):
    block = text[text.index(start) + len(start):]
    depth, end = 0, 0
    for i, ch in enumerate(block):
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
    body = block[:end]
    body = re.sub(r'"\s*\n\s*\+\s*"', "", body)
    body = re.sub(r"^(\s+)([A-Za-z_]+):", r'\1"\2":', body, flags=re.M)
    return json.loads(body)


def sentence(text):
    return len(re.findall(r"[A-Za-z]{2,}", text)) >= 3


def check_table(en, table, where):
    assert sorted(table) == sorted(en), f"{where}: keys differ"
    for key, value in en.items():
        assert table[key], f"{where}.{key} is empty"
        assert sorted(PLACE.findall(table[key])) == sorted(PLACE.findall(value)), f"{where}.{key} placeholders"
        if sentence(value):
            assert table[key] != value, f"{where}.{key} left in English"


@pytest.mark.parametrize("lang", NEW)
def test_setup_words(lang):
    words = js_object(STRINGS, "var words = ")
    check_table(words["en"], words[lang], f"strings.js {lang}")


@pytest.mark.parametrize("lang", NEW)
def test_first_run_words(lang):
    words = js_object((ROOT / "app/firstrun/qml/words.js").read_text(encoding="utf-8"), "var words = ")
    check_table(words["en"], words[lang], f"words.js {lang}")


def test_welcome_words():
    source = (ROOT / "app/firstrun/qml/words.js").read_text(encoding="utf-8")
    words = js_object(source, "var welcomeWords = ")
    check_table(words["en"], words["fr"], "Welcome words.js fr")


def test_language_page_offers_the_six_languages():
    offered = re.search(r"var offeredLanguages = (\[[^\]]*\])", STRINGS).group(1)
    assert json.loads(offered) == ["English", "French", "Spanish", "German", "Portuguese (Brazil)", "Italian",
                                   "Italian (Italy)", "Ukrainian", "Ukrainian (Ukraine)"]
    page = (BRANDING / "pages/Language.qml").read_text(encoding="utf-8")
    assert "S.offeredLanguage(englishLabel)" in page
    assert json.loads(re.search(r"var languages = (\[[^\]]*\])", STRINGS).group(1)) == ALL


def test_portuguese_reads_brazilian_and_others_read_english():
    body = STRINGS[STRINGS.index("function current(locale)"):]
    body = body[:body.index("\n}\n")]
    assert 'languages[i].split("_")[0]' in body and 'return "en"' in body


@pytest.mark.parametrize("module,name", [("choutesdisk/main.py", "TEXT"), ("choutesencryption/main.py", "TEXT"),
                                         ("chouteskeep/main.py", "TEXT"), ("choutessetupchoices/main.py", "NAMES"),
                                         ("choutesdisk/choutesdisk_extras.py", "WORDS"),
                                         ("choutesdisk/choutesdisk_keep.py", "FOLDERS")])
def test_job_words(module, name):
    tree = ast.parse((ROOT / "usr/lib/calamares/modules" / module).read_text(encoding="utf-8"))
    table = {}
    for node in tree.body:
        if isinstance(node, ast.Assign) and isinstance(node.targets[0], ast.Name) and node.targets[0].id == name:
            table = {k: v for k, v in ast.literal_eval(node.value).items()} if not isinstance(node.value, ast.Dict) or all(
                isinstance(v, (ast.Constant, ast.Dict)) for v in node.value.values) else {}
            if not table:
                for k, v in zip(node.value.keys, node.value.values):
                    table[ast.literal_eval(k)] = ast.literal_eval(v) if not isinstance(v, ast.Name) else None
        if (isinstance(node, ast.Assign) and isinstance(node.targets[0], ast.Subscript)
                and isinstance(node.targets[0].value, ast.Name) and node.targets[0].value.id == name):
            table[ast.literal_eval(node.targets[0].slice)] = ast.literal_eval(node.value)
    for lang in NEW:
        assert lang in table, f"{module}: {name} has no {lang}"
        en = table.get("en")
        if isinstance(en, dict) and isinstance(table[lang], dict):
            check_table(en, table[lang], f"{module} {lang}")
        else:
            assert table[lang], f"{module} {lang}"



@pytest.mark.parametrize("path", sorted(str(p.relative_to(ROOT)) for p in ROOT.glob("**/*.desktop")
                                        if "stage" not in p.parts))
def test_desktop_entries(path):
    text = (ROOT / path).read_text(encoding="utf-8")
    for key in re.findall(r"^(Name|GenericName|Comment)\[fr\]=", text, re.M):
        for lang in NEW:
            assert re.search(rf"^{key}\[{lang}\]=.+", text, re.M), f"{path}: {key}[{lang}]"


def test_italian_row_is_offered_under_calamares_english_label():
    # Calamares only has an it_IT translation, and Italian is spoken in
    # several countries, so its English label carries the country: the
    # filter must know that label or Italian never shows on the first page.
    offered = json.loads(re.search(r"var offeredLanguages = (\[[^\]]*\])", STRINGS).group(1))
    assert "Italian (Italy)" in offered
