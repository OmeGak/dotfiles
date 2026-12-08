#!/usr/bin/env bash

# Wire the herdr plugins on every run: herdr keeps a copy of each manifest.
# Not "linking", which is dot link's word for a symlink
for plugin in "$DOT"/agents/dotagents/herdr/plugins/*/; do
  try prun "Wiring herdr plugin $(basename "${plugin}")" herdr plugin link "${plugin%/}"
done

# Link the shared Claude setup (skills, rules, settings) from dotagents; it
# writes Claude Code's managed settings as root when they change, so root
# is asked for only then
if "$DOT/agents/dotagents/dotagents" install laptop --check ||
  sudoplz -r "Claude Code's managed settings"; then
  try prun "Installing dotagents" "$DOT/agents/dotagents/dotagents" install laptop
fi

# peon-ping's banners come from agentbox, which macOS lets post only once
# allowed, and forgets when a rebuild changes the app's code hash. No script
# can allow it, and posting is the only sure test: one banner per build, the
# state file keeping the hash of the last build that could post
app="$(brew --prefix terminal-notifier-agentbox 2>/dev/null)/agentbox.app"
if [[ -d ${app} ]]; then
  # Without a hash, it checks on every run
  cdhash=$(codesign -dv --verbose=4 "${app}" 2>&1 | sed -n 's/^CDHash=//p')
  state=${XDG_STATE_HOME:-$HOME/.local/state}/peon-ping/notifier-cdhash
  if [[ -z ${cdhash} || $(cat "${state}" 2>/dev/null) != "${cdhash}" ]]; then
    if terminal-notifier -title dotfiles -message "agentbox can post notifications" &>/dev/null; then
      if [[ -n ${cdhash} ]]; then
        mkdir -p "$(dirname "${state}")"
        echo "${cdhash}" > "${state}"
      fi
    else
      pprint info-warn "Notifications are off for agentbox (peon-ping's banners)"
      pprint text "Allow it in System Settings → Notifications → agentbox (now open)"
      open "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
    fi
  fi
fi
