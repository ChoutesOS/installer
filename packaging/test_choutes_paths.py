# SPDX-License-Identifier: GPL-3.0-or-later
"""Tests for packaging/choutes_paths.py and for the paths list it reads."""
import importlib.util
import os
import pathlib
import re
import shutil
import stat
import subprocess
import sys

import pytest

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
spec = importlib.util.spec_from_file_location("choutes_paths", HERE / "choutes_paths.py")
rp = importlib.util.module_from_spec(spec)
sys.modules["choutes_paths"] = rp
spec.loader.exec_module(rp)

PKGBUILD = """\
pkgbase=demo
pkgname=('one' 'two')

package_one() {
  depends=('calamares>=3.3.14' 'choutes-ui'
           'kdialog')
  _ship one
}

package_two() {
  _ship two
}
"""

VARS = {"QMLDIR": "usr/lib/qt6/qml"}


def write(path, text="x", mode=0o644):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)
    path.chmod(mode)
    return path


def repo(tmp_path, paths_text):
    write(tmp_path / "packaging/PKGBUILD", PKGBUILD)
    write(tmp_path / "packaging/choutes-paths", paths_text)
    return tmp_path


def make_plan(root, strict=False):
    return rp.plan(root, strict=strict, variables=VARS)


# --------------------------------------------------------------- parsing

def test_parse_skips_comments_and_blank_lines():
    entries = rp.parse("# a comment\n\none  usr/bin/a   # trailing\n", VARS)
    assert [(e.package, e.source, e.dest, e.optional) for e in entries] == [
        ("one", "usr/bin/a", "usr/bin/a", False)]


def test_parse_optional_marker_and_build_tree_source():
    (entry,) = rp.parse("one ?stage/usr/bin/choutes-setup\n", VARS)
    assert entry.optional
    assert entry.source == "stage/usr/bin/choutes-setup"
    assert entry.dest == "usr/bin/choutes-setup"
    assert entry.from_build


def test_parse_destination_and_variable():
    (entry,) = rp.parse("two qml/org/choutes/setup ${QMLDIR}/org/choutes/setup\n", VARS)
    assert entry.dest == "usr/lib/qt6/qml/org/choutes/setup"


@pytest.mark.parametrize("line", [
    "one",
    "one a b c",
    "one /etc/passwd",
    "one etc/../../x",
    "one etc/x /usr/x",
    "one etc/x usr/${NOPE}/x",
    "one etc/x .",
    "one etc/./x",
    "one ?",
])
def test_parse_rejects_bad_lines_with_their_number(line):
    with pytest.raises(rp.PathsError, match="line 2"):
        rp.parse("# header\n" + line + "\n", VARS)


def test_read_pkgbuild_lists_packages_and_depends():
    packages = rp.read_pkgbuild(PKGBUILD)
    assert list(packages) == ["one", "two"]
    assert packages["one"] == {"calamares", "choutes-ui", "kdialog"}
    assert packages["two"] == set()


# --------------------------------------------------------------- planning

def test_missing_required_source_is_an_error(tmp_path):
    root = repo(tmp_path, "one usr/bin/gone\n")
    result = make_plan(root)
    assert any("usr/bin/gone" in e and "missing" in e for e in result.errors)


def test_missing_optional_source_is_only_a_note(tmp_path):
    root = repo(tmp_path, "one ?usr/libexec/later\n")
    result = make_plan(root)
    assert result.errors == []
    assert any("usr/libexec/later" in n for n in result.notes)
    assert result.copies == []


def test_strict_turns_a_missing_optional_source_into_an_error(tmp_path):
    root = repo(tmp_path, "one ?usr/libexec/later\n")
    assert any("usr/libexec/later" in e for e in make_plan(root, strict=True).errors)


def test_unknown_package_is_an_error(tmp_path):
    root = repo(tmp_path, "three etc/x\n")
    write(root / "etc/x")
    assert any("three" in e for e in make_plan(root).errors)


