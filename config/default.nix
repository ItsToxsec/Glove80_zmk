{ pkgs ? import <nixpkgs> {}
, firmware ? import ../src {}
}:

# Dongle branch: compile XIAO and Pro Micro OLED central variants, the
# original XIAO central, both Glove80 peripherals and settings-reset images.
import ./xiao-dongle.nix { inherit pkgs firmware; }
