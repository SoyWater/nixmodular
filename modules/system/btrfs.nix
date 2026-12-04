{ ... }:
{
  flake.nixosModules.btrfs =
    { pkgs, ... }:
    {
      services.btrfs.autoScrub = {
        enable = true;
        interval = "monthly";
        fileSystems = [ "/" ];
      };

      # Hourly /home snapshots in /home/.snapshots (a subvolume created by disko).
      services.snapper.configs.home = {
        SUBVOLUME = "/home";
        ALLOW_USERS = [ "soywater" ];
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = 24;
        TIMELINE_LIMIT_DAILY = 7;
        TIMELINE_LIMIT_WEEKLY = 4;
        TIMELINE_LIMIT_MONTHLY = 0;
        TIMELINE_LIMIT_YEARLY = 0;
      };

      # VM disk images fragment badly under copy-on-write.
      systemd.tmpfiles.rules = [ "h /var/lib/libvirt/images - - - - +C" ];

      environment.systemPackages = with pkgs; [
        compsize
        btdu
        btrfs-assistant
      ];
    };
}
