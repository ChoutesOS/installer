#!/usr/bin/bash
# Online installation (the only one: the medium has the installer, not the system): every package of
# Choutes Project from the internet (the list of the medium), the newest updates (the same system update as
# Software), the Choutes Project kernel linux-choutes, and the Flatpak applications of Choutes Project from
# Flathub, now or after the installation as chosen on the System page (apps=now|later). Without the internet
# the installation stops with a message.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "online-update: no target root"; exit 0; }
list="${root}/usr/share/choutes/applications.json"
# What is being done now, shown under the games of the installer (show.qml reads this file).
status() { printf '[General]\nstatus=%s\n' "$*" > /run/choutes-install-status.conf 2>/dev/null || true; echo "online-update: $*"; }

# The helpers of the installation medium are not part of the installed system.
rm -f "${root}/usr/local/bin/choutes-medium" "${root}/usr/local/bin/choutes-wifi-join" \
      "${root}/etc/systemd/system/choutes-wifi-join.path" "${root}/etc/systemd/system/choutes-wifi-join.service" \
      "${root}/etc/systemd/system/multi-user.target.wants/choutes-wifi-join.path" \
      "${root}/etc/NetworkManager/conf.d/50-choutes-live-wifi.conf"

online=1
if ! grep -qx 'mode=online' /run/choutes-installer.conf 2>/dev/null; then
  echo "online-update: offline installation chosen"
  online=0
elif ! curl -fsSI --max-time 15 https://github.com >/dev/null 2>&1; then
  echo "online-update: not online"
  online=0
fi

