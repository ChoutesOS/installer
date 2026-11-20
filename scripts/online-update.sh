#!/usr/bin/bash
# Online installation: when "Connect to the internet" was chosen on the Network page and the
# computer is online, the new system gets the newest Choutes Project updates (Choutes Project and Arch
# together, the same system update as Software) before its boot files are made.
# The installation medium only provides the starting point. Never fails the installation:
# without the internet, or when the update cannot finish, Choutes Project is installed as it is on
# the medium and Software offers the updates later.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "online-update: no target root"; exit 0; }
if ! grep -qx 'mode=online' /run/choutes-installer.conf 2>/dev/null; then
  echo "online-update: offline installation chosen; the updates come later in Software"
  exit 0
fi
if ! curl -fsSI --max-time 15 https://github.com >/dev/null 2>&1; then
  echo "online-update: not online; the updates come later in Software"
  exit 0
fi
if [[ ! -x "${root}/usr/lib/choutes/system-update" ]]; then
  echo "online-update: the Choutes Project update helper is missing in the new system; skipped"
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
    || { echo "online-update: the package keyring could not be prepared; skipped"; exit 0; }
fi

echo "online-update: installing the newest Choutes Project updates"
if chroot "${root}" /usr/lib/choutes/system-update all; then
  echo "online-update: the new system is up to date"
else
  echo "online-update: the updates could not be installed now; Software offers them later"
fi

# The modern Choutes Project kernel for x86-64-v3 processors (written by choutes-install at the
# start of the installer). The LTS kernel of the medium stays installed as the fallback.
if grep -qx 'level=v3' /run/choutes-cpu.conf 2>/dev/null; then
  echo "online-update: installing linux-choutesproject (x86-64-v3 processor)"
  if chroot "${root}" pacman -S --needed --noconfirm linux-choutesproject linux-choutesproject-headers; then
    echo "online-update: linux-choutesproject installed"
  else
    echo "online-update: linux-choutesproject could not be installed; the LTS kernel is used"
  fi
fi
exit 0
