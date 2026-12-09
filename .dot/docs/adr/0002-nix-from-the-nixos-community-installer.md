# Nix from the NixOS community's installer, as a topic

The nix topic installs Nix with the installer the NixOS community and the
Nix team maintain (NixOS/nix-installer, from
`channels.nixos.org/nix-latest`), unattended with `install --no-confirm`,
only when there is no `/nix`. It installs upstream Nix with a receipt at
`/nix/receipt.json`, which its own `uninstall` and `repair` read. A `/nix`
without that receipt came from another installer and is left alone:
rerunning one over a store fails at the volume's keychain step.

Nix stays a topic, not part of the core: nothing in the dotfiles installs
through it yet, and its daemon needs a hand to allow it under Login Items,
which a fresh Mac's unattended setup can't give. It moves into `.dot/`
when it drives packages, with the planned move to Nix.

## Considered options

- **Determinate Systems' installer**: the one this installer was forked
  from, rejected because it installs only Determinate Nix, their own
  distribution, since 2026.
- **The scripted installer** (`nixos.org/nix/install --daemon`): no
  documented unattended mode, and removing it is a manual job of fstab,
  `synthetic.conf` and `diskutil`.
