#!/usr/bin/bash
# Online installation: the new system gets the newest Choutes Project updates (Choutes Project and
# Arch together, the same system update as Software), the Choutes Project kernel that suits the
# processor, and the Flatpak applications of Choutes Project from Flathub, before its boot files
# are made. The installation medium carries the system without the Flatpak applications, which
# keeps it small (2 to 3 GB).
# Without the internet (allowed only on processors without x86-64-v3, which use the LTS kernel of
# the medium), Choutes Project is installed as it is on the medium; the Flatpak applications are
# then installed by choutes-flatpak-apps.service at the first start with the internet, and Software
# offers the updates. Never fails the installation.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "online-update: no target root"; exit 0; }
list="${root}/usr/share/choutes/applications.json"
# What is being done now, shown under the games of the installer (show.qml reads this file).
status() { printf '[General]\nstatus=%s\n' "$*" > /run/choutes-install-status.conf 2>/dev/null || true; echo "online-update: $*"; }

online=1
if ! grep -qx 'mode=online' /run/choutes-installer.conf 2>/dev/null; then
  echo "online-update: offline installation chosen"
  online=0
elif ! curl -fsSI --max-time 15 https://github.com >/dev/null 2>&1; then
  echo "online-update: not online"
  online=0
fi

# The applications that come later: a service of the new system installs them at the first start
# with the internet (it tries again every 10 minutes and removes itself when it is done).
later() {
  install -d -m 755 "${root}/var/lib/choutes" "${root}/usr/lib/choutes" "${root}/etc/systemd/system/multi-user.target.wants"
  : > "${root}/var/lib/choutes/flatpak-pending"
  cat > "${root}/usr/lib/choutes/flatpak-apps" <<'APPS'
#!/usr/bin/bash
# Choutes Project: installs the Flatpak applications of Choutes Project from Flathub when the
# installation was made without the internet. Run by choutes-flatpak-apps.service until it is done.
set -u
list=/usr/share/choutes/applications.json
curl -fsSI --max-time 20 https://dl.flathub.org >/dev/null 2>&1 || { echo "not online yet"; exit 1; }
flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || exit 1
flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
mapfile -t ids < <(python3 -c 'import json,sys; print("\n".join(a["id"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
flatpak --system install -y --noninteractive flathub "${ids[@]}" || exit 1
for v in $(flatpak --system list --runtime --columns=ref | sed -n 's|^org\.freedesktop\.Platform/x86_64/\([^/]*\)$|\1|p' | sort -u); do
  flatpak --system install -y --noninteractive flathub "org.freedesktop.Platform.VulkanLayer.MangoHud//${v}" >/dev/null 2>&1 || true
done
rm -f /var/lib/choutes/flatpak-pending
echo "The Flatpak applications of Choutes Project are installed."
APPS
  chmod 755 "${root}/usr/lib/choutes/flatpak-apps"
  cat > "${root}/etc/systemd/system/choutes-flatpak-apps.service" <<'UNIT'
[Unit]
Description=Choutes Project: install the Flatpak applications (installation without the internet)
Wants=network-online.target
After=network-online.target
ConditionPathExists=/var/lib/choutes/flatpak-pending
StartLimitIntervalSec=0

[Service]
Type=oneshot
ExecStart=/usr/lib/choutes/flatpak-apps
Restart=on-failure
RestartSec=10min
Nice=10
IOSchedulingClass=idle

[Install]
WantedBy=multi-user.target
UNIT
  ln -sf ../choutes-flatpak-apps.service "${root}/etc/systemd/system/multi-user.target.wants/choutes-flatpak-apps.service"
  echo "online-update: the Flatpak applications are installed at the first start with the internet"
}

if (( online == 0 )); then
  later
  echo "online-update: the updates come later in Software"
  exit 0
fi

# Name resolution inside the new system: the same as the live system (same network).
resolv="${root}/etc/resolv.conf"
backup=""
if [[ -e "${resolv}" || -L "${resolv}" ]]; then
  backup="$(mktemp -p "${root}/etc" .resolv.conf.choutes.XXXXXX)"
  rm -f "${backup}"
  mv "${resolv}" "${backup}"
fi
cat /etc/resolv.conf > "${resolv}" 2>/dev/null || true

finish() {
  # gpg-agent and dirmngr must not keep the new system busy (it is unmounted afterwards).
  chroot "${root}" gpgconf --homedir /etc/pacman.d/gnupg --kill all >/dev/null 2>&1 || true
  rm -f "${resolv}"
  if [[ -n "${backup}" ]]; then mv "${backup}" "${resolv}"; fi
}
trap finish EXIT

# The keyring of the new system (normally made at its first start).
if [[ ! -f "${root}/etc/pacman.d/gnupg/trustdb.gpg" ]]; then
  echo "online-update: preparing the package keyring"
  chroot "${root}" pacman-key --init >/dev/null 2>&1 && chroot "${root}" pacman-key --populate >/dev/null 2>&1 \
    || echo "online-update: the package keyring could not be prepared"
fi

if [[ -x "${root}/usr/lib/choutes/system-update" ]]; then
  status "Getting the newest updates of Choutes Project"
  if chroot "${root}" /usr/lib/choutes/system-update all; then
    echo "online-update: the new system is up to date"
  else
    echo "online-update: the updates could not be installed now; Software offers them later"
  fi
fi

# The kernel: the modern Choutes Project kernel on x86-64-v3 processors (written by choutes-install
# at the start of the installer), unless LTS was chosen on the internet page of the installer
# (kernel=lts). The LTS kernel of the medium stays installed as the fallback.
kernel="$(sed -n 's/^kernel=//p' /run/choutes-installer.conf 2>/dev/null | tail -n 1)"
if [[ "${kernel}" == "lts" ]]; then
  echo "online-update: the LTS kernel was chosen"
elif grep -qx 'level=v3' /run/choutes-cpu.conf 2>/dev/null; then
  status "Installing the Choutes Project kernel for this processor"
  if chroot "${root}" pacman -S --needed --noconfirm linux-choutesproject linux-choutesproject-headers; then
    echo "online-update: linux-choutesproject installed"
  else
    echo "online-update: linux-choutesproject could not be installed; the LTS kernel is used"
  fi
fi

# The Flatpak applications from Flathub, into the Flatpak installation of the new system (flatpak of
# the live system writes there; the same way the medium was prepared before).
if [[ -f "${list}" ]]; then
  status "Preparing the applications from Flathub"
  export FLATPAK_SYSTEM_DIR="${root}/var/lib/flatpak"
  ok=1
  flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || ok=0
  flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
  mapfile -t apps < <(python3 -c 'import json,sys; print("\n".join(a["id"] + "\t" + a["name"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
  total=${#apps[@]}
  n=0
  if (( ok )); then
    for entry in "${apps[@]}"; do
      n=$((n + 1))
      id="${entry%%$'\t'*}"; name="${entry#*$'\t'}"
      status "Installing the applications: ${name} (${n} of ${total})"
      for attempt in 1 2 3; do
        flatpak --system install -y --noninteractive flathub "${id}" && break
        if (( attempt == 3 )); then ok=0; break; fi
        sleep 10
      done
    done
  fi
  if (( ok )); then
    for v in $(flatpak --system list --runtime --columns=ref | sed -n 's|^org\.freedesktop\.Platform/x86_64/\([^/]*\)$|\1|p' | sort -u); do
      flatpak --system install -y --noninteractive flathub "org.freedesktop.Platform.VulkanLayer.MangoHud//${v}" >/dev/null 2>&1 || true
    done
    status "The applications are installed"
  else
    echo "online-update: the applications could not all be installed now"
    later
  fi
  unset FLATPAK_SYSTEM_DIR
fi
exit 0
