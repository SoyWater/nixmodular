{ inputs, ... }:
{
  flake.nixosModules.legionDisko =
    { ... }:
    let
      btrfsOptions = [ "compress=zstd" "noatime" ];
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      disko.devices.disk.main = {
        type = "disk";
        device = "/dev/disk/by-id/nvme-SAMSUNG_MZAL81T0HFLB-00BL2_S7R9NF0Y200163";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              priority = 1;
              size = "2G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                extraArgs = [ "-n" "NIXBOOT" ];
                mountpoint = "/boot";
                mountOptions = [ "fmask=0077" "dmask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" "-L" "NIXOS" "--csum" "xxhash" ];
                subvolumes = {
                  "/@" = {
                    mountpoint = "/";
                    mountOptions = btrfsOptions;
                  };
                  "/@home" = {
                    mountpoint = "/home";
                    mountOptions = btrfsOptions;
                  };
                  "/@nix" = {
                    mountpoint = "/nix";
                    mountOptions = btrfsOptions;
                  };
                  "/@log" = {
                    mountpoint = "/var/log";
                    mountOptions = btrfsOptions;
                  };

                  # Nested under @home so snapper's /home snapshots skip them.
                  "/@home/.snapshots" = { };
                  "/@home/soywater/.cache" = { };
                  "/@home/soywater/.local/share/containers" = { };
                };
              };
            };
          };
        };
      };
    };
}
