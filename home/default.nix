{
  pkgs,
  pkgsUnstable,
  lib,
  config,
  sources,
  ...
}:
let
  filtered = lib.filterAttrs (
    n: v: v == "directory" && !lib.hasPrefix "_" n && builtins.pathExists (./. + "/${n}/default.nix")
  );
  users = filtered (builtins.readDir ./.);
in
{
  imports = [

  ];

  config =
    let
      userShells = {
        toinux = pkgsUnstable.nushell;
      };
    in
    {
      # Shells config
      users.users = lib.mapAttrs (_: shell: { inherit shell; }) userShells;
      environment.shells = let
        flatUserShells = lib.unique (lib.sort (p: q: lib.lessThan p.name q.name) (builtins.attrValues userShells));
      in
        (builtins.map (x: "/run/current-system/sw/bin/${builtins.baseNameOf (lib.getExe x)}") (builtins.filter (x: builtins.elem x flatUserShells) config.environment.systemPackages))
        ++ builtins.map (lib.getExe) flatUserShells;

      # User configs
      home-manager = {

        useUserPackages = true;
        useGlobalPkgs = true;

        backupFileExtension = "bak";
        extraSpecialArgs = { inherit sources; };
        users = lib.mapAttrs (name: _: import (./. + "/${name}")) users;
      };

    };
}
