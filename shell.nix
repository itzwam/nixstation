{}:
let
  sources = import ./npins;
  pkgs = import sources.nixpkgs {};
  inherit (pkgs) lib;
  nixPath = {
    nixpkgs = pkgs.path;
    nixos-config = "${builtins.toString ./.}/configuration.nix";
  };
in
  pkgs.mkShellNoCC ({
   packages = with pkgs; [
     lix
     npins
     nix-output-monitor
     nix-tree
   ];


    shellHook = ''
      renix() { 
        set -- ''${@:---help}; 
        if [[ $UID -ne 0 ]]; then 
          echo "sudoing"; 
          sudo nix-shell ${builtins.toString ./.}/shell.nix --run "renix $@"; 
          return $?; 
        fi; 
        nixos-rebuild $@; 
      } 
    '';

    NIX_PATH = lib.concatMapStringsSep ":" (x: "${x.name}=${x.value}") (lib.attrsToList nixPath);
  } // nixPath)
