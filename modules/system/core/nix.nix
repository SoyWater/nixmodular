{ inputs, moduleWithSystem, ... }:
{
  flake.nixosModules.coreNix = moduleWithSystem ({ config, pkgs, ... }:
  let
    nsf = pkgs.writeShellApplication {
      name = "nsf";
      runtimeInputs = [ pkgs.nh ];
      text = ''
        exec nh os switch "$@"
      '';
    };
  in
  {
    imports = [ inputs.nix-index-database.nixosModules.nix-index ];

    environment.systemPackages = [ nsf ];

    programs.nh = {
      enable = true;
      flake = "/home/soywater/nixconfigs";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 30d --keep 5";
      };
    };

    programs.comma.enable = true;
    programs.nix-index-database.comma.enable = true;

    nix = {
      extraOptions = ''
        connect-timeout = 5
        log-lines = 50
        min-free = 128000000
        max-free = 1000000000
        fallback = true
      '';
      settings = {
        auto-optimise-store = true;
        warn-dirty = false;
        experimental-features = [ "nix-command" "flakes" ];
        extra-substituters = [
          "https://noctalia.cachix.org"
          "https://aseipp-nix-cache.freetls.fastly.net?priority=30"
          "https://cache.numtide.com?priority=30"
          "https://nix-community.cachix.org?priority=35"
        ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        ];
      };
    };

    nixpkgs = {
      config.allowUnfree = true;
    };

    _module.args.packages = config.packages;
  });
}
