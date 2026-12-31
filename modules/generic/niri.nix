{
  inputs,
  config,
  pkgs,
  lib,
  username,
  ...
}:
{
  options.niri = {
    enable = lib.mkEnableOption "Niri";
  };

  imports = [ inputs.niri.nixosModules.niri ];
  config = lib.mkIf config.niri.enable {
    programs.niri = {
      enable = true;
      # nixpkgs' recipe with niri's main branch: niri-flake's recipe still asks
      # for libdisplay-info_0_2, which nixpkgs removed.
      package = pkgs.niri.overrideAttrs (old: {
        version = "unstable-${inputs.niri.inputs.niri-unstable.shortRev}";
        src = inputs.niri.inputs.niri-unstable;
        cargoDeps = pkgs.rustPlatform.importCargoLock {
          lockFile = "${inputs.niri.inputs.niri-unstable}/Cargo.lock";
          allowBuiltinFetchGit = true;
        };
        env = old.env // {
          NIRI_BUILD_COMMIT = inputs.niri.inputs.niri-unstable.shortRev;
        };
        # The version check expects the release number.
        doInstallCheck = false;
      });
    };
    systemd.user.services.niri-flake-polkit.enable = false;

    # Fix services starting before niri-session
    systemd.user.services.xdg-desktop-portal = {
      after = [ "xdg-desktop-autostart.target" ];
      # The portal's default PATH is only coreutils & co. GIO drops .desktop
      # entries whose Exec binary isn't on PATH, so without this OpenURI sees
      # no browser and shows "No Apps Available" for every link.
      path = [
        "/run/current-system/sw"
        "/etc/profiles/per-user/${username}"
      ];
    };

    systemd.user.services.xdg-desktop-portal-gtk = {
      after = [ "xdg-desktop-autostart.target" ];
      path = [
        "/run/current-system/sw"
        "/etc/profiles/per-user/${username}"
      ];
    };

    systemd.user.services.xdg-desktop-portal-gnome = {
      after = [ "xdg-desktop-autostart.target" ];
      path = [
        "/run/current-system/sw"
        "/etc/profiles/per-user/${username}"
      ];
    };

    systemd.user.services.niri-flake-polkit = {
      after = [ "xdg-desktop-autostart.target" ];
    };

    environment.sessionVariables = {
      XDG_CURRENT_DESKTOP = "niri";
      XDG_SESSION_TYPE = "wayland";
      XDG_SESSION_DESKTOP = "niri";
      GDK_BACKEND = "wayland";
    };
    environment.systemPackages = [
      pkgs.xdg-desktop-portal-gtk
    ];
    xdg.portal = {
      enable = true;
      config.niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Access" = "gtk";
        "org.freedesktop.impl.portal.Notification" = "gtk";
        "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
        "org.freedesktop.impl.portal.FileChooser" = "gtk";
        "org.freedesktop.impl.portal.ScreenCast" = "gnome";
        "org.freedesktop.portal.ScreenCast" = "gnome";
      };

      # # wlroots backend (THIS is what gives ScreenCast)
      # gtk.enable = true;

      # GTK portal for file pickers etc (optional but recommended)
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
      ];
    };
  };
}