def test_folder_source_takes_every_file_but_bytecode(tmp_path):
    root = repo(tmp_path, "one usr/lib/calamares/modules/job\n")
    write(root / "usr/lib/calamares/modules/job/main.py")
    write(root / "usr/lib/calamares/modules/job/module.desc")
    write(root / "usr/lib/calamares/modules/job/__pycache__/main.cpython-313.pyc")
    write(root / "usr/lib/calamares/modules/job/stray.pyc")
    result = make_plan(root)
    assert result.errors == []
    assert sorted(dest for _, dest, _ in result.copies) == [
        "usr/lib/calamares/modules/job/main.py",
        "usr/lib/calamares/modules/job/module.desc",
    ]


def test_file_left_out_of_the_list_is_an_error(tmp_path):
    root = repo(tmp_path, "one etc/listed\n")
    write(root / "etc/listed")
    write(root / "usr/libexec/forgotten", mode=0o755)
    errors = make_plan(root).errors
    assert any("usr/libexec/forgotten" in e and "choutes-paths" in e for e in errors)


def test_sources_and_tests_outside_the_shipped_folders_are_ignored(tmp_path):
    root = repo(tmp_path, "one etc/listed\n")
    write(root / "etc/listed")
    write(root / "app/setup/main.cpp")
    write(root / "tests/test_x.py")
    write(root / "README.md")
    assert make_plan(root).errors == []


def test_build_tree_file_left_out_is_an_error(tmp_path):
    root = repo(tmp_path, "one ?stage/usr/bin/choutes-setup\n")
    write(root / "stage/usr/bin/choutes-setup", mode=0o755)
    write(root / "stage/usr/share/choutes/extra.qm")
    errors = make_plan(root).errors
    assert any("stage/usr/share/choutes/extra.qm" in e for e in errors)


def test_build_tree_file_is_shipped_under_its_installed_path(tmp_path):
    root = repo(tmp_path, "one ?stage/usr/bin/choutes-setup\n")
    write(root / "stage/usr/bin/choutes-setup", mode=0o755)
    result = make_plan(root)
    assert result.errors == []
    assert [(dest, pkg) for _, dest, pkg in result.copies] == [("usr/bin/choutes-setup", "one")]


def test_two_entries_on_the_same_destination_are_an_error(tmp_path):
    root = repo(tmp_path, "one etc/a usr/share/x\ntwo etc/b usr/share/x\n")
    write(root / "etc/a")
    write(root / "etc/b")
    assert any("usr/share/x" in e and "twice" in e for e in make_plan(root).errors)


def test_program_without_exec_bit_is_an_error(tmp_path):
    root = repo(tmp_path, "one usr/libexec/choutes-thing\none usr/bin/choutes-tool\n")
    write(root / "usr/libexec/choutes-thing", mode=0o644)
    write(root / "usr/bin/choutes-tool", mode=0o644)
    errors = make_plan(root).errors
    assert any("usr/libexec/choutes-thing" in e and "executable" in e for e in errors)
    assert any("usr/bin/choutes-tool" in e and "executable" in e for e in errors)


# --------------------------------------------------------------- installing

def test_install_copies_with_modes_and_symlinks(tmp_path):
    root = repo(tmp_path, "one usr/libexec/choutes-thing\ntwo qml/org/choutes/setup ${QMLDIR}/org/choutes/setup\n")
    write(root / "usr/libexec/choutes-thing", "#!/bin/sh\n", mode=0o755)
    write(root / "qml/org/choutes/setup/qmldir", "module org.choutes.setup\n")
    (root / "qml/org/choutes/setup/Alias.qml").symlink_to("qmldir")
    result = make_plan(root)
    assert result.errors == []
    rp.install(result, "one", tmp_path / "pkg-one")
    rp.install(result, "two", tmp_path / "pkg-two")
    assert not (tmp_path / "pkg-one/usr/lib").exists(), "one got a file of two"
    prog = tmp_path / "pkg-one/usr/libexec/choutes-thing"
    assert prog.read_text() == "#!/bin/sh\n"
    assert prog.stat().st_mode & stat.S_IXUSR
    qml = tmp_path / "pkg-two/usr/lib/qt6/qml/org/choutes/setup"
    assert (qml / "qmldir").read_text() == "module org.choutes.setup\n"
    assert os.readlink(qml / "Alias.qml") == "qmldir"


