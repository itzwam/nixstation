{pkgsUnstable, pkgs, lib, ...}: {
  programs.vscode = {
    enable = true;
    program = pkgsUnstable.vscode;
  };
}
