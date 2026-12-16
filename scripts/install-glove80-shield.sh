#!/usr/bin/env bash
set -euo pipefail

source_root="glove80-shield-module/boards/shields"
dest="src/app/boards/shields"

[[ -d "$source_root" ]] || { echo "Missing $source_root" >&2; exit 1; }
[[ -d "src/app" ]] || { echo "Missing MoErgo source checkout src/app" >&2; exit 1; }

mkdir -p "$dest"
cp -R "$source_root"/. "$dest"/
test -s "$dest/glove80/glove80_dongle.overlay"
test -s "$dest/glove80/Kconfig.defconfig"
test -s "$dest/glove80/Kconfig.shield"

echo "Installed Glove80 dongle shield:"
find "$dest/glove80" -maxdepth 1 -type f -print | sort
