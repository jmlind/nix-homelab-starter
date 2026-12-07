# Host settings and feature list for the `example` host.
# Uncomment the block below. Replace `example` everywhere with your host name.
{ self, inputs, ... }: {
  # flake.nixosModules.exampleConfiguration = { lib, ... }: {
  #   imports = [
  #     inputs.disko.nixosModules.disko
  #     self.modules.nixos.exampleDisk
  #   ]
  #   ++ (with self.modules.nixos; [
  #     # One line per feature. The name is the one after
  #     # `flake.modules.nixos.` in modules/features/<file>.nix.
  #     hello
  #   ]);
  #
  #   networking.hostName = "example";
  #   time.timeZone = "UTC";
  #
  #   # Hardware report. nixos-anywhere writes facter.json during install.
  #   # Before install, the file does not exist and this line does nothing.
  #   hardware.facter.reportPath =
  #     lib.mkIf (builtins.pathExists ./facter.json) ./facter.json;
  #   nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  #
  #   # Works on BIOS and UEFI. disko sets the boot disk.
  #   boot.loader.grub = {
  #     enable = true;
  #     efiSupport = true;
  #     efiInstallAsRemovable = true;
  #   };
  #
  #   # Remote login with your key only. No passwords.
  #   services.openssh = {
  #     enable = true;
  #     settings.PasswordAuthentication = false;
  #     settings.PermitRootLogin = "prohibit-password";
  #   };
  #   users.users.root.openssh.authorizedKeys.keys = [
  #     # Paste the output of `cat ~/.ssh/id_ed25519.pub` here, in quotes.
  #     # "ssh-ed25519 AAAA... you@laptop"
  #   ];
  #
  #   nix.settings.experimental-features = [ "nix-command" "flakes" ];
  #
  #   # NixOS release at first install. Never change it later.
  #   system.stateVersion = "26.11";
  # };
}