def test_install_refuses_to_write_through_a_symlinked_folder(tmp_path):
    # A folder symlink listed first, then used as the prefix of another
    # destination, would take the copy right out of the package.
    outside = tmp_path / "outside"
    outside.mkdir()
    root = repo(tmp_path / "repo",
                "one usr/share/choutes/setup\n"
                "one usr/share/choutes/other  usr/share/choutes/setup/sub\n")
    (root / "usr/share/choutes").mkdir(parents=True)
    (root / "usr/share/choutes/setup").symlink_to(outside, target_is_directory=True)
    write(root / "usr/share/choutes/other/f.txt")
    result = make_plan(root)
    assert result.errors == []
    with pytest.raises(rp.PathsError, match="outside"):
        rp.install(result, "one", tmp_path / "pkg")
    assert not (outside / "sub").exists()


def test_main_install_fails_and_writes_nothing_on_errors(tmp_path, capsys):
    root = repo(tmp_path, "one etc/listed\n")
    write(root / "etc/listed")
    write(root / "etc/forgotten")
    assert rp.main(["install", "one", "--dest", str(tmp_path / "pkg"), "--root", str(root)], env=VARS) == 1
    assert not (tmp_path / "pkg").exists()
    assert "etc/forgotten" in capsys.readouterr().err


def test_main_strict_comes_from_the_environment(tmp_path):
    root = repo(tmp_path, "one ?etc/later\n")
    assert rp.main(["check", "--root", str(root)], env=VARS) == 0
    assert rp.main(["check", "--root", str(root)], env={**VARS, "CHOUTES_PATHS_STRICT": "1"}) == 1


# --------------------------------------------------------------- package contents

def test_compare_package_contents():
    expected = {"usr/bin/choutes-install", "etc/calamares/settings.conf"}
    actual = {"usr/bin/choutes-install", ".PKGINFO", ".BUILDINFO", ".MTREE",
              "usr/share/licenses/one/LICENSE", "usr/lib/extra"}
    missing, extra = rp.compare_package("one", expected, actual)
    assert missing == ["etc/calamares/settings.conf"]
    assert extra == ["usr/lib/extra"]


# --------------------------------------------------------------- the real lists

# Every path the installer design names, with the package that ships it.
SPEC_PATHS = {
    "etc/calamares": "choutes-installer",
    "etc/xdg/plasma-nm": "choutes-installer",
    "etc/xdg/kscreenlockerrc": "choutes-installer",
    "etc/xdg/powerdevilrc": "choutes-installer",
    "usr/bin/choutes-install": "choutes-installer",
    "usr/bin/choutes-setup": "choutes-installer",
    "usr/libexec/choutes-preflight": "choutes-installer",
    "usr/libexec/choutes-install-logs": "choutes-installer",
    "usr/libexec/choutes-efi-entry": "choutes-installer",
    "usr/libexec/fixconkeys-part1": "choutes-installer",
    "usr/libexec/fixconkeys-part2": "choutes-installer",
    "usr/libexec/choutes-setup-session": "choutes-installer",
    "usr/libexec/choutes-setup-run": "choutes-installer",
    "usr/libexec/choutes-calamares": "choutes-installer",
    "usr/libexec/choutes-restart": "choutes-installer",
    "usr/lib/calamares/modules/choutesencryption": "choutes-installer",
    "usr/lib/calamares/modules/choutessetupchoices": "choutes-installer",
    "usr/lib/calamares/modules/chouteslanguage": "choutes-installer",
    "usr/lib/systemd/system/choutes-live-remove-usb.service": "choutes-installer",
    "usr/lib/tmpfiles.d/choutes-setup.conf": "choutes-installer",
    "usr/share/applications/choutes-install.desktop": "choutes-installer",
    "usr/share/wayland-sessions/choutes-setup.desktop": "choutes-installer",
    "usr/libexec/choutes-live-session": "choutes-installer",
    "usr/lib/systemd/system/choutes-live-session.service": "choutes-installer",
    "usr/share/choutes/setup": "choutes-installer",
    "usr/lib/qt6/qml/org/choutes/setup": "choutes-setup-qml",
    "usr/bin/choutes-first-run": "choutes-first-run",
    "etc/xdg/autostart/choutes-first-run.desktop": "choutes-first-run",
    "usr/share/applications/choutes-first-run.desktop": "choutes-first-run",
}


