{ ... }:
{
  flake.nixosModules.zram = {
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
    };

    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.watermark_boost_factor" = 0;
    };
  };
}
