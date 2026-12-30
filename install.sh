#!/bin/sh
# One-liner installer for the Cherry XTRFY M64 Pro 8K HID-BPF rdesc fixup.
# Fix for the M64 Pro 8K bug: corrupted HID report descriptors after SET_IDLE.
set -eu

REPO="sf0e/cherry-m64-pro-8k-hid-bpf"
REF="main"
BASE="https://raw.githubusercontent.com/${REPO}/${REF}"
OBJ="0010-Cherry__M64-Pro-8K.bpf.o"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root (e.g. curl -fsSL <url> | sudo sh)" >&2
    exit 1
fi

if ! command -v udev-hid-bpf >/dev/null 2>&1; then
    echo "udev-hid-bpf is required (from https://github.com/linuxhid/udev-hid-bpf)." >&2
    exit 1
fi

TMPDIR_INSTALL=$(mktemp -d)
trap 'rm -rf "$TMPDIR_INSTALL"' EXIT

echo "Downloading ${OBJ} ..."
curl -fsSL "${BASE}/${OBJ}" -o "${TMPDIR_INSTALL}/${OBJ}"

echo "Installing HID-BPF fixup for Cherry XTRFY M64 Pro 8K (046a:0331) ..."
udev-hid-bpf install --force "${TMPDIR_INSTALL}/${OBJ}"

udevadm control --reload
udevadm trigger --subsystem-match=hid

echo "Done. Replug the M64 Pro 8K receiver (or reboot) to apply the fix."
