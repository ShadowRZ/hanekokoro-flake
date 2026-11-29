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
        programs.carapace.enableNushellIntegration = lib.mkForce false;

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

              let fish_completer = {|place|
                  ^${lib.getExe pkgs.fish} --command $"complete '--do-complete=($place.command | str replace --all "'" "\\'" | str join ' ')'"
                  | from tsv --flexible --noheaders
                  | rename value description
                  | update value {|row|
                    let value = $row.value
                    let need_quote = ['\' ',' '[' ']' '(' ')' ' ' '\t' "'" '"' "`"] | any {$in in $value}
                    if ($need_quote and ($value | path exists)) {
                      let expanded_path = if ($value starts-with '~') {$value | path expand --no-symlink} else {$value}
                      $'"($expanded_path | str replace --all "\"" "\\\"")"'
                    } else {$value}
                  }
              }

              let carapace_completer = {|place|
                  CARAPACE_LENIENT=1 ^${lib.getExe config.programs.carapace.finalPackage} $place.command.0 nushell ...$place.command | from json
              }

              # This completer will use carapace by default
              let external_completer = {|place|
                  match $place.command.0 {
                      # carapace completions are incorrect for nu
                      nu => $fish_completer
                      # fish completes commits and branch names in a nicer way
                      git => $fish_completer
                      _ => $carapace_completer
                  } | do $in $place
              }

              $env.config.completions.external.completer = $external_completer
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
