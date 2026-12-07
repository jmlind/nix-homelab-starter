# Disk layout for the `example` host. nixos-anywhere ERASES this disk.
# Uncomment the block below. Replace `example` with your host name.
# Set `device` to the disk name from `lsblk` on the host, e.g. /dev/sda.
{ ... }: {
  # flake.modules.nixos.exampleDisk = {
  #   disko.devices.disk.main = {
  #     device = "/dev/sda";
  #     type = "disk";
  #     content = {
  #       type = "gpt";
  #       partitions = {
  #         # BIOS boot partition. Used by older machines.
  #         boot = {
  #           size = "1M";
  #           type = "EF02";
  #         };
  #         # EFI partition. Used by newer machines.
  #         esp = {
  #           size = "512M";
  #           type = "EF00";
  #           content = {
  #             type = "filesystem";
  #             format = "vfat";
  #             mountpoint = "/boot";
  #             mountOptions = [ "umask=0077" ];
  #           };
  #         };
  #         root = {
  #           size = "100%";
  #           content = {
  #             type = "filesystem";
  #             format = "ext4";
  #             mountpoint = "/";
  #           };
  #         };
  #       };
  #     };
  #   };
  # };
}
