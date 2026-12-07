{
  description = "NixOS homelab starter: dendritic flake-parts layout";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    import-tree.url = "github:vic/import-tree";
    # Partitions and formats disks from Nix. nixos-anywhere uses it at install.
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        # Declares flake.modules.<class>.<name> as a mergeable option.
        # Every feature and host file relies on it.
        inputs.flake-parts.flakeModules.modules
        # Imports every .nix file under ./modules. Add a file, it is wired in.
        (inputs.import-tree ./modules)
      ];

      # Systems for flake-level outputs. NixOS hosts do not need this.
      systems = [ "x86_64-linux" "aarch64-linux" ];
    };
}
