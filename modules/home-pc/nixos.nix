{
  inputs,
  hostname,
  username,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.home-manager
    ./disks.nix
  ];

  nix.settings.trusted-users = [
    "root"
    username
  ];
  hyprland.enable = false;
  niri.enable = true;
  gnome.enable = true;

  networking.hostName = "home-pc";

  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs hostname;
    };
    users.${username} = {
      home.username = username;
      home.homeDirectory = "/home/${username}";
      imports = [
        inputs.nix-index-database.homeModules.default
        { programs.nix-index-database.comma.enable = true; }
        # Lutris is a flatpak: without this, picking a folder on /data hands it a
        # /run/user/*/doc portal path, where Wine prefix creation fails.
        {
          home.file.".local/share/flatpak/overrides/net.lutris.Lutris".text = ''
            [Context]
            filesystems=/data/Lutris
          '';
        }
        inputs.stylix.homeModules.stylix

        ../home-manager/nvim.nix
        ../home-manager/vimrc.nix

        ../home-manager/browser.nix
        ../home-manager/dconf.nix
        ../home-manager/git.nix
        ../home-manager/niri.nix

        ../home-manager/noctalia.nix

        ../home-manager/shell.nix
        ../home-manager/theme.nix
        ../home-manager/stylix.nix
        ../home-manager/ghostty.nix
        ../home-manager/tmux.nix
        ../home-manager/claude-code.nix
        ../generic/home.nix

        ../home-manager/work.nix

        # Basic modules
        ../home-manager/packages.nix
      ]
      ++ [
      ];
    };
  };
}
