# Glove80 / Seeed XIAO nRF52840 USB dongle (experimental)

**Status:** This integration has not yet been compiled or hardware-tested. The upstream Glove80 shield was originally designed for a Raytac dongle. XIAO board compatibility still needs validation.

This branch uses the standard MoErgo Nix workflow, but changes the build into six separate UF2 images:
- `glove80_xiao_dongle.uf2`: XIAO nRF52840 USB central
- `glove80_lh_peripheral.uf2`: Glove80 left BLE peripheral
- `glove80_rh_peripheral.uf2`: Glove80 right BLE peripheral
- `reset_xiao.uf2`, `reset_glove80_lh.uf2`, `reset_glove80_rh.uf2`: settings-reset images

## Structure

- `config/default.nix` imports `config/xiao-dongle.nix`
- `config/glove80.keymap` stays unchanged and is used by the dongle
- `config/peripheral.keymap` includes that keymap and removes central-only underglow indicators
- `config/glove80_peripheral.conf` forces both halves into peripheral mode
- `scripts/install-glove80-shield.sh` copies the tqmai shield into the MoErgo source checkout
- `.github/workflows/build.yml` checks out the shield, builds, verifies, and uploads the UF2 images

## Critical cautions

**Back up the original, working `glove80.uf2` before flashing either half.** A peripheral-only Glove80 cannot operate on its own without the dongle. Normal firmware flashes do not necessarily clear stored Bluetooth bonds. Follow MoErgo's configuration factory reset procedure for each half if pairing fails.

The XIAO dongle's `seeeduino_xiao_ble` board target, its UF2 output, ZMK USB HID, and the upstream Raytac-designed shield require a successful CI build and actual hardware verification. The upstream Glove80 shield provides a mock kscan, 80-position transform, and a two-peripheral central configuration, but it is not a proven XIAO port.

Source references:
- https://github.com/tqmai/glove80-zmk-shield-module
- https://github.com/tqmai/glove80-zmk-config
- https://github.com/jroes/go60-dongle
