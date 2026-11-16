{
  flake.aspects.hardware._.gpu._.nvidia.nixos =
    { config, ... }:
    {
      hardware = {
        nvidia = {
          package = config.boot.kernelPackages.nvidiaPackages.mkDriver {
            version = "620.70.06";
            sha256_64bit = "sha256-KRGOOr0IwHVZvMo9nHYjjQOUkK8DYqLlvPy+cgSv1LE=";
            sha256_aarch64 = "sha256-P6ZaknHg3eKk5YxJZcOIhaAqOkKszcsm/IF0EGB/PgM=";
            openSha256 = "sha256-dV8vzniUl3UJoG2Q3KdoUJigLRuQeTniUfB670gb1Mw=";
            settingsSha256 = "sha256-CFBRmXFJ9eAf5BRlHMBolahz1Pshr9giI7zcZC29oZ8=";
            persistencedSha256 = "sha256-FpGzhArrvR1nEt8lKDzNEnbvHvGP36gL1dINvpDAkpA=";
          };
          open = true;
          nvidiaSettings = false;
          powerManagement = {
            enable = true;
            finegrained = true;
          };
        };
      };

      boot.kernelParams = [
        "nvidia.NVreg_TemporaryFilePath=/var/tmp"
      ];

      services.xserver.videoDrivers = [ "nvidia" ];

      hanekokoro.nixos.allowedUnfreePredicates = [ "nvidia-x11" ];
    };
}
