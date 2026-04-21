{ lib, config, pkgs, ... }: {
  # Enable the Cinnamon Desktop Environment.
  services.xserver.displayManager.lightdm = {
    enable = true;

    extraSeatDefaults =
      let
        xrandrScript = pkgs.writeShellScriptBin "xrandr.sh" ''
	    for mon in $(${pkgs.xorg.xrandr}/bin/xrandr --listmonitors | ${pkgs.gawk}/bin/awk 'NR>1 {print $NF}'); do
                ${pkgs.xorg.xrandr}/bin/xrandr \
          	--output $mon \
			--mode 1280x720 --pos 0x0 --rotate normal
	    done
        '';
      in
      "display-setup-script=${xrandrScript}/bin/xrandr.sh";
  };
  services.xserver.desktopManager.cinnamon.enable = true;
  services.cinnamon.apps.enable = true;
}
