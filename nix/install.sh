#!/usr/bin/env bash
# Installs Nix with the NixOS community's installer when there is none
# (.dot/docs/adr/0002), and checks macOS still lets its daemon run

installer='https://channels.nixos.org/nix-latest/nix-installer'
# The store's root, which the tests fake
root=${DOT_NIX_ROOT:-/nix}

# Background Task Management can block a LaunchDaemon from an unidentified
# developer, as Nix's are: Login Items names them after what they run
# (diskutil, sh). No script can allow them
blocked() {
  pprint info-error "macOS blocks Nix's daemons"
  pprint text "In Login Items, switch on 'diskutil' and any 'sh' that is off, then run again"
  open "x-apple.systempreferences:com.apple.LoginItems-Settings.extension"
  exit 1
}

if [[ ! -e ${root} ]]; then
  # Nothing else needs Nix so a run without root skips it rather than fail
  sudoplz -r "Nix's store volume and daemon" || exit 0
  if ! script=$(curl -fsSL "${installer}"); then
    pprint info-error "Couldn't fetch Nix's installer"
    exit 1
  fi
  prun "Installing Nix" sh -c "${script}" nix-installer install --no-confirm || exit 1
elif [[ -z $(ls -A "${root}") ]]; then
  # A daemon mounts the store's volume: an empty root is a blocked one, or
  # what a removed Nix left behind when the volume is gone
  if diskutil info "Nix Store" &> /dev/null; then
    blocked
  fi
  pprint info-error "Not installed: an old Nix's files are in the way"
  pprint text "Remove them, reboot, run again"
  exit 1
elif [[ ! -e ${root}/receipt.json ]]; then
  # Another installer's: rerunning one over a store fails, and can't repair it
  pprint info-ok "Installed by another installer: left alone"
  exit 0
fi

if ! "${root}/var/nix/profiles/default/bin/nix" --extra-experimental-features nix-command store info &> /dev/null; then
  blocked
fi

exit 0
