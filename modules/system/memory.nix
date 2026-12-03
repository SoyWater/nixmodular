{ ... }:
{
  flake.nixosModules.memory = {
    # Compressed swap in RAM. No disk swap, so no hibernation.
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
      priority = 100;
    };

    # Tuning for zram: swapping to RAM is cheap, so swap earlier and read one page at a time.
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.page-cluster" = 0;
    };

    # Kill the offending user process under memory pressure instead of freezing the desktop.
    systemd.oomd.enableUserSlices = true;
  };
}