@pytest.fixture(scope="module")
def real():
    control = rp.read_pkgbuild((REPO / "packaging/PKGBUILD").read_text())
    entries = rp.parse((REPO / "packaging/choutes-paths").read_text(), VARS)
    return control, entries


def test_real_packages(real):
    control, entries = real
    assert list(control) == ["choutes-installer", "choutes-setup-qml", "choutes-first-run"]
    assert {e.package for e in entries} == set(control)


def test_every_spec_path_is_listed_in_its_package(real):
    _, entries = real
    listed = {e.dest: e.package for e in entries}
    for path, package in SPEC_PATHS.items():
        assert listed.get(path) == package, path


def test_real_tree_plans_without_errors():
    result = rp.plan(REPO, strict=False, variables=VARS)
    assert result.errors == []


def test_live_package_depends(real):
    control, _ = real
    deps = control["choutes-installer"]
    for name in ("calamares", "choutes-setup-qml", "choutes-ui", "kwin", "systemd"):
        assert name in deps, name


def test_first_run_depends(real):
    control, _ = real
    assert {"choutes-setup-qml", "qrencode", "accountsservice"} <= control["choutes-first-run"]


# Each QML module the app imports, and the package that carries it. The
# binary is one file in /usr/bin with its own QML inside, so nothing else
# warns when an import has no dependency behind it: the app would start,
# fail to load its window and exit 1, at the first sign-in of a new
# machine and nowhere else.
QML_IMPORT_PACKAGES = {
    "QtQuick": "qt6-declarative",
    "QtQuick.Window": "qt6-declarative",
    "QtQuick.Dialogs": "qt6-declarative",
    "org.choutes.setup": "choutes-setup-qml",
}


def test_the_first_run_resource_carries_every_file_of_its_qml_folder():
    """🚨 A QML file left out of the resource is green everywhere and dead
    in the binary.

    app/firstrun's window is built into the executable through
    qt_add_resources, while tests/ui/tst_firstrun.qml loads the page out
    of the SOURCE folder. So a new file that nobody added to FILES is
    found by every test and missing from the only place it is read at run
    time. Measured 2026-11-06: words.js was written, both suites stayed
    green at 272 and 48, and the built app answered
    "Script qrc:/choutes/firstrun/words.js unavailable", failed to load its
    window and exited 1 -- which on a real machine happens once, at the
    first sign-in, and nowhere a person would look.
    """
    cmakelists = (REPO / "app/firstrun/CMakeLists.txt").read_text()
    on_disk = sorted(p.name for p in (REPO / "app/firstrun/qml").iterdir()
                     if p.suffix in (".qml", ".js"))
    assert on_disk, "app/firstrun/qml is empty"
    missing = [name for name in on_disk if f"qml/{name}" not in cmakelists]
    assert missing == [], (
        "app/firstrun/CMakeLists.txt does not put these in the resource, so the "
        f"built app cannot read them: {', '.join(missing)}")


