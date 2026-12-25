# SPDX-License-Identifier: GPL-3.0-or-later
"""choutes-bios-grub: on a PC started in BIOS mode, the disk GRUB serves is
written down and a pacman hook puts GRUB back on it after each GRUB update.

Without it the bootloader step's grub-install is the only one the PC ever
gets: the grub package brings the files, but nothing puts GRUB back on the
disk when it is updated. Here findmnt and lsblk are stand-ins that record
what they were asked.
"""
import os
import pathlib
import subprocess

import yaml

REPO = pathlib.Path(__file__).parent.parent
SCRIPT = REPO / "usr/libexec/choutes-bios-grub"
ETC = REPO / "etc/calamares"


def stub(bin_dir, name, body):
    p = bin_dir / name
    p.write_text("#!/bin/sh\n" + body)
    p.chmod(0o755)


def run(tmp_path, efi=False, source="/dev/sda2[/@]", chain="sda2 part\nsda disk\n",
        by_id=("ata-QEMU_HARDDISK_QM00001",)):
    log = tmp_path / "log"
    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    efi_dir = tmp_path / "efi"
    if efi:
        efi_dir.mkdir()
    root = tmp_path / "root"
    root.mkdir()
    dev = tmp_path / "dev"
    (dev / "disk/by-id").mkdir(parents=True)
    (dev / "sda").write_text("")
    for name in by_id:
        (dev / "disk/by-id" / name).symlink_to("../../sda")
    (dev / "disk/by-id/ata-QEMU_HARDDISK_QM00001-part1").symlink_to("../../sda")
    stub(bin_dir, "findmnt", f'echo "findmnt $*" >> "{log}"\n[ "$3" = /boot ] && exit 1\necho "{source}"\n')
    stub(bin_dir, "lsblk", f'echo "lsblk $*" >> "{log}"\nprintf "{chain}"\n')
    env = dict(os.environ, PATH=f"{bin_dir}:{os.environ['PATH']}", CHOUTES_EFI_DIR=str(efi_dir),
               CHOUTES_DEV=str(dev), CHOUTES_ROOT=str(root))
    r = subprocess.run(["sh", str(SCRIPT)], env=env, capture_output=True, text=True)
    return r, (log.read_text() if log.exists() else ""), root


def saved(root):
    path = root / "etc/choutes/grub-bios-disk"
    return path.read_text() if path.exists() else None


def hook(root):
    path = root / "etc/pacman.d/hooks/90-choutes-bios-grub.hook"
    return path.read_text() if path.exists() else None


def test_bios_keeps_the_disk_by_its_lasting_name_and_adds_the_hook(tmp_path):
    r, log, root = run(tmp_path)
    assert r.returncode == 0, r.stderr
    assert saved(root) == "/dev/disk/by-id/ata-QEMU_HARDDISK_QM00001\n"
    text = hook(root)
    assert "Target = grub" in text and "Operation = Upgrade" in text
    assert "grub-install --target=i386-pc" in text and "/etc/choutes/grub-bios-disk" in text


def test_the_disk_is_found_through_luks_and_a_btrfs_subvolume(tmp_path):
    r, log, root = run(tmp_path, source="/dev/mapper/luks-1234[/@]",
                       chain="luks-1234 crypt\nsda2 part\nsda disk\n")
    assert "lsblk -nrso NAME,TYPE /dev/mapper/luks-1234" in log
    assert saved(root) == "/dev/disk/by-id/ata-QEMU_HARDDISK_QM00001\n"


def test_without_a_lasting_name_the_kernel_name_is_used(tmp_path):
    r, log, root = run(tmp_path, by_id=())
    assert saved(root) == "/dev/sda\n"


def test_uefi_changes_nothing(tmp_path):
    r, log, root = run(tmp_path, efi=True)
    assert r.returncode == 0
    assert saved(root) is None and hook(root) is None


def test_unknown_disk_changes_nothing(tmp_path):
    r, log, root = run(tmp_path, chain="")
    assert r.returncode == 0
    assert saved(root) is None and hook(root) is None


def test_the_step_runs_after_the_bootloader_and_before_the_menu_titles():
    settings = yaml.safe_load((ETC / "settings.conf").read_text())
    steps = [s for block in settings["sequence"] for s in block.get("exec", [])]
    assert steps.index("shellprocess@choutes_bios") > steps.index("bootloader")
    assert steps.index("shellprocess@choutes_bios") < steps.index("shellprocess@choutes_grub")
    inst = {i["id"]: i for i in settings["instances"]}
    assert inst["choutes_bios"]["config"] == "shellprocess_choutes_bios.conf"
    conf = yaml.safe_load((ETC / "modules/shellprocess_choutes_bios.conf").read_text())
    assert conf["dontChroot"] is False
    # "-": the GRUB the bootloader step wrote already starts the PC
    assert conf["script"] == ["-/usr/libexec/choutes-bios-grub"]


def test_shipped_with_setup():
    assert "choutes-installer  usr/libexec/choutes-bios-grub\n" in (REPO / "packaging/choutes-paths").read_text()
