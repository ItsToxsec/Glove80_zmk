{ pkgs ? import <nixpkgs> {}
, firmware ? import ../src {}
}:

# Dongle branch: compile the XIAO central with or without OLED,
# both Glove80 peripherals and settings-reset images.
import ./xiao-dongle.nix { inherit pkgs firmware; }