def test_first_run_depends_on_every_qml_module_it_imports(real):
    control, _ = real
    deps = control["choutes-first-run"]
    imports = set()
    for path in sorted((REPO / "app/firstrun/qml").glob("*.qml")):
        for line in path.read_text().splitlines():
            if not line.startswith("import "):
                continue
            what = line.split()[1]
            # import "words.js" as W is a file next to the page, not a
            # module, so no package carries it.
            if what.startswith('"'):
                continue
            imports.add(what)
    assert imports, "app/firstrun/qml holds no QML file to read imports from"
    for module in sorted(imports):
        package = QML_IMPORT_PACKAGES.get(module)
        assert package, (
            f"app/firstrun imports {module} and QML_IMPORT_PACKAGES in this file does "
            "not say which package carries it: add it there and to packaging/PKGBUILD")
        assert package in deps, f"app/firstrun imports {module}: choutes-first-run must depend on {package}"


def text_files_of(package, entries):
    """Every readable text file the package ships from the source tree."""
    for entry in entries:
        if entry.package != package or entry.from_build:
            continue
        source = REPO / entry.source
        files = [source] if source.is_file() else sorted(p for p in source.rglob("*") if p.is_file())
        for path in files:
            try:
                path.read_text()
            except (OSError, UnicodeDecodeError):
                continue
            yield path


def test_kdialog_is_a_dependency_exactly_while_a_live_file_calls_it(real):
    # The setup app replaces every kdialog box; once nothing on the live
    # image runs kdialog, the dependency goes, and not before. Shell
    # scripts and the Python job modules both count.
    control, entries = real
    users = [p.relative_to(REPO) for p in text_files_of("choutes-installer", entries)
             if re.search(r"^[^#]*\bkdialog\b", p.read_text(), re.M)]
    listed = "kdialog" in control["choutes-installer"]
    if users and not listed:
        raise AssertionError(f"these still call kdialog, put it back in depends: {users}")
    if listed and not users:
        raise AssertionError("nothing calls kdialog any more: drop it from depends in packaging/PKGBUILD")


# Group packages, never a dependency: they pull in a whole system.
ESSENTIAL = {"base", "base-devel"}


def test_no_bare_dependency_on_an_essential_package(real):
    control, _ = real
    for package, deps in control.items():
        assert not (deps & ESSENTIAL), (package, sorted(deps & ESSENTIAL))


def test_the_top_level_build_covers_both_apps():
    text = (REPO / "CMakeLists.txt").read_text()
    parts = re.search(r"set\(CHOUTES_PARTS([^)]*)\)", text).group(1).split()
    assert "app/setup" in parts and "app/firstrun" in parts


def test_every_package_is_filled_through_the_list():
    # each package function hands its files to choutes_paths.py, so the
    # list is the only place that decides who ships what
    text = (REPO / "packaging/PKGBUILD").read_text()
    assert re.search(r'python3 packaging/choutes_paths\.py install "\$1" --dest "\$\{pkgdir\}"', text)
    for package in rp.read_pkgbuild(text):
        body = re.search(r"^package_%s\(\) \{\n(.*?)^\}" % re.escape(package), text, re.S | re.M).group(1)
        assert re.search(r"^\s*_ship %s\s*$" % re.escape(package), body, re.M), package


# ----------------------------------------------------------------------
# The list and the build wiring: what runs, and what the list still owes.

def test_no_optional_marker_on_a_path_that_is_already_there(real):
    """"?" says "the part that brings it is not written yet".

    It only does something when the path is missing, so on a path that IS
    there it is a dead letter -- and worse than nothing: the day that file
    moves or is deleted, the "?" turns the error into a note and the build
    goes on with the file left out of the package. A path that exists must
    be named without the mark, so the list speaks when it goes away. This
    is the same rule as the if(EXISTS) around an add_test() that CMakeLists
    .txt documents: a guard that reads like care and behaves like silence.

    Sources under stage/ are exempt: whether they are there says
    whether a build has run in this tree, not what the repository holds.
    """
    _, entries = real
    stale = sorted(f"line {e.line}: {e.source}" for e in entries
                   if e.optional and not e.from_build
                   and ((REPO / e.source).exists() or (REPO / e.source).is_symlink()))
    assert not stale, ("these paths are written: drop the \"?\" so the build stops "
                       "if they ever go away -- " + "; ".join(stale))


