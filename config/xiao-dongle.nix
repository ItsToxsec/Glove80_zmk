{ pkgs ? import <nixpkgs> {}
, firmware ? import ../src {}
}:

let
  config = ./.;

  # Seeed XIAO nRF52840 USB central.
  # The Glove80 shield is installed by the CI script.
  dongle = firmware.zmk.override {
    board = "seeeduino_xiao_ble";
    shield = "glove80_dongle";
    keymap = "${config}/glove80.keymap";
  };

  # Keep the original display-free firmware. The XIAO OLED variant uses
  # the Glove80 host and display settings without changing either half.
  oledConfig = pkgs.writeText "glove80-oled.conf" (
    builtins.readFile ./glove80_dongle.conf + "\n" +
    builtins.readFile ./glove80_oled.conf
  );
  xiaoOled = firmware.zmk.override {
    board = "seeeduino_xiao_ble";
    shield = "glove80_xiao_oled";
    keymap = "${config}/glove80.keymap";
    kconfig = "${oledConfig}";
  };

  # Each physical Glove80 half advertises as a BLE peripheral.
  left = firmware.zmk.override {
    board = "glove80_lh";
    keymap = "${config}/peripheral.keymap";
    kconfig = "${config}/glove80_peripheral.conf";
  };
  right = firmware.zmk.override {
    board = "glove80_rh";
    keymap = "${config}/peripheral.keymap";
    kconfig = "${config}/glove80_peripheral.conf";
  };

  # Temporary diagnostics: expose serial logs over USB without changing the
  # normal firmware or resetting stored Bluetooth bonds.
  xiaoOledDebug = xiaoOled.override {
    snippets = [ "zmk-usb-logging" ];
  };
  leftDebugConfig = pkgs.writeText "glove80-left-debug.conf" (
    builtins.readFile ./glove80_peripheral.conf + "\n" +
    "CONFIG_ZMK_SPLIT_BLE_PERIPHERAL_STACK_SIZE=1536\n"
  );
  leftDebug = left.override {
    kconfig = "${leftDebugConfig}";
    snippets = [ "zmk-usb-logging" ];
  };

  resetDongle = firmware.zmk.override {
    board = "seeeduino_xiao_ble";
    shield = "settings_reset";
  };
  resetLeft = firmware.zmk.override {
    board = "glove80_lh";
    shield = "settings_reset";
  };
  resetRight = firmware.zmk.override {
    board = "glove80_rh";
    shield = "settings_reset";
  };
in
pkgs.runCommandNoCC "glove80-xiao-dongle-firmware" {} ''
  mkdir -p "$out"
  cp ${dongle}/zmk.uf2 "$out/glove80_xiao_dongle.uf2"
  cp ${xiaoOled}/zmk.uf2 "$out/glove80_xiao_oled.uf2"
  cp ${left}/zmk.uf2 "$out/glove80_lh_peripheral.uf2"
  cp ${right}/zmk.uf2 "$out/glove80_rh_peripheral.uf2"
  cp ${xiaoOledDebug}/zmk.uf2 "$out/glove80_xiao_oled_debug.uf2"
  cp ${leftDebug}/zmk.uf2 "$out/glove80_lh_peripheral_debug.uf2"
  cp ${resetDongle}/zmk.uf2 "$out/reset_xiao.uf2"
  cp ${resetLeft}/zmk.uf2 "$out/reset_glove80_lh.uf2"
  cp ${resetRight}/zmk.uf2 "$out/reset_glove80_rh.uf2"
''
