#!/usr/bin/bash
# Runs inside the new system. Verifies the applications listed in
# /usr/share/choutes/applications.json (generated from the Choutes Project manifest):
# Flatpak applications and runtimes in the system installation, and native packages.
# After an installation without the internet the Flatpak applications are installed at the first
# start with the internet (/var/lib/choutes/flatpak-pending); only the native packages are checked.
set -u
list=/usr/share/choutes/applications.json
[ -f "${list}" ] || { echo "missing ${list}"; exit 1; }

python3 - "${list}" <<'PY'
import json, os, subprocess, sys
data = json.load(open(sys.argv[1]))
failed = []

def flatpak_list(*args):
    out = subprocess.run(["flatpak", "list", "--system", *args],
                         capture_output=True, text=True).stdout
    return set(out.split())

# Installed IDs and runtime refs ("org.freedesktop.Platform/x86_64/25.08").
# Extensions are installed once for every runtime version in use, so an extension ID
# alone is ambiguous for "flatpak info"; the listings are compared instead.
apps = flatpak_list("--app", "--columns=application")
runtime_ids = flatpak_list("--runtime", "--columns=application")
runtime_refs = flatpak_list("--runtime", "--columns=ref")

pending = os.path.exists("/var/lib/choutes/flatpak-pending")
if pending:
    print("later   the Flatpak applications are installed at the first start with the internet")
for app in ([] if pending else data["flatpak"]):
    if app["kind"] == "app":
        ok = app["id"] in apps
        if ok:
            runtime = subprocess.run(["flatpak", "info", "--system", "--show-runtime", app["id"]],
                                     capture_output=True, text=True).stdout.strip()
            ok = runtime in runtime_refs
    else:
        ok = app["id"] in runtime_ids
    print(("ok      " if ok else "MISSING ") + f"flatpak {app['id']}")
    if not ok and app["mandatory"]:
        failed.append(app["name"])
for app in data["native"]:
    ok = subprocess.run(["pacman", "-Q", app["package"]],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
    print(("ok      " if ok else "MISSING ") + f"package {app['package']}")
    if not ok and app["mandatory"]:
        failed.append(app["name"])
remotes = subprocess.run(["flatpak", "remotes", "--system", "--columns=name"],
                         capture_output=True, text=True).stdout.split()
if "flathub" not in remotes and not pending:
    print("MISSING flathub remote")
    failed.append("Flathub remote")
if failed:
    print("Missing mandatory applications: " + ", ".join(failed))
    sys.exit(1)
print("All mandatory applications are installed.")
PY
