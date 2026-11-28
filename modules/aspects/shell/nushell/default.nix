{
  flake.aspects.shell._.nushell = {
    nixos = _: {
      hanekokoro.nixos.preservation.user.directories = [
        ".local/share/nushell"
      ];
    };
    homeManager =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        programs.nushell = {
          enable = true;
          loadSessionVariables = true;
          settings = {
            show_banner = false;
            completions.external = {
              enable = true;
              max_results = 200;
            };
            table.mode = "frameless";
            history = {
              file_format = "sqlite";
              path = "${config.xdg.dataHome}/nushell/";
            };
          };
          plugins = [
            pkgs.nushellPlugins.formats
            pkgs.nushellPlugins.query
          ];
          extraConfig =
            let
              git-aliases = pkgs.fetchFromGitHub {
                owner = "KamilKleina";
                repo = "git-aliases.nu";
                rev = "4786e8ba87a68950be816c21c11dbe38a1bca4ca";
                hash = "sha256-5UEZp5I+8QMB35m50uzyo7Swj2N/n30jypmSj48vMEw=";
              };
            in
            ''
              overlay use ${git-aliases}/git-aliases.nu

              source ${./config.nu}
            '';
          shellAliases = {
            ls = lib.mkForce "ls";
            l = lib.mkForce "ls";
            du = lib.mkForce "du";
          };
          environmentVariables = {
            GPG_TTY = lib.hm.nushell.mkNushellInline "(tty)";
          };
        };
      };
  };
}
