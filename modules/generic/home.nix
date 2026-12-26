{ config, pkgs, ... }:
let
  # GUI password prompt for sudo when there's no TTY (e.g. Claude Code's Bash
  # tool). sudo falls back to SUDO_ASKPASS automatically if no terminal exists.
  sudoAskpass = pkgs.writeShellScript "sudo-askpass" ''
    exec ${pkgs.zenity}/bin/zenity --password --title="sudo" "$@"
  '';
in
{
  news.display = "show";

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    warn-dirty = false;
  };

  home = {
    sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      QT_XCB_GL_INTEGRATION = "none"; # kde-connect
      SUDO_ASKPASS = "${sudoAskpass}";
      NIXPKGS_ALLOW_UNFREE = "1";
      NIXPKGS_ALLOW_INSECURE = "1";
      BAT_THEME = "cyberdream";
      GOPATH = "${config.home.homeDirectory}/.local/share/go";
      GOMODCACHE = "${config.home.homeDirectory}/.cache/go/pkg/mod";
    };

    sessionPath = [ "$HOME/.local/bin" ];
  };

  gtk.gtk3.bookmarks =
    let
      home = config.home.homeDirectory;
    in
    [
      "file://${home}/Documents"
      "file://${home}/Music"
      "file://${home}/Pictures"
      "file://${home}/Videos"
      "file://${home}/Downloads"
      "file://${home}/Desktop"
      "file://${home}/Work"
      "file://${home}/.config Config"
    ];

  programs.home-manager.enable = true;
  home.stateVersion = "24.05";
}
