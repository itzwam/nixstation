#! /usr/bin/env -S nix run -f
let
  sources = import ../npins;
  pkgs = import sources.nixpkgs {};
  inherit (pkgs) lib;

  inherit (import "${sources.nixpkgs}/nixos" { configuration = ../configuration.nix; }) config;
in
  pkgs.writeShellApplication {
    name = "refind-install.sh";

    runtimeInputs = with pkgs; [ refind sbctl sbsigntool efibootmgr ];

    text = let lanzaConf = config.boot.lanzaboote; shim = pkgs.shim-unsigned; in ''
      set -euo pipefail
      set -x
      
      if [[ ! -d "${lanzaConf.pkiBundle}" ]]; then
        sbctl create-keys -d ${lanzaConf.pkiBundle} -e ${lanzaConf.pkiBundle}/keys
      fi

      REFINDDIR="/boot/EFI/refind"
      refind-install
      mkdir -vp "$REFINDDIR/themes"

      THEMENAME="rEFInd-chalkboard"
      THEMEDIR="$REFINDDIR/themes/$THEMENAME"
      THEMEURL="https://github.com/AliciaTransmuted/''${THEMENAME}.git"
      if [[ ! -d "$THEMEDIR" ]]; then
        git clone "$THEMEURL" "$THEMEDIR"
      fi

      _sign() { ${lib.getExe' pkgs.sbsigntool "sbsign"} --key '${lanzaConf.privateKeyFile}' --cert '${lanzaConf.publicKeyFile}' "$@"; return $?; }
      find "$REFINDDIR/" -name '*.efi' | while read -r f; do
        if _sign "$f"; then
          mv -v "$f" "$f.unsigned"
          mv -v "$f.signed" "$f"
        fi
      done 

      mkdir -vp /boot/EFI/tools
      _sign ${shim}/share/shim/${shim.mokManagerTarget} --out /boot/EFI/tools/MokManager.efi
    '';
  }
