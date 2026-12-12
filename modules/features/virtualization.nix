{
  flake.nixosModules.virtualization =
    { pkgs, ... }:
    let
      # Android Emulator for T3 Code's Device panel. AVDs live in ~/.android/avd.
      androidSdk =
        (pkgs.androidenv.composeAndroidPackages {
          platformVersions = [ "35" ];
          includeEmulator = true;
          includeSystemImages = true;
          systemImageTypes = [ "google_apis_playstore" ];
          abiVersions = [ "x86_64" ];
        }).androidsdk;
      androidHome = "${androidSdk}/libexec/android-sdk";
    in
    {
      nixpkgs.config.android_sdk.accept_license = true;

      environment.systemPackages = with pkgs; [
        wl-clipboard
      ];

      environment.sessionVariables = {
        ANDROID_HOME = androidHome;
        ANDROID_SDK_ROOT = androidHome;
      };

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
