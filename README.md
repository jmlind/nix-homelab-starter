# nix-homelab-starter

This repo is a start point for a NixOS homelab.
It is for people who know little about Nix.
You need basic hardware and an LLM agent, such as Claude Code.

## Terms

Each term has one meaning in this repo.

| Term | Meaning |
| --- | --- |
| Workstation | Your laptop or desktop. You edit this repo here. |
| Host | The homelab computer. It runs NixOS. |
| Feature | One file that adds one capability to a host. |
| Module | A Nix file that sets NixOS options. Features and host files are modules. |
| Flake | The Nix project format. `flake.nix` is the entry file. |
| Install | Erase the host disk and put NixOS on it. You do this one time. |
| Deploy | Send a changed configuration to a running host. |

## Start: person

Do the steps in order. Do not skip a part.

### Before you start

You need:

- A workstation with Git and Nix. Linux or macOS. On Windows, use [WSL](https://learn.microsoft.com/windows/wsl/install).
- Nix on the workstation. Install it from [nixos.org/download](https://nixos.org/download/#download-nix).
- One host: an x86-64 PC with at least 2 GB of RAM.
- A network cable. Connect the host to the same network as the workstation. Wi-Fi does not work for the install.
- A USB drive of at least 2 GB.

The workstation and the host are two separate devices.
You never edit this repo on the host.

**WARNING: The install erases the full host disk.**
The host can run Windows, macOS, or Linux before the install.
The install removes that system and all its files.
Copy your files from the host first.

Apple Silicon Macs (M1 and newer) cannot be the host.
Intel Macs can be the host.

### Part 1: Prepare the repo (workstation)

1. Click **Use this template** on GitHub to copy this repo.
2. Clone your copy on the workstation.
3. Make an SSH key if you have none: `ssh-keygen -t ed25519`. Push Enter at each question.

### Part 2: Start the installer (host)

1. On the workstation, download the [NixOS minimal ISO](https://nixos.org/download/#nixos-iso) for x86-64.
2. Write the ISO to the USB drive. Use [Etcher](https://etcher.balena.io/).
3. Put the USB drive in the host. Start the host from the USB drive.
   To do this, push the boot-menu key while the host starts. The key is often F12, F11, F8, or Esc.
4. Wait for the `nixos@nixos` prompt.
5. Type `passwd`. Type a temporary password two times.
6. Type `ip -4 addr`. Write down the address after `inet` that does not start with `127`.
7. Type `lsblk`. Write down the name of the disk to erase. Example: `sda` or `nvme0n1`.

Keep the host on. Do the next parts on the workstation.

### Part 3: Describe the host (workstation)

1. Rename the folder `modules/hosts/example/` to your host name. Use lowercase letters.
2. In the three files in that folder, replace `example` with your host name.
3. In the same files, remove the `# ` at the start of each commented line.
4. In `disk.nix`, set `device` to `/dev/` plus the disk name from Part 2. Example: `/dev/sda`.
5. Show your public key: `cat ~/.ssh/id_ed25519.pub`.
6. Paste the key into `configuration.nix`, between quotes, in `authorizedKeys.keys`.
7. Run `git add -A`. Nix ignores files that Git does not track.
8. Run `nix flake check --no-build`. Fix each error.

### Part 4: Install (workstation)

1. Copy your key to the installer. Use the temporary password from Part 2:
   ```
   ssh-copy-id nixos@<host-ip>
   ```
2. Run the install. Replace `<host>` and `<host-ip>`:
   ```
   nix run github:nix-community/nixos-anywhere -- \
     --flake path:.#<host> \
     --generate-hardware-config nixos-facter modules/hosts/<host>/facter.json \
     --target-host nixos@<host-ip>
   ```
3. Wait for the command to end. The host restarts from its disk.
4. Remove the USB drive from the host.
5. Save the hardware report:
   ```
   git add modules/hosts/<host>/facter.json
   git commit -m "Install <host>"
   ```
6. Test the host: `ssh root@<host-ip> hello`. The message from `hello.nix` shows.

The install reads the hardware of the host.
It writes the result to `facter.json`.
NixOS uses that file to select drivers.

## Add a feature: person

Do all steps on the workstation.
Tell your agent what you want. For example: "Add Jellyfin."
The agent reads `CLAUDE.md` and writes the feature file.
Do these steps after the agent finishes.

1. Read the change. Ask the agent about each line that you do not understand.
2. Run `nix flake check --no-build`.
3. Deploy the change:
   ```
   nix run nixpkgs#nixos-rebuild -- switch --flake .#<host> \
     --target-host root@<host-ip> --build-host root@<host-ip>
   ```
4. Commit the change with Git.

Do not run nixos-anywhere again. It erases the disk.
Use nixos-anywhere one time, to install. Use `nixos-rebuild` for each change after that.

## How the repo works

The repo uses the dendritic pattern.
Each `.nix` file in `modules/` is a small module.
`flake.nix` loads all of them with `import-tree`.
You add a file. The file joins the system.
You do not edit a central list.

```
flake.nix                           Loads every file in modules/.
modules/features/hello.nix          Example feature: hello world.
modules/hosts/example/              Host that is commented out. Copy it.
  default.nix                       Builds the host.
  configuration.nix                 Lists features. Sets host values.
  disk.nix                          Disk layout. The install uses it.
  facter.json                       Hardware report. The install writes it.
CLAUDE.md                           Rules for the agent.
build-vm.sh                         Tests a host in a virtual machine.
```

## Start: agent

You run on the workstation. You do not run on the host.

1. Read `CLAUDE.md` before you change any file.
2. Read `modules/features/hello.nix`. It shows the feature format.
3. Read `configuration.nix` of the target host.
4. Use plain words when you explain changes. The user is new to Nix.
5. Make small changes. Make one change for each request.
6. Do not deploy unless the user asks.
   Never run nixos-anywhere on an installed host. It erases the disk.
7. Do not write secrets, passwords, or private keys in any file.
8. Do not edit `facter.json`. The install writes it.

## Add a feature: agent

1. Copy `modules/features/hello.nix` to `modules/features/<name>.nix`.
2. Replace `hello` with `<name>` in the file.
3. Find each option at [search.nixos.org/options](https://search.nixos.org/options). Do not guess option names.
4. Put the options inside the module function.
5. Add `<name>` to `imports` in the host `configuration.nix`.
6. Run `git add` on each new file.
7. Run `nix flake check --no-build`.
8. Tell the user what you changed. Give the deploy command from "Add a feature: person".

## Rules

- Use lowercase and hyphens for file names. The file name equals the feature name.
- Make each feature do one job.
- Do not import one feature twice in the same host. The host then declares the options twice.
- Put shared values, such as IP addresses, in one flake-level attribute.
- Do not change `system.stateVersion` after the first install.
- Do not commit private keys. Public SSH keys are safe.

## Test

Run all commands on the workstation.

| Command | Result |
| --- | --- |
| `nix flake check --no-build` | Evaluates all hosts. Finds errors. Builds nothing. |
| `nix build .#nixosConfigurations.<host>.config.system.build.toplevel` | Builds the host. Does not apply it. Needs a Linux workstation, or a remote builder. |
| `./build-vm.sh <host>` | Builds a virtual machine. Needs a Linux workstation. Does not use `disk.nix`. |

## If something fails

- **"Path is not tracked by Git"**: run `git add` on the file.
- **"option does not exist"**: check the option name at search.nixos.org.
- **"Permission denied (publickey)"**: make sure your public key is in `configuration.nix`. Deploy again.
- **"REMOTE HOST IDENTIFICATION HAS CHANGED"** after the install: this is normal. Run `ssh-keygen -R <host-ip>`.
- **The install fails before the disk is erased**: fix the error. Run Part 4 again.
- **Error after a deploy**: run `ssh root@<host-ip> nixos-rebuild switch --rollback`.
- **You cannot reach the host after a deploy**: connect a keyboard and screen to the host. Choose the previous generation in the boot menu.

## Learn more

- [NixOS manual](https://nixos.org/manual/nixos/stable/)
- [flake-parts](https://flake.parts)
- [Dendritic pattern](https://github.com/mightyiam/dendritic)
- [nixos-anywhere](https://github.com/nix-community/nixos-anywhere)
- [disko](https://github.com/nix-community/disko)
