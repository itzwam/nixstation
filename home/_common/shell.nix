{ ... }:
{
  programs.nix-index = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
  };

  programs.bash = {
    enable = true;
    bashrcExtra = ''
      1psock() {
        [ $# -ge 1 ] || set -- echo "$SSH_AUTH_SOCK"
        ( set -x; env SSH_AUTH_SOCK=$(readlink -f ~toinux/.1password/agent.sock) $@; )
      }
    '';
  };
}
