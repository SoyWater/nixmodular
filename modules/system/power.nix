{ ... }:
{
  flake.nixosModules.power = { lib, pkgs, ... }: {
    powerManagement.enable = true;

    services.thermald.enable = true;
    services.tlp = {
      enable = true;
      settings = {
        # IdeaPad driver only takes 0/1: 1 turns on conservation mode, which
        # the firmware caps at about 80%. `sudo tlp fullcharge` overrides it once.
        STOP_CHARGE_THRESH_BAT0 = 1;
        DEVICES_TO_ENABLE_ON_STARTUP = "bluetooth";
      };
    };
    services.power-profiles-daemon.enable = lib.mkForce false;

    # Battery state over D-Bus, used by Noctalia's battery widget.
    services.upower = {
      enable = true;
      # No disk swap (see memory.nix), so hibernate and hybrid sleep are unavailable.
      criticalPowerAction = "PowerOff";
    };
    services.fstrim.enable = true;

    environment.systemPackages = [ pkgs.powertop ];
  };
}
