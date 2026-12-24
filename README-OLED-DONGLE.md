# Glove80 128×64 OLED dongle

This branch retains the original XIAO dongle and both MoErgo Glove80 BLE peripheral builds. The two OLED variants use the same key bindings and layout as the original dongle, with the layer names added as display metadata.

## OLED firmware

| Controller | UF2 file | SDA | SCL |
| --- | --- | --- | --- |
| nice!nano v2 / pin-compatible nRF52840 Pro Micro or SuperMini | `glove80_dongle_nrf52840_oled.uf2` | D2 / P0.17 | D3 / P0.20 |
| Seeed XIAO nRF52840 | `glove80_xiao_oled.uf2` | D4 / P0.04 | D5 / P0.05 |

Use a 128×64 four-pin I2C SSD1306 display at 0x3C. Connect GND to GND and VCC to regulated 3.3 V; do not connect VCC to RAW/5V. These images are not for the Raytac USB dongle or SPI displays.

The screen has a black background and white text: USB/BLE and WPM at the top, left and right battery percentages in the middle, and the active layer name at the bottom. The dongle never blanks its OLED or enters deep sleep while powered. Continuous operation can cause OLED burn-in. The halves retain their original sleep timeout.

After boot, press any key to identify the physical halves. The display will show `--%` for unavailable readings, and this MoErgo ZMK fork reports a disconnected half as zero, so a genuine 0% battery is indistinguishable from a disconnected half. Each connected half's battery reading is tracked separately.

## Flashing

Download the Actions firmware artifact and double-tap the controller reset button to enter UF2 mode. Copy only the matching dongle UF2. Existing compatible MoErgo peripheral firmware does not need to be flashed again solely for the OLED. If changing controllers, re-pair both halves as described in [the XIAO setup](README-XIAO-DONGLE.md). Use the corresponding `reset_xiao.uf2` or `reset_nrf52840.uf2` only when settings must be cleared.