# The applications that come later: a service of the new system installs them at the first start
# with the internet (it tries again every 10 minutes and removes itself when it is done). The
# applications that are already there (from the medium) are left as they are.
later() {
  install -d -m 755 "${root}/var/lib/choutes" "${root}/usr/lib/choutes" "${root}/etc/systemd/system/multi-user.target.wants"
  : > "${root}/var/lib/choutes/flatpak-pending"
  cat > "${root}/usr/lib/choutes/flatpak-apps" <<'APPS'
#!/usr/bin/bash
# Choutes Project: installs the Flatpak applications of Choutes Project from Flathub when the
# installation was made without the internet, or when they were chosen for after the installation.
# Run by choutes-flatpak-apps.service until it is done; applications already there are left alone.
set -u
list=/usr/share/choutes/applications.json
curl -fsSI --max-time 20 https://dl.flathub.org >/dev/null 2>&1 || { echo "not online yet"; exit 1; }
flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || exit 1
flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
mapfile -t all < <(python3 -c 'import json,sys; print("\n".join(a["id"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
laptop=0
case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in 8|9|10|11|14|30|31|32) laptop=1 ;; esac
ls /sys/class/power_supply/BAT* >/dev/null 2>&1 && laptop=1
(( laptop )) && all+=(org.gnome.Snapshot com.github.wwmm.easyeffects)
ids=()
for id in "${all[@]}"; do flatpak --system info "${id}" >/dev/null 2>&1 || ids+=("${id}"); done
if (( ${#ids[@]} )); then
  flatpak --system install -y --noninteractive flathub "${ids[@]}" || exit 1
fi
for v in $(flatpak --system list --runtime --columns=ref | sed -n 's|^org\.freedesktop\.Platform/x86_64/\([^/]*\)$|\1|p' | sort -u); do
  flatpak --system install -y --noninteractive flathub "org.freedesktop.Platform.VulkanLayer.MangoHud//${v}" >/dev/null 2>&1 || true
done
rm -f /var/lib/choutes/flatpak-pending
echo "The Flatpak applications of Choutes Project are installed."
APPS
  chmod 755 "${root}/usr/lib/choutes/flatpak-apps"
  cat > "${root}/etc/systemd/system/choutes-flatpak-apps.service" <<'UNIT'
[Unit]
Description=Choutes Project: install the other Flatpak applications (after the installation)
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
  echo "online-update: the other Flatpak applications are installed at the first start with the internet"
}

# The installation medium has only the installer: Choutes Project itself comes from the internet, so an
# installation without it cannot go on (the Network page keeps Next off until the computer is online).
if (( online == 0 )); then
  echo "online-update: no internet connection; Choutes Project is installed from the internet" >&2
  exit 1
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

# Choutes Project from the internet: every package of the system (the list of the medium, written by the
# image build), then the packages that are not in any repository (AUR, on the medium in /opt/choutes-local).
# Fails the installation when it cannot be done: a system without them is not Choutes Project.
mapfile -t pkgs < <(grep -v -e '^#' -e '^$' /usr/share/choutes/install-packages.txt)
(( ${#pkgs[@]} > 0 )) || { echo "online-update: the package list of the medium is missing" >&2; exit 1; }
status "Downloading and installing Choutes Project"
ok=0
for attempt in 1 2 3; do
  # choutes-mirrorlist of the medium is replaced by the one of choutes-release.
  if chroot "${root}" pacman -Syu --needed --noconfirm --overwrite /etc/pacman.d/choutes-mirrorlist "${pkgs[@]}"; then ok=1; break; fi
  echo "online-update: try ${attempt}: Choutes Project could not be downloaded"
  sleep 15
done
(( ok )) || { echo "online-update: Choutes Project could not be installed from the internet" >&2; exit 1; }
if compgen -G "${root}/opt/choutes-local/*.pkg.tar.zst" >/dev/null; then
  chroot "${root}" sh -c 'pacman -U --needed --noconfirm /opt/choutes-local/*.pkg.tar.zst' \
    || { echo "online-update: the packages of the medium could not be installed" >&2; exit 1; }
fi
rm -rf "${root}/opt/choutes-local"
# The download servers chosen in the installer (shellprocess@choices wrote them before choutes-release was there).
if [[ -x "${root}/usr/lib/choutes/snapshot-server" ]]; then
  chroot "${root}" /usr/lib/choutes/snapshot-server || echo "online-update: the server list stays as it is"
fi

if [[ -x "${root}/usr/lib/choutes/system-update" ]]; then
  status "Getting the newest updates of Choutes Project"
  if chroot "${root}" /usr/lib/choutes/system-update all; then
    echo "online-update: the new system is up to date"
  else
    echo "online-update: the updates could not be installed now; Software offers them later"
  fi
fi

# The Choutes Project kernel (one kernel, linux-choutes); the Arch Linux LTS kernel of the medium is removed
# when it is installed, and stays when the download failed, so the system always starts.
kernel=choutes
kmain=(linux-choutes)
status "Installing the Choutes Project kernel"
first="${kmain[0]}"
# Pack 235: the kernel on its own first, its headers in their own step (a header package that could
# not be downloaded kept the kernel away); a kernel package without its startup files is installed
# again; linux-lts of the medium goes only when the new kernel is complete.
kok=0
for attempt in 1 2 3; do
  if chroot "${root}" pacman -S --needed --noconfirm "${kmain[@]}"; then kok=1; break; fi
  echo "online-update: try ${attempt}: the kernel could not be installed"
  sleep 10
done
if (( kok )); then
  for k in "${kmain[@]}"; do
    if [[ ! -s "${root}/boot/vmlinuz-${k}" ]]; then
      echo "online-update: ${k} has no startup files; installing it again"
      chroot "${root}" pacman -S --noconfirm "${k}" || kok=0
    fi
  done
fi
complete=0
if (( kok )) && [[ -s "${root}/boot/vmlinuz-${first}" ]] && grep -qsx "${first}" "${root}"/usr/lib/modules/*/pkgbase; then
  complete=1
fi
if (( complete )); then
  echo "online-update: kernel ${kernel} installed (${kmain[*]})"
  for attempt in 1 2 3; do
    if chroot "${root}" pacman -S --needed --noconfirm "${first}-headers"; then
      echo "online-update: ${first}-headers installed"; break
    fi
    (( attempt == 3 )) && echo "online-update: ${first}-headers could not be installed now; it comes with an update"
    sleep 10
  done
  old=()
  for p in linux-lts linux-lts-headers; do
    chroot "${root}" pacman -Q "${p}" >/dev/null 2>&1 && old+=("${p}")
  done
  if (( ${#old[@]} > 0 )); then
    if chroot "${root}" pacman -Rdd --noconfirm "${old[@]}"; then
      echo "online-update: ${old[*]} of the medium removed"
    else
      echo "online-update: ${old[*]} could not be removed; it stays after the Choutes Project kernel"
    fi
  fi
  if ! chroot "${root}" pacman -Q linux-lts >/dev/null 2>&1; then
    rm -f "${root}/boot/vmlinuz-linux-lts" "${root}/boot/initramfs-linux-lts.img" "${root}/boot/initramfs-linux-lts-fallback.img"
  fi
  install -d -m 755 "${root}/var/lib/choutes"
  echo choutes > "${root}/var/lib/choutes/kernel"
else
  echo "online-update: the Choutes Project kernel could not be installed; the kernel of the medium is used (the first system update installs it)"
fi

# Laptops (a battery, or a portable chassis): Snapshot, the camera application, from Flathub.
laptop=0
case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in 8|9|10|11|14|30|31|32) laptop=1 ;; esac
ls /sys/class/power_supply/BAT* >/dev/null 2>&1 && laptop=1

# Chosen on the System page (pack 230): the main applications came with the system (from the
# medium); the others are installed in the background at the first start with the internet.
if grep -qx 'apps=later' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null \
   && ! grep -qx 'desktop=none' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null; then
  status "The other applications are installed after the installation"
  later
  list=""
fi

# The Flatpak applications from Flathub, into the Flatpak installation of the new system (flatpak of
# the live system writes there; the same way the medium was prepared before).
if grep -qx 'desktop=none' "${root}/var/lib/choutes/installer-choices.conf" 2>/dev/null; then
  echo "online-update: no desktop: the Flatpak applications are not installed (Software installs them later)"
elif [[ -f "${list}" ]]; then
  status "Preparing the applications from Flathub"
  export FLATPAK_SYSTEM_DIR="${root}/var/lib/flatpak"
  ok=1
  flatpak --system remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || ok=0
  flatpak --system config --set languages "en;ms" >/dev/null 2>&1 || true
  mapfile -t listed < <(python3 -c 'import json,sys; print("\n".join(a["id"] + "\t" + a["name"] for a in json.load(open(sys.argv[1]))["flatpak"] if a["kind"] == "app"))' "${list}")
  # The main applications came from the medium with the system: only the others are downloaded.
  apps=()
  for entry in "${listed[@]}"; do
    flatpak --system info "${entry%%$'\t'*}" >/dev/null 2>&1 || apps+=("${entry}")
  done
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
    if (( laptop )); then
      status "Installing the applications: Snapshot (camera)"
      flatpak --system install -y --noninteractive flathub org.gnome.Snapshot \
        || echo "online-update: Snapshot could not be installed; it is in Software"
      status "Installing the applications: EasyEffects (sound of the laptop speakers)"
      flatpak --system install -y --noninteractive flathub com.github.wwmm.easyeffects \
        || echo "online-update: EasyEffects could not be installed; it is in Software"
    fi
    status "The applications are installed"
  else
    echo "online-update: the applications could not all be installed now"
    later
  fi
  unset FLATPAK_SYSTEM_DIR
fi
exit 0
