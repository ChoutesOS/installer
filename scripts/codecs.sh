#!/usr/bin/bash
# Applies the choice of the Multimedia page of the installer. With "Install multimedia codecs"
# chosen (the default), nothing changes. Otherwise the codec packages that nothing else needs
# are removed from the new system. Never fails the installation.
set -u
root="${1:-}"
[[ -n "${root}" && -d "${root}" ]] || { echo "codecs: no target root"; exit 0; }
if ! grep -qx 'codecs=false' /run/choutesos-installer.conf 2>/dev/null; then
  echo "codecs: multimedia codecs kept"
  exit 0
fi
for pkg in gst-plugins-ugly gst-libav; do
  if chroot "${root}" pacman -Q "${pkg}" >/dev/null 2>&1; then
    if chroot "${root}" pacman -Rns --noconfirm "${pkg}"; then
      echo "codecs: removed ${pkg}"
    else
      echo "codecs: ${pkg} is needed by other packages; kept"
    fi
  fi
done
exit 0
