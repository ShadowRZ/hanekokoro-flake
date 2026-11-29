{
  flake.aspects.shell = {
    nixos = _: {
      hanekokoro.nixos.preservation.user = {
        directories = [
          ".config/carapace"
          ".local/share/zoxide"
        ];
        files = [
          ".config/nushell/history.txt"
        ];
      };

      environment.pathsToLink = [
        # Fish completions
        "/share/fish/vendor_completions.d"
        # Zsh
        "/share/zsh"
        # Bash
        "/share/bash-completion"
      ];
    };
    homeManager = { pkgs, ... }: {
      programs.aria2.enable = true;
      programs.ripgrep.enable = true;
      programs.jq.enable = true;
      programs.fd.enable = true;
      programs.yt-dlp.enable = true;
      programs.zoxide.enable = true;

      home.shellAliases = {
        df = "df -h";
        du = "du -h";
        grep = "grep --color=auto";
        ls = "ls -h --group-directories-first --color=auto";

        chmod = "chmod --preserve-root -v";
        chown = "chown --preserve-root -v";

        ll = "ls -l";
        l = "ll -A";
        la = "ls -a";
      };

      programs.carapace = {
        enable = true;
        environment = {
          CARAPACE_BRIDGES = "zsh,fish,bash";
          CARAPACE_MATCH = true;
        };
        extraPackages = [
          pkgs.zsh
          pkgs.fish
          pkgs.bashInteractive
        ];
      };
    };
  };
}
