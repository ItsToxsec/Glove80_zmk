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

# Save the controller-independent matrix before moving XIAO-specific settings.
cp "$dest/glove80/glove80_dongle.overlay" "$dest/glove80/glove80_dongle_base.dtsi"

# Install the OLED variants in the same shield directory as the original
# matrix. Extend the upstream central defaults to both variants.
sed -i 's/^if SHIELD_GLOVE80_DONGLE$/if SHIELD_GLOVE80_DONGLE || SHIELD_GLOVE80_XIAO_OLED || SHIELD_GLOVE80_NRF52840_OLED/' "$dest/glove80/Kconfig.defconfig"
grep -q '^if SHIELD_GLOVE80_DONGLE || SHIELD_GLOVE80_XIAO_OLED || SHIELD_GLOVE80_NRF52840_OLED$' "$dest/glove80/Kconfig.defconfig"
printf '\n\n' >> "$dest/glove80/Kconfig.shield"
cat boards/shields/glove80_oled/Kconfig.oled >> "$dest/glove80/Kconfig.shield"
cp boards/shields/glove80_oled/{glove80_oled.dtsi,glove80_xiao_oled.overlay,glove80_nrf52840_oled.overlay,status_screen.c,CMakeLists.txt} "$dest/glove80/"

# MoErgo's Nix builder sets BOARD_ROOT=., and Zephyr can discover this XIAO
# board overlay under both ./boards/... and boards/... as distinct strings.
# Ninja then rejects the duplicated generated build output during recompact.
# Merge XIAO's hardware settings into the dongle-specific overlay before
# removing the duplicate board-level overlay. The settings_reset shield does
# not need the optional XIAO battery-divider and external-QSPI settings.
xiao_overlay="src/app/boards/seeeduino_xiao_ble.overlay"
if [[ -f "$xiao_overlay" ]]; then
    printf '\n/* XIAO board settings relocated to avoid duplicate CMake overlay paths. */\n' \
      >> "$dest/glove80/glove80_dongle.overlay"
    cat "$xiao_overlay" >> "$dest/glove80/glove80_dongle.overlay"
    rm "$xiao_overlay"
    echo "Moved XIAO board overlay into Glove80 dongle overlay to prevent duplicate Ninja outputs"
fi

echo "Installed Glove80 dongle shield:"
find "$dest/glove80" -maxdepth 1 -type f -print | sort
