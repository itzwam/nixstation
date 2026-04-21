{ lib, ...}: {
  home.stateVersion = lib.mkDefault "24.11";
  imports = [ ./shell.nix ];
}
