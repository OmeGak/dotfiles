# Nix's profile: its installer adds it to /etc/zshrc, which macOS updates
# overwrite. Its guard is exported so a shell whose PATH was rebuilt since
# would skip it: cleared first
if [[ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  unset __ETC_PROFILE_NIX_SOURCED
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
