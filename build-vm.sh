#!/usr/bin/env bash
# Build a VM of a host to test changes without touching real hardware.
# Usage: ./build-vm.sh <hostname>   then run ./result/bin/run-*-vm
set -euo pipefail
nix run nixpkgs#nixos-rebuild -- build-vm --flake ".#${1:?usage: $0 <hostname>}"
