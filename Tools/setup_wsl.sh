#!/usr/bin/env bash
# Gets Ubuntu on Windows (WSL) ready to build Sippet: Swift and xtool, plus tools for installing over a cable.
# It asks for your Ubuntu password once. It never asks for your Apple ID. Safe to run again.
set -euo pipefail

SWIFT=6.4
XTOOL=1.27.0

echo "== 1 of 3: tools from Ubuntu"
sudo apt-get update -q
sudo apt-get install -y -q curl git usbmuxd libimobiledevice-utils \
  binutils gnupg2 libc6-dev libcurl4-openssl-dev libedit2 libgcc-13-dev libncurses-dev libpython3-dev \
  libsqlite3-0 libstdc++-13-dev libxml2-dev libz3-dev pkg-config tzdata unzip zlib1g-dev

echo "== 2 of 3: Swift $SWIFT"
SWIFTLY_ENV="${SWIFTLY_HOME_DIR:-$HOME/.local/share/swiftly}/env.sh"
if [ ! -f "$SWIFTLY_ENV" ]; then
  work=$(mktemp -d)
  curl -fL "https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz" | tar -xz -C "$work"
  "$work/swiftly" init --assume-yes --skip-install
  rm -rf "$work"
fi
# shellcheck disable=SC1090
. "$SWIFTLY_ENV"
swiftly install --assume-yes --use "$SWIFT"

echo "== 3 of 3: xtool $XTOOL"
work=$(mktemp -d)
curl -fL "https://github.com/xtool-org/xtool/releases/download/$XTOOL/xtool-$(uname -m).AppImage" -o "$work/xtool"
sudo install -m 755 "$work/xtool" /usr/local/bin/xtool
rm -rf "$work"
# Ubuntu on Windows has no FUSE by default, so let xtool unpack itself instead.
grep -q APPIMAGE_EXTRACT_AND_RUN "$HOME/.profile" 2>/dev/null || echo 'export APPIMAGE_EXTRACT_AND_RUN=1' >> "$HOME/.profile"
export APPIMAGE_EXTRACT_AND_RUN=1

echo
swift --version
xtool --version
echo
echo "Ready. Close this window and open Ubuntu again. Next: xtool sdk install PATH_TO_XCODE.xip"
