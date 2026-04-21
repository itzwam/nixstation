{ lib, pkgs, ... }: {
  imports = [
    ./plasma6.nix
    ./portal.nix
  ];

  boot.plymouth = {
    enable = true;
    # theme = ""; 
  };

  # system.activationScripts = {
  #   cinnamon-restart.text = let
  #     loginctl = lib.getExe' pkgs.systemd "loginctl";
  #     machinectl = lib.getExe' pkgs.systemd "machinectl";
  #     awk = lib.getExe pkgs.gawk;
  #   in ''
  #     for i in $(${loginctl} --no-legend list-sessions | ${awk} '$4!="-"{print $1}'); do
  #       [[ "$(${loginctl} show-session --value -p Type "$i")" == "x11" ]] || continue;
  #       echo "Restarting Cinnamon Desktop for session $i"
  #       if ! ${machinectl} shell --quiet --uid $(${loginctl} show-session --value -p User "$i") .host ${lib.getExe' pkgs.dbus "dbus-send"} --session --type=method_call --print-reply --dest=org.Cinnamon  /org/Cinnamon org.Cinnamon.Eval string:'global.reexec_self()'; then
  #         echo "Cinnamon restart failed";
  #       fi
  #     done
  #   '';
  # };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable automatic login for the user.
  services.displayManager.autoLogin = {
    enable = true;
    user = "toinux";
  };

  # Keyboard RGB
  services.g810-led = {
    enable = true;
    earlySetup = true;
    profile = ''
      # Login profile by groups keys
      
      r 1 ffffff
      r 2 ffffff
      r 3 ffffff
      r 4 00ff00
      r 5 0000ff
      
      c # Commit changes

    '';
  };
}
