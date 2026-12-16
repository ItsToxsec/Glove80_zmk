{ pkgs ? import <nixpkgs> {}
, firmware ? import ../src {}
}:

# Dongle branch: compile XIAO central, two Glove80 BLE peripherals,
# and three settings-reset images. Keep main branch unchanged.
import ./xiao-dongle.nix { inherit pkgs firmware; }
