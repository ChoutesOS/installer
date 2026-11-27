#!/usr/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Choutes Project (No desktop): makes the first account in the text console at the first start
# (choutes-first-account.service, before the login prompt of tty1). The account is an
# administrator (sudo with its own password). Runs until an account exists; then removes its
# marker, so it never runs again.
set -u
trap '' INT TSTP QUIT
marker=/var/lib/choutes/first-account
purple=$'\e[38;2;150;96;248m'; bold=$'\e[1m'; red=$'\e[31m'; plain=$'\e[0m'

groups=""
for g in wheel audio video storage optical input lp gamemode; do
  getent group "${g}" >/dev/null && groups="${groups:+${groups},}${g}"
done

clear
printf '\n  %s%sChoutes Project%s\n\n' "${purple}" "${bold}" "${plain}"
printf '  Welcome. Make your account: it can install updates and applications (with its password).\n'
printf '  KDE Plasma is installed but does not start; turn it on later with: choutes desktop on\n\n'

while :; do
  read -r -p "  Your name (for example Alex Tan): " fullname || fullname=""
  fullname="${fullname//:/}"
  default="$(printf '%s' "${fullname%% *}" | tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9_-')"
  read -r -p "  User name (small letters and digits)${default:+ [${default}]}: " user || user=""
  user="${user:-${default}}"
  if [[ ! "${user}" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
    printf '  %sA user name starts with a small letter and has only small letters, digits, - and _.%s\n\n' "${red}" "${plain}"
    continue
  fi
  if getent passwd "${user}" >/dev/null; then
    printf '  %sThe name %s is taken; choose another one.%s\n\n' "${red}" "${user}" "${plain}"
    continue
  fi
  read -r -s -p "  Password: " pass1 || pass1=""; echo
  read -r -s -p "  Password again: " pass2 || pass2=""; echo
  if [[ -z "${pass1}" ]]; then
    printf '  %sThe password cannot be empty.%s\n\n' "${red}" "${plain}"
    continue
  fi
  if [[ "${pass1}" != "${pass2}" ]]; then
    printf '  %sThe two passwords are not the same.%s\n\n' "${red}" "${plain}"
    continue
  fi
  read -r -p "  Computer name [$(cat /etc/hostname 2>/dev/null || echo choutes)]: " host || host=""
  if [[ -n "${host}" && ! "${host}" =~ ^[A-Za-z0-9][A-Za-z0-9-]{0,62}$ ]]; then
    printf '  %sA computer name has only letters, digits, and -.%s\n\n' "${red}" "${plain}"
    continue
  fi
  if ! useradd -m -U -G "${groups}" -c "${fullname}" -s /usr/bin/bash "${user}"; then
    printf '  %sThe account could not be made; try again.%s\n\n' "${red}" "${plain}"
    continue
  fi
  if ! printf '%s:%s\n' "${user}" "${pass1}" | chpasswd; then
    userdel -r "${user}" >/dev/null 2>&1
    printf '  %sThe password could not be set; try again.%s\n\n' "${red}" "${plain}"
    continue
  fi
  unset pass1 pass2
  [[ -n "${host}" ]] && printf '%s\n' "${host}" > /etc/hostname && hostname "${host}" 2>/dev/null
  break
done

rm -f "${marker}"
systemctl disable choutes-first-account.service >/dev/null 2>&1 || true
printf '\n  %sDone.%s Sign in as %s%s%s. Updates: choutes upgrade. The desktop: choutes desktop on\n\n' "${bold}" "${plain}" "${bold}" "${user}" "${plain}"
sleep 3
exit 0
