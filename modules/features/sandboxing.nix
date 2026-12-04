{
  flake.nixosModules.sandboxing =
    { pkgs, ... }:
    {
      # AppImages are not sandboxed; this only supplies the FHS compatibility
      # environment they need on NixOS and lets executable .AppImage files run directly.
      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override {
          extraPkgs = pkgs: [ pkgs.libayatana-appindicator ];
        };
      };

      services.flatpak.enable = true;

      # Make Flathub available system-wide for imperative Flatpak installs.
      # wait-online is disabled, so the first add can run before DNS works: retry until it does.
      systemd.services.flatpak-flathub = {
        wantedBy = [ "multi-user.target" ];
        path = [ pkgs.flatpak ];
        serviceConfig = {
          Type = "oneshot";
          Restart = "on-failure";
          RestartSec = "30s";
        };
        script = ''
          flatpak remotes --system --columns=name | grep -qx flathub && exit 0
          flatpak remote-add --system flathub \
            https://dl.flathub.org/repo/flathub.flatpakrepo
        '';
      };
    };
}
