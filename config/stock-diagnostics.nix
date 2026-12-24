{ pkgs ? import <nixpkgs> {}
, firmware ? import ../src {}
}:

let
  config = ./.;

  # Exactly the main-branch keymap and Kconfig, using MoErgo's assigned roles.
  left = firmware.zmk.override {
    board = "glove80_lh";
    keymap = "${config}/glove80.keymap";
    kconfig = "${config}/glove80.conf";
  };
  right = firmware.zmk.override {
    board = "glove80_rh";
    keymap = "${config}/glove80.keymap";
    kconfig = "${config}/glove80.conf";
  };

  leftDebug = left.override {
    snippets = [ "zmk-usb-logging" ];
  };
  rightDebugConfig = pkgs.writeText "glove80-stock-right-debug.conf" (
    builtins.readFile ./glove80.conf + "\n" +
    "CONFIG_ZMK_SPLIT_BLE_PERIPHERAL_STACK_SIZE=1536\n"
  );
  rightDebug = right.override {
    kconfig = "${rightDebugConfig}";
    snippets = [ "zmk-usb-logging" ];
  };
in
pkgs.runCommandNoCC "glove80-stock-diagnostics" {} ''
  mkdir -p "$out"
  # Separate images avoid ambiguity when testing a single half.
  cp ${left}/zmk.uf2 "$out/glove80_stock_lh.uf2"
  cp ${right}/zmk.uf2 "$out/glove80_stock_rh.uf2"
  cp ${leftDebug}/zmk.uf2 "$out/glove80_stock_lh_debug.uf2"
  cp ${rightDebug}/zmk.uf2 "$out/glove80_stock_rh_debug.uf2"
  cp ${leftDebug}/zmk.kconfig "$out/left-debug.kconfig"
  cp ${rightDebug}/zmk.kconfig "$out/right-debug.kconfig"
  # Verify the left remains the central, the right a peripheral, and
  # the two debug builds expose USB serial logging.
  grep -qx 'CONFIG_ZMK_SPLIT_ROLE_CENTRAL=y' "$out/left-debug.kconfig"
  grep -qx '# CONFIG_ZMK_SPLIT_ROLE_CENTRAL is not set' "$out/right-debug.kconfig"
  grep -qx 'CONFIG_ZMK_USB_LOGGING=y' "$out/left-debug.kconfig"
  grep -qx 'CONFIG_ZMK_USB_LOGGING=y' "$out/right-debug.kconfig"
''
