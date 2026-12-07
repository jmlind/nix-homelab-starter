# CLAUDE.md

NixOS flake using the **dendritic pattern**. The user is new to Nix. Explain
changes in plain words. Make small changes.
You run on the user's workstation, a separate device from the homelab host.
Never deploy or run commands that change a live host unless the user asks.
Install (one time, ERASES the disk):
`nix run github:nix-community/nixos-anywhere -- --flake path:.#<host> --generate-hardware-config nixos-facter modules/hosts/<host>/facter.json --target-host nixos@<ip>`.
Never run nixos-anywhere against an installed host.
Deploy (each change after install):
`nix run nixpkgs#nixos-rebuild -- switch --flake .#<host> --target-host root@<ip> --build-host root@<ip>`.

## How it works

`flake.nix` only bootstraps. `import-tree` loads every `.nix` file under
`modules/`. Each file is a `flake-parts` module that writes into shared
options. Adding a file wires it in. Do not add central lists.

- **Features**: `modules/features/<name>.nix`. One feature per file. Defines
  `flake.modules.nixos.<name>`. See `hello.nix`.
- **Hosts**: `modules/hosts/<host>/`.
  - `default.nix` builds `flake.nixosConfigurations.<host>`.
  - `configuration.nix` defines `flake.nixosModules.<host>Configuration`:
    imports features by name and sets host values.
  - `disk.nix` defines `flake.modules.nixos.<host>Disk`: the disko layout.
  - `facter.json` is the hardware report from the install. Do not edit it.
    `hardware.facter.reportPath` reads it. Do not add a
    `hardware-configuration.nix`.
- The `example` host ships fully commented out. Uncomment it to use it.

## Add a feature

1. Copy `modules/features/hello.nix` to `modules/features/<name>.nix`.
2. Rename `hello` to `<name>` in the file.
3. Put NixOS options inside the module function.
4. Add `<name>` to the `imports` list in the host's `configuration.nix`.
5. Run `git add` on new files. Nix ignores untracked files in a git repo.
6. Run `nix flake check --no-build`. Then `./build-vm.sh <host>` for risky changes.

## Rules

- File name equals feature name. Use lowercase with hyphens.
- Keep features independent and single-purpose.
- A feature that needs another feature imports it by name in its own module
  (`imports = [ self.modules.nixos.other ];`, with `self` in the file's outer
  arguments). Import a feature only once per host: these modules have no key,
  so a double import declares its options twice. If two features share a
  dependency, let the host import it.
- Feature options go under `options.<name>` inside the feature. Set values in
  the host.
- Shared facts used by many files (addresses, domain names) go in one
  flake-level attribute, such as `flake.homelabHosts` in
  `modules/network.nix`. Declare it as a plain attribute set in its own file.
- Never commit secrets, passwords, or private keys. Public SSH keys are fine.
  For secrets, add [sops-nix](https://github.com/Mic92/sops-nix) as a
  feature and an input in `flake.nix`.
- Never change `system.stateVersion` after first install.
- Find options at https://search.nixos.org/options before inventing any.
- Format with `nixfmt` if available.

## Verify

- `nix flake check --no-build` evaluates all hosts.
- `nix build .#nixosConfigurations.<host>.config.system.build.toplevel` builds.
- `./build-vm.sh <host>` builds a VM to try the change safely.
