# The smallest possible feature: a hello world.
#
# Copy this file to start a new feature. Rename `hello` below and the file.
# Nothing else needs wiring: import-tree loads every .nix file in modules/.
# A host turns the feature on by listing its name in `imports`.
{
  flake.modules.nixos.hello = { pkgs, ... }: {
    # Installs the `hello` command. Run `hello` on the host to test.
    environment.systemPackages = [ pkgs.hello ];

    # Prints a message at login.
    users.motd = "Hello from the hello feature.";
  };
}
