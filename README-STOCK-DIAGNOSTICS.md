# Stock Glove80 diagnostics

This is an isolated branch based on main commit `f67901a8577e6184a362f45e1653e156209a5213`. The stock keymap, standard Kconfig, and main branch remain untouched. It pins MoErgo ZMK to `ce69e85f585c724142aae37ddf8a7e019ff19e93`, the exact source used in the successful November 30 stock build (Actions run 46441063180).

## Firmware

- `glove80_stock_lh.uf2` and `glove80_stock_rh.uf2`: ordinary stock-role firmware, provided separately.
- `glove80_stock_lh_debug.uf2` and `glove80_stock_rh_debug.uf2`: same layout and stock roles, with ZMK USB CDC ACM logging. The debug right has a larger BLE peripheral thread stack to accommodate logging.
- `left-debug.kconfig` and `right-debug.kconfig`: generated Kconfig for verifying roles and logging.

Flash the correct debug file to each half using the power-on bootloader key positions. Do not use the XIAO dongle. Plug the left and right halves directly into the computer with data cables to capture logs. These images do not wipe existing bonds.

Identify both serial ports with `ls -l /dev/serial/by-id/` (or `ls /dev/ttyACM*`). In separate terminals, use `nix-shell -p picocom --run 'sudo picocom -b 115200 /dev/ttyACM0'` with the port name appropriate to each half. Record connection discovery/authentication, battery reporting and a few non-sensitive letter keypresses on the right half. If the right is disconnected, its log should show whether it is advertising and attempting to connect. Logs can expose keypresses and device addresses, so do not type passwords while recording.

When finished, flash the matching non-debug stock files or the normal combined firmware from main. USB logging increases power consumption. This branch is for troubleshooting only.
