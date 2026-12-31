{
  pkgs,
  lib,
  config,
  ...
}:
{
  home = {
    sessionVariables.BROWSER = "zen-beta";
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen-beta.desktop";
      "text/xml" = "zen-beta.desktop";
      "application/xhtml+xml" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
      "application/x-xpinstall" = "zen-beta.desktop";
      "application/pdf" = "zen-beta.desktop";
      "application/json" = "zen-beta.desktop";
    };
    # zen-beta.desktop does not list application/pdf (or json/xpinstall) in its
    # MimeType=, so without Added Associations GIO/xdg-desktop-portal omit Zen
    # from registered/recommended handlers for PDF files.
    associations.added = {
      "application/pdf" = "zen-beta.desktop";
      "application/json" = "zen-beta.desktop";
      "application/x-xpinstall" = "zen-beta.desktop";
    };
  };

  xdg.desktopEntries."gnome-control-center" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    name = "GNOME Control Center";
    comment = "GNOME control center";
    icon = "gnome";
    exec = "gnome-control-center";
  };

  programs.chromium = {
    enable = true;
  };
  programs.firefox = {
    enable = true;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
    profiles.default = {
      name = "Default";
      settings = {
        "browser.tabs.loadInBackground" = true;
        "widget.gtk.rounded-bottom-corners.enabled" = true;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "svg.context-properties.content.enabled" = true;
      };
    };
  };
}