def pytest_targets_of_the_build():
    """The paths CMakeLists.txt hands to pytest in add_test(NAME python)."""
    text = (REPO / "CMakeLists.txt").read_text()
    block = re.search(r"add_test\(NAME python\b(.*?)\)", text, re.S)
    assert block, "CMakeLists.txt has no add_test(NAME python ...)"
    words = block.group(1).split()
    assert "pytest" in words, "add_test(NAME python) does not run pytest"
    targets, skip_next = [], False
    for word in words[words.index("pytest") + 1:]:
        if word == "WORKING_DIRECTORY":
            break
        if skip_next:
            skip_next = False
            continue
        if word.startswith("-"):
            # these options take a value of their own, which is not a path
            skip_next = word in ("-p", "-k", "-m", "-o", "--rootdir", "--ignore")
            continue
        targets.append(word)
    assert targets, "add_test(NAME python) gives pytest no path to collect"
    return targets


def test_the_build_runs_every_python_test_of_the_repository():
    """A test the packaging never runs is a test that does not exist.

    The PKGBUILD runs the suite through ctest, and ctest runs what
    CMakeLists.txt registered: a hand-written list of folders. Such a list
    goes out of date in silence -- the launcher keeps collecting a new test
    file while the package build never touches it, and the only way to know
    is to compare. So compare: every test_*.py of this repository must sit
    under one of the paths the build hands to pytest.
    """
    targets = [pathlib.Path(t) for t in pytest_targets_of_the_build()]
    for target in targets:
        assert (REPO / target).exists(), f"CMakeLists.txt gives pytest {target}, which is not there"
    missed = []
    for path in sorted(REPO.rglob("test_*.py")):
        rel = path.relative_to(REPO)
        if ".git" in rel.parts:
            continue
        if not any(rel == t or t in rel.parents for t in targets):
            missed.append(str(rel))
    assert not missed, ("the package build never runs these: add them to "
                        "add_test(NAME python) in CMakeLists.txt -- " + ", ".join(missed))


def test_the_package_build_makes_ctest_fail_when_it_finds_no_test():
    """ctest prints "No tests were found!!!" and exits 0.

    The whole suite can stop being registered -- a renamed folder, a
    find_package that goes missing, BUILD_TESTING flipped -- and the
    package still builds green. Only CTEST_NO_TESTS_ACTION=error turns
    that into a failure, and only if check() exports it for ctest.
    """
    text = (REPO / "packaging/PKGBUILD").read_text()
    check = re.search(r"^check\(\) \{\n(.*?)^\}", text, re.S | re.M)
    assert check, "packaging/PKGBUILD has no check()"
    assert re.search(r"^\s*export CTEST_NO_TESTS_ACTION=error\s*$", check.group(1), re.M), (
        "check() in packaging/PKGBUILD must export CTEST_NO_TESTS_ACTION=error")


# The paths packaging/choutes-paths names with a "?" and that are not written
# yet. CHOUTES_PATHS_STRICT=1 turns each into an error, but nothing runs that
# gate on an ordinary build. Keeping the figure here puts it in front of
# whoever runs the suite, and makes it a ratchet: adding a "?" fails, and
# closing one fails until this number follows.
#
# A source under stage/ is a build output and never exists outside a package
# build, so for those the ratchet asks rp.producing_part() which written part
# of CHOUTES_PARTS installs it. That is readable with no build at all, and the
# day app/setup lands this test goes red by itself and demands the figure
# follow.
OWED = 9


def _is_owed(entry) -> bool:
    """Is this "?" entry really an unwritten part?

    For an ordinary source the file itself answers. For a source under
    stage/ the file CANNOT answer -- see the comment above OWED -- so
    the part that installs it answers instead.
    """
    if entry.from_build:
        return rp.producing_part(REPO, entry.source) is None
    return not ((REPO / entry.source).exists() or (REPO / entry.source).is_symlink())


