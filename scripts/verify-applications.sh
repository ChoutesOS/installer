#!/usr/bin/bash
# Runs inside the new system. Verifies the applications listed in
# /usr/share/choutesos/applications.json (generated from the ChoutesOS manifest):
# Flatpak applications and runtimes in the system installation, and native packages.
set -u
list=/usr/share/choutesos/applications.json
[ -f "${list}" ] || { echo "missing ${list}"; exit 1; }

python3 - "${list}" <<'PY'
import json, subprocess, sys
data = json.load(open(sys.argv[1]))
failed = []
for app in data["flatpak"]:
    ok = subprocess.run(["flatpak", "info", "--system", app["id"]],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
    if ok and app["kind"] == "app":
        runtime = subprocess.run(["flatpak", "info", "--system", "--show-runtime", app["id"]],
                                 capture_output=True, text=True).stdout.strip()
        ok = subprocess.run(["flatpak", "info", "--system", runtime],
                            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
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
if "flathub" not in remotes:
    print("MISSING flathub remote")
    failed.append("Flathub remote")
if failed:
    print("Missing mandatory applications: " + ", ".join(failed))
    sys.exit(1)
print("All mandatory applications are installed.")
PY
