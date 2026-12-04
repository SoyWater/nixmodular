{
  flake.nixosModules.virtualization =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        wl-clipboard
      ];

      virtualisation = {
        docker = {
          enable = true;
          autoPrune = {
            enable = true;
            dates = "weekly";
            flags = [
              "--volumes"
              "--all"
            ];
          };
          daemon.settings.features.cdi = true;
          enableNvidia = true;
        };

        # Rootless containers next to Docker. Keep dockerCompat off while Docker is installed.
        podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };
      };

      hardware.nvidia-container-toolkit = {
        enable = true;
        suppressNvidiaDriverAssertion = true;
      };

      virtualisation.waydroid.enable = true;
      virtualisation.waydroid.package = pkgs.waydroid-nftables;
    };
}