def test_the_packaging_list_owes_exactly_what_it_says(real):
    _, entries = real
    owed = sorted(e.source for e in entries if e.optional and _is_owed(e))
    if len(owed) != OWED:
        way = "lower" if len(owed) < OWED else "raise"
        raise AssertionError(
            f"packaging/choutes-paths owes {len(owed)} paths, OWED says {OWED}: "
            f"{way} OWED in this file, and say so in CHANGELOG.md -- " + ", ".join(owed))


def test_a_question_mark_on_a_part_that_IS_written_is_refused(real):
    """A stale "?" hides the file's disappearance, and the file says so.

    packaging/choutes-paths' own header: a "?" on a path that is there "does
    nothing but hide its disappearance later". Nothing enforced that until
    2026-11-07, and one had gone stale -- ?stage/usr/bin/choutes-first-run,
    while app/firstrun installed it. Removing the marker is not enough: the
    next one would go unnoticed the same way.
    """
    _, entries = real
    stale = []
    for entry in entries:
        if not entry.optional:
            continue
        if entry.from_build:
            part = rp.producing_part(REPO, entry.source)
            if part is not None:
                stale.append(f"{entry.source} (line {entry.line}): {part} is "
                             f"written and installs it")
        elif (REPO / entry.source).exists() or (REPO / entry.source).is_symlink():
            stale.append(f"{entry.source} (line {entry.line}): the file is there")
    assert not stale, (
        'these "?" markers are stale -- drop the "?" and lower OWED:\n  '
        + "\n  ".join(stale))


def test_the_parts_are_read_from_cmake_and_not_copied(real):
    """producing_part() must not carry its own list of the parts.

    A second list of CHOUTES_PARTS would go stale the day one is added, which
    is the defect the function exists to undo. So the list is read, and
    this proves it is read from the file that owns it.
    """
    parts = rp.cmake_parts(REPO)
    assert parts, "CHOUTES_PARTS could not be read from CMakeLists.txt"
    text = (REPO / "CMakeLists.txt").read_text()
    for part in parts:
        assert part in text, f"{part} is not named in CMakeLists.txt"
    # and the one that is written must be found through it
    assert "app/firstrun" in parts
    assert rp.producing_part(REPO, "stage/usr/bin/choutes-first-run") == "app/firstrun"


@pytest.mark.skipif(shutil.which("cmake") is None, reason="needs cmake")
def test_the_qml_test_is_named_even_when_it_cannot_run(tmp_path):
    """A check that cannot run must say so, never disappear.

    tests/ui/CMakeLists.txt needs qmltestrunner and org.choutes.ui. A
    package build may have neither: choutes-ui is not in makedepends. Left
    to itself ctest would then list ONE test instead of two, and the QML
    checks would never run without a word: CTEST_NO_TESTS_ACTION=error
    only fires when NO test is registered at all.

    So the registration is unconditional, and names its reason through
    SKIP_REGULAR_EXPRESSION when a piece is missing. Here the missing
    piece is forced with an CHOUTES_UI_QML_DIR holding no module.
    """
    build = tmp_path / "build"
    done = subprocess.run(
        ["cmake", "-S", str(REPO), "-B", str(build), f"-DCHOUTES_UI_QML_DIR={tmp_path / 'no-module'}"],
        capture_output=True, text=True)
    if done.returncode != 0:
        pytest.skip("cmake cannot configure this tree here (Qt6 missing?): "
                    + (done.stderr.strip().splitlines() or ["no output"])[-1])
    registered = (build / "tests/ui/CTestTestfile.cmake").read_text()
    assert "qml-setup" in registered, "qml-setup vanished instead of saying why"
    assert "SKIPPED:" in registered, (
        "qml-setup is registered without a skip: a folder with no org/choutes/ui "
        "was taken for a module, and the test can only die on an import error")

