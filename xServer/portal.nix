{...}: {
  xdg.portal = {
    enable = true;
    # extraPortals = with pkgs; [ xdg-desktop-portal-kde ];
    xdgOpenUsePortal = true;

    # config = {
    #   cinnamon = {
    #     default = [
    #       "xapp"
    #       "gtk"
    #     ];
    #   };
    #   pantheon = {
    #     default = [
    #       "pantheon"
    #       "gtk"
    #     ];
    #     "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    #   };
    #   common = {
    #     default = [ "gtk" ];
    #   };
    # };
  };
}
