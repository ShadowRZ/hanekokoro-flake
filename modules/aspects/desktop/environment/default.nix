{
  flake.aspects.desktop._.environment.nixos =
    { pkgs, ... }:
    {
      environment = {
        systemPackages = with pkgs; [
          adw-gtk3
          wl-clipboard
          numix-icon-theme-circle
        ];
      };

      services.gvfs.enable = true;

      users.users.shadowrz = {
        packages = with pkgs; [
          # keep-sorted start
          abiword
          crychic
          d-spy # D-Spy
          fractal
          gimp3 # GIMP 3
          gnumeric
          inkscape # Inkscape
          nix-kotone.blender-bin.blender_5_3 # Blender 5.3.* (Binary)
          pika-backup
          # keep-sorted end
        ];
      };

      programs.gpu-screen-recorder.enable = true;

      hanekokoro.nixos.preservation.user.directories = [
        {
          directory = ".ssh";
          mode = "0700";
        }

        # keep-sorted start
        ".config/GIMP"
        ".config/abiword"
        ".config/blender"
        ".config/borg"
        ".config/chromium"
        ".config/crychic.moe"
        ".config/dconf"
        ".config/godot"
        ".config/inkscape"
        ".config/pika-backup"
        ".config/quodlibet"
        ".local/share/applications"
        ".local/share/crychic.moe"
        ".local/share/fonts"
        ".local/share/fractal"
        ".local/share/godot"
        ".local/share/pki"
        ".local/state/crychic.moe"
        "Desktop"
        "Documents"
        "Downloads"
        "Music"
        "Pictures"
        "Projects"
        "Public"
        "Templates"
        "Videos"
        # keep-sorted end
      ];
    };

  flake.aspects.desktop._.environment.homeManager =
    { pkgs, ... }:
    {
      systemd.user.sessionVariables.QT_SCALE_FACTOR_ROUNDING_POLICY = "RoundPreferFloor";
      home.sessionVariables.QT_SCALE_FACTOR_ROUNDING_POLICY = "RoundPreferFloor";
      services.gpg-agent.pinentry.package = pkgs.pinentry-curses;

      xdg.userDirs = {
        enable = true;
        setSessionVariables = false;
      };
    };
}
