{
  config,
  pkgs,
  inputs,
  ...
}:
{
  home.packages = with pkgs; [
    xwayland-satellite # xwayland support
  ];
  programs.niri = {
    settings = {
      input = {
        focus-follows-mouse.enable = true;
        focus-follows-mouse.max-scroll-amount = "0%";
        keyboard.xkb.layout = "us, ru";
        keyboard.xkb.options = "grp:win_space_toggle,compose:ralt";
        keyboard.repeat-delay = 200;
        keyboard.repeat-rate = 35;
        workspace-auto-back-and-forth = true;
      };
      binds = {
        "Mod+A".action.spawn-sh =
          "niri msg action focus-column-right && niri msg action move-column-left && niri msg action focus-window-previous";

        "Mod+Return".action.spawn = "ghostty";
        "Mod+Tab".action.spawn-sh = "noctalia msg panel-toggle launcher";
        "Mod+Q" = {
          repeat = false;
          action.close-window = [ ];
        };
        "Mod+W" = {
          repeat = false;
          action.toggle-window-floating = [ ];
        };
        "Mod+Shift+W" = {
          repeat = false;
          action.switch-preset-window-height = [ ];
        };
        "Mod+F" = {
          repeat = false;
          action.maximize-column = [ ];
        };
        "Mod+Shift+F" = {
          repeat = false;
          action.fullscreen-window = [ ];
        };
        "Mod+Ctrl+F" = {
          repeat = false;
          action.expand-column-to-available-width = [ ];
        };
        "Mod+B" = {
          repeat = false;
          action.expand-column-to-available-width = [ ];
        };
        "Mod+G" = {
          action.switch-preset-column-width = [ ];
        };
        "Mod+P" = {
          repeat = false;
          action.center-column = [ ];
        };
        "Mod+Shift+P" = {
          action.center-visible-columns = [ ];
        };

        "Mod+S" = {
          repeat = false;
          action.toggle-overview = [ ];
        };

        "Mod+Shift+S" = {
          repeat = false;
          action.screenshot = {
          };
        };

        "Mod+T" = {
          repeat = false;
          action.toggle-overview = {
          };
        };
        # Window Management
        "Mod+Left".action.focus-column-or-monitor-left = [ ];
        "Mod+Right".action.focus-column-or-monitor-right = [ ];
        "Mod+Up".action.focus-window-or-workspace-up = [ ];
        "Mod+Down".action.focus-window-or-workspace-down = [ ];
        "Mod+H".action.focus-column-or-monitor-left = [ ];
        "Mod+L".action.focus-column-or-monitor-right = [ ];
        "Mod+K".action.focus-window-or-workspace-up = [ ];
        "Mod+J".action.focus-window-or-workspace-down = [ ];

        "Mod+Ctrl+K".action.set-column-width = "-10%";
        "Mod+Ctrl+J".action.set-column-width = "+10%";
        "Mod+Ctrl+Shift+K".action.set-window-height = "-10%";
        "Mod+Ctrl+Shift+J".action.set-window-height = "+10%";

        "Mod+Shift+Left".action.move-column-left-or-to-monitor-left = [ ];
        "Mod+Shift+Right".action.move-column-right-or-to-monitor-right = [ ];
        "Mod+Shift+Up".action.move-window-up-or-to-workspace-up = [ ];
        "Mod+Shift+Down".action.move-window-down-or-to-workspace-down = [ ];
        "Mod+Shift+H".action.move-column-left-or-to-monitor-left = [ ];
        "Mod+Shift+L".action.move-column-right-or-to-monitor-right = [ ];
        "Mod+Shift+K".action.move-window-up-or-to-workspace-up = [ ];
        "Mod+Shift+J".action.move-window-down-or-to-workspace-down = [ ];

        # Mouse bindings
        "Mod+WheelScrollDown" = {
          cooldown-ms = 150;
          action.focus-workspace-down = [ ];
        };
        "Mod+WheelScrollUp" = {
          cooldown-ms = 150;
          action.focus-workspace-up = [ ];
        };
        "Mod+Shift+WheelScrollDown" = {
          cooldown-ms = 150;
          action.focus-column-right = [ ];
        };
        "Mod+Shift+WheelScrollUp" = {
          cooldown-ms = 150;
          action.focus-column-left = [ ];
        };
      };
      spawn-at-startup = [
        { argv = [ "noctalia" ]; }
      ];
      hotkey-overlay = {
        skip-at-startup = true;
      };
      layout = {
        background-color = "transparent";
        preset-column-widths = [
          { proportion = 1. / 3.; }
          { proportion = 1. / 2.; }
          { proportion = 2. / 3.; }
          { proportion = 1. / 1.; }
        ];
        focus-ring = {
          width = 1.5;
          active.gradient = {
            from = "#fffefe";
            to = "#6b6c71";
          };
        };
      };
      window-rules = [
        {
          matches = [
            {
              app-id = ''^org\.gnome\.Nautilus$'';
            }
          ];
          open-floating = true;
          # Both width and height must be set: GTK4 ignores xdg_toplevel.configure
          # when either dimension is 0 and falls back to Nautilus's saved dconf size.
          default-column-width.proportion = 0.35;
          default-window-height.proportion = 0.5;
          opacity = 0.95;
        }
        {
          matches = [
            {
              app-id = "steam";
              title = ''^notificationtoasts_\d+_desktop$'';
            }
          ];
          open-floating = true;
          open-focused = false;
          default-floating-position = {
            x = 10;
            y = 10;
            relative-to = "bottom-right";
          };
        }
        {
          matches = [
            {
              app-id = "com.mitchellh.ghostty";
            }
          ];
          open-maximized = true;
        }
        {
          matches = [
            {
              app-id = "^zen";
            }
          ];
          excludes = [
            {
              title = "Little Zen$";
            }
          ];
          open-maximized = true;
        }
        {
          matches = [
            {
              app-id = "^zen";
              title = "Little Zen$";
            }
          ];
          open-floating = true;
          default-column-width.proportion = 0.45;
          default-window-height.proportion = 0.6;
        }
        {
          matches = [
            {
              app-id = "^cairn$";
            }
          ];
          open-floating = true;
          open-focused = false;
        }
        # Wayland clients can't place themselves, and niri has no KWin-style
        # "remember last position" for floating windows -- so each Cairn
        # widget gets a fixed spot by title, or they'd all open centered.
        # Titles come straight from Cairn's QML sources (src/cairn/ui/qml/).
        # Starting layout, nudge x/y per block to taste:
        {
          matches = [ { title = ''r#"^Cairn · deck$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 20;
            relative-to = "bottom-right";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · secrets$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 220;
            relative-to = "bottom-right";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · adversaire$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 20;
            relative-to = "top-left";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · main adverse$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 300;
            relative-to = "top-left";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · compteurs$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 20;
            relative-to = "top-right";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · chrono$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 200;
            relative-to = "top-right";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · mes dégâts$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 20;
            relative-to = "bottom-left";
          };
        }
        {
          matches = [ { title = ''r#"^Cairn · dégâts adverses$"#''; } ];
          default-floating-position = {
            x = 20;
            y = 170;
            relative-to = "bottom-left";
          };
        }
        {
          geometry-corner-radius = {
            bottom-left = 20.0;
            bottom-right = 20.0;
            top-left = 20.0;
            top-right = 20.0;
          };
          clip-to-geometry = true;
        }
      ];
      layer-rules = [
        {
          matches = [
            {
              namespace = "^noctalia-overview";
            }
          ];
          place-within-backdrop = true;
        }
      ];
      debug = {
        honor-xdg-activation-with-invalid-serial = [ ];
      };
      prefer-no-csd = true;
      gestures = {
        hot-corners.enable = false;
      };
    };
  };
}
