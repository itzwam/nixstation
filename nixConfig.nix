{ config, lib, pkgs, sources, ... }: 
let 
  garbageCollector = {
    preStart = let
      default = 10; # TODO: Find a better way to do it

      generations = builtins.toString (
        if config.boot.loader.systemd-boot.enable then
          config.boot.loader.systemd-boot.configurationLimit
        else if config.boot.loader.grub.enable then
          config.boot.loader.grub.configurationLimit
        else if config.boot.loader.generic-extlinux-compatible.enable then
          config.boot.loader.generic-extlinux-compatible.configurationLimit
        else
          default
      );
    in
    "/run/current-system/sw/bin/nix-env --delete-generations +${generations} --profile /nix/var/nix/profiles/system";

    postStop = "/nix/var/nix/profiles/system/bin/switch-to-configuration boot";
  };
in
{
  # Nix Options
  systemd.services.nix-gc = { inherit (garbageCollector) preStart postStop; };
  systemd.services.nix-daemon.serviceConfig.Slice = "-.slice";
  environment.variables.NIX_REMOTE = "daemon";

  nix = {
    package = pkgs.lix;
    settings = {
      auto-optimise-store = true;
    };
    channel.enable = false;

    daemonIOSchedClass = lib.mkDefault "idle";
    daemonCPUSchedPolicy = lib.mkDefault "idle";

    gc = {
      automatic = true; # TODO: Implement static N generations
      dates = "daily";
    };
    extraOptions = ''
      experimental-features = nix-command flakes
    '';

    nixPath = [
      "nixpkgs=${sources.nixpkgs}"
      "unstable=${sources.unstable}"
      "nixos-config=/etc/nixos/configuration.nix"
      # "/nix/var/nix/profiles/per-user/root/channels" # No channels anymore
    ];
  };
  nix.settings.nix-path = config.nix.nixPath;
}
