#!/usr/bin/env bash
# Sets shit how I like in macOS.
#
# To find other settings:
#   $ defaults read > a
# Then change the setting:
#   $ defaults read > b
#   $ diff a b
#
# Another option is inspecting file changes in real time:
#   $ sudo opensnoop -n cfprefsd
#
# The original idea (and a couple settings) were grabbed from:
#   https://github.com/mathiasbynens/dotfiles/blob/main/.macos

sudoplz -k -r "the macOS defaults" || exit 1

# PlistBuddy for the values defaults can't reach: nested below a top-level key.
# plist_set [sudo] <plist> <:key:path> <type> <value> sets one, adding the key
# and any dict above it that a fresh Mac doesn't have yet.
plist_set() {
  local as=() parent="" key keys
  if [ "$1" = sudo ]; then as=(sudo); shift; fi
  local plist=$1 path=$2 type=$3 value=$4
  "${as[@]}" /usr/libexec/PlistBuddy -c "Set ${path} ${value}" "${plist}" 2> /dev/null && return
  IFS=: read -ra keys <<< "${path#:}"
  for key in "${keys[@]:0:${#keys[@]}-1}"; do
    parent+=":${key}"
    "${as[@]}" /usr/libexec/PlistBuddy -c "Print ${parent}" "${plist}" > /dev/null 2>&1 ||
      "${as[@]}" /usr/libexec/PlistBuddy -c "Add ${parent} dict" "${plist}"
  done
  "${as[@]}" /usr/libexec/PlistBuddy -c "Add ${path} ${type} ${value}" "${plist}"
}


# -----------------------------------------------------------------------------
# General & UI/UX
# -----------------------------------------------------------------------------

# Name the Mac: ComputerName for Sharing and AirDrop, LocalHostName for Bonjour
# (oBook.local), HostName for the shell. A set HostName also keeps a network's
# DHCP from renaming the Mac.
sudo scutil --set ComputerName "oBook"
sudo scutil --set LocalHostName "oBook"
sudo scutil --set HostName "oBook"

# Set sleep delay on charger (-c) and on battery (-b) in minutes
sudo pmset -c sleep 1
sudo pmset -b sleep 1

# Set display sleep delay in minutes
sudo pmset -c displaysleep 60
sudo pmset -b displaysleep 3

# Slightly dim the display when on battery
sudo pmset -b lessbright 1

# Set sidebar icon size to medium
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 2

# Show scrollbars only when scrolling
# Possible values: `WhenScrolling`, `Automatic` and `Always`
defaults write NSGlobalDomain AppleShowScrollBars -string "WhenScrolling"

# Expand save panel by default
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Disable "Resume" (automatic re-open) for native apps
defaults write -g NSQuitAlwaysKeepsWindows -bool false

# Hide the guest account
sudo defaults write /Library/Preferences/com.apple.loginwindow GuestEnabled -bool false


# -----------------------------------------------------------------------------
# Screen
# -----------------------------------------------------------------------------

# Keep the Apple logo on the lid dark (MacBook Pro with PROLED XDR display).
# Undo: sudo defaults delete com.apple.CoreBrightness LEBacklightMode
sudo defaults write com.apple.CoreBrightness LEBacklightMode -int 0

# Night Shift: on from sunset to sunrise. Turning it on or off by hand is left
# to Control Center. The file is edited behind root's cfprefsd, which holds it
# since the write above so both daemons restart at the end to read the edit.
currentUserUID=$(dscl . -read /Users/"$(whoami)"/ GeneratedUID) # Get the GeneratedUID for the current user
currentUserUID=$(echo $currentUserUID | cut -d' ' -f2) # Remove the "GeneratedUID: " part
currentUserUID="CBUser-"$currentUserUID # Append the prefix
plist_set sudo /private/var/root/Library/Preferences/com.apple.CoreBrightness.plist \
  ":${currentUserUID}:CBBlueReductionStatus:BlueReductionMode" integer 1

# Save screenshots to the desktop
defaults write com.apple.screencapture location -string "${HOME}/Desktop"

# Save screenshots in PNG format (other options: BMP, GIF, JPG, PDF, TIFF)
defaults write com.apple.screencapture type -string "png"


# -----------------------------------------------------------------------------
# Trackpad, mouse, keyboard, touchbar, etc.
# -----------------------------------------------------------------------------

# Trackpad: Set tracking speed
defaults write -g com.apple.trackpad.scaling -float 0.875

# Make sure "natural" scrolling is enabled
defaults write -g com.apple.swipescrolldirection -bool true

# Enable Tab in modal dialogs
defaults write -g AppleKeyboardUIMode -int 2

# Enable press-and-hold for keys instead of key repeat
defaults write -g ApplePressAndHoldEnabled -bool true

# Set a decently fast keyboard repeat rate
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 25

# Map Caps Lock to Escape on the built-in keyboard (as done via System Settings →
# Keyboard → Modifier Keys). The key is per keyboard: <vendor>-<product>-0, and
# the built-in one is 0-0-0. The values are 0x700000039 (Caps Lock) and
# 0x700000029 (Escape), written in decimal.
defaults -currentHost write -g com.apple.keyboard.modifiermapping.0-0-0 -array \
  '<dict>
    <key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer>
    <key>HIDKeyboardModifierMappingDst</key><integer>30064771113</integer>
  </dict>'

# Set language and text formats
defaults write -g AppleLanguages -array "en-US" "es-CH" "fr-CH"
defaults write -g AppleLocale -string "en_US@rg=chzzzz"
defaults write -g AppleMeasurementUnits -string "Centimeters"
defaults write -g AppleMetricUnits -bool true

# Spelling picks the language automatically: NSPreferredSpellServers stays unset

# Disable auto-correct, smart quotes and dashes
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false

# Shortcuts: Move left a space with Cmd-Alt-[
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:79:enabled true" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:79:value:parameters:0 integer 91" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:79:value:parameters:1 integer 33" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:79:value:parameters:2 integer 1572864" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:80:enabled true" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:80:value:parameters:0 integer 91" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:80:value:parameters:1 integer 33" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:80:value:parameters:2 integer 1703936" ~/Library/Preferences/com.apple.symbolichotkeys.plist

# Shortcuts: Move right a space with Cmd-Alt-]
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:81:enabled true" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:81:value:parameters:0 integer 93" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:81:value:parameters:1 integer 30" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:81:value:parameters:2 integer 1572864" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:82:enabled true" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:82:value:parameters:0 integer 93" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:82:value:parameters:1 integer 30" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:82:value:parameters:2 integer 1703936" ~/Library/Preferences/com.apple.symbolichotkeys.plist

# Shortcuts: Move to main space with Cmd-Alt-\
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:118:enabled true" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:118:value:parameters:0 integer 92" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:118:value:parameters:1 integer 42" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:118:value:parameters:2 integer 1572864" ~/Library/Preferences/com.apple.symbolichotkeys.plist

# Shortcuts: Disable "Turn Dock Hiding On/Off"
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:52:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
# Shortcuts: Disable "Change the way Tab moves focus"
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:13:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
# Shortcuts: Disable "Show Mission Control"
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:32:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:34:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
# Shortcuts: Disable "Application windows"
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:33:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:35:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
# Shortcuts: Disable "Show Desktop"
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:36:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:37:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
# Shortcuts: Disable accessibility shortcuts
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:59:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist
/usr/libexec/PlistBuddy -c "Set AppleSymbolicHotKeys:162:enabled false" ~/Library/Preferences/com.apple.symbolichotkeys.plist

# Use the custom keyboard layout as the only one: the whole list is written,
# so the official layout goes and a rerun adds no copy
defaults write com.apple.HIToolbox AppleEnabledInputSources -array \
  '<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>5591</integer><key>KeyboardLayout Name</key><string>US-ES International</string></dict>' \
  '<dict><key>Bundle ID</key><string>com.apple.CharacterPaletteIM</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>' \
  '<dict><key>Bundle ID</key><string>com.apple.PressAndHold</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>'
defaults write com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID -string \
  'org.sil.ukelele.keyboardlayout.custom-keyboard.us-esinternational'

# Disable emoji suggestions
sudo defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist emoji_enhancements -dict-add Enabled -bool NO

# -----------------------------------------------------------------------------
# Dock and spaces
# -----------------------------------------------------------------------------

# Set the icon size of Dock items
defaults write com.apple.dock tilesize -float 75

# Enable Dock magnification
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -float 80

# Change minimize/maximize window effect
defaults write com.apple.dock mineffect -string "scale"

# Minimize windows into their application’s icon
defaults write com.apple.dock minimize-to-application -bool true

# Show indicator lights for open applications in the Dock
defaults write com.apple.dock show-process-indicators -bool true

# Don’t automatically rearrange Spaces based on most recent use
defaults write com.apple.dock mru-spaces -bool false

# Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true

# Enable App Exposé, show desktop and Mission Control gestures
defaults write com.apple.dock showAppExposeGestureEnabled -bool true
defaults write com.apple.dock showDesktopGestureEnabled -bool true
defaults write com.apple.dock showMissionControlGestureEnabled -bool true

# Disable the Launchpad gesture (pinch with thumb and three fingers)
defaults write com.apple.dock showLaunchpadGestureEnabled -bool false

# Display Downloads as a stack and view it as a fan
# Other values for displayas: 1 (Folder), 0 (Stack)
#                  showas: 1 (Fan), 2 (Grid),  3 (List), 0 (Automatic)
dock=~/Library/Preferences/com.apple.dock.plist
plist_set "${dock}" :persistent-others:0:tile-data:displayas integer 0
plist_set "${dock}" :persistent-others:0:tile-data:showas integer 1


# -----------------------------------------------------------------------------
# Finder
# -----------------------------------------------------------------------------

# Set home folder as the default location for new Finder windows
# For other paths, use e.g. `file://${HOME}/Desktop/` and `PfDe`
defaults write com.apple.finder NewWindowTarget -string "PfHm"

# Don't show icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowMountedServersOnDesktop -bool false
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false

# Show all filename extensions
defaults write -g AppleShowAllExtensions -bool true

# Keep folders on top
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# When performing a search, search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable the warning when changing a file extension
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# Avoid creating .DS_Store files on network volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Keep view settings for icons as default on the desktop, in other icon views and
# in Open/Save dialogs
finder=~/Library/Preferences/com.apple.finder.plist
for view in DesktopViewSettings StandardViewSettings FK_StandardViewSettings; do
  plist_set "${finder}" ":${view}:IconViewSettings:gridSpacing" real 54
  plist_set "${finder}" ":${view}:IconViewSettings:iconSize" real 64
  plist_set "${finder}" ":${view}:IconViewSettings:textSize" real 12
done

# Arrange icons by kind on the desktop, and not at all in other icon views and
# in Open/Save dialogs
plist_set "${finder}" :DesktopViewSettings:IconViewSettings:arrangeBy string kind
plist_set "${finder}" :StandardViewSettings:IconViewSettings:arrangeBy string none
plist_set "${finder}" :FK_StandardViewSettings:IconViewSettings:arrangeBy string none

# Use column view in all Finder windows by default
# Four-letter codes for the other view modes: `icnv`, `Nlsv`, `clmv`, `Flwv`
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

# Sort files by name in column view
plist_set "${finder}" :StandardViewOptions:ColumnViewOptions:ArrangeBy string dnam

# Expand the following File Info panes:
# “More Info”, “Open with”, and “Sharing & Permissions”
defaults write com.apple.finder FXInfoPanesExpanded -dict-add \
  MetaData -bool true \
  OpenWith -bool true \
  Privileges -bool true

# Sidebar: Don't show tags
defaults write com.apple.finder ShowRecentTags -bool false

# Toolbar: Set a very minimal toolbar
/usr/libexec/PlistBuddy -c "Delete 'NSToolbar Configuration Browser':'TB Item Identifiers'" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers' array" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':0 string com.apple.finder.BACK" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':1 string com.apple.finder.SWCH" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':2 string NSToolbarSpaceItem" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':3 string com.apple.finder.ARNG" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':4 string com.apple.finder.NFLD" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':5 string NSToolbarSpaceItem" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':6 string NSToolbarSpaceItem" ~/Library/Preferences/com.apple.finder.plist
/usr/libexec/PlistBuddy -c "Add 'NSToolbar Configuration Browser':'TB Item Identifiers':7 string com.apple.finder.SRCH" ~/Library/Preferences/com.apple.finder.plist


# -----------------------------------------------------------------------------
# Spotlight
# -----------------------------------------------------------------------------

# Change the order of search results and disable Spotlight suggestions
spotlight_item() { # <name> <true|false>
  printf '<dict><key>enabled</key><%s/><key>name</key><string>%s</string></dict>' "$2" "$1"
}
defaults write com.apple.spotlight orderedItems -array \
  "$(spotlight_item APPLICATIONS true)" \
  "$(spotlight_item MENU_SPOTLIGHT_SUGGESTIONS false)" \
  "$(spotlight_item MENU_CONVERSION true)" \
  "$(spotlight_item MENU_EXPRESSION true)" \
  "$(spotlight_item MENU_DEFINITION true)" \
  "$(spotlight_item SYSTEM_PREFS true)" \
  "$(spotlight_item DOCUMENTS true)" \
  "$(spotlight_item DIRECTORIES true)" \
  "$(spotlight_item PRESENTATIONS true)" \
  "$(spotlight_item SPREADSHEETS true)" \
  "$(spotlight_item PDF true)" \
  "$(spotlight_item MESSAGES true)" \
  "$(spotlight_item CONTACT true)" \
  "$(spotlight_item EVENT_TODO true)" \
  "$(spotlight_item IMAGES true)" \
  "$(spotlight_item BOOKMARKS true)" \
  "$(spotlight_item MUSIC true)" \
  "$(spotlight_item MOVIES true)" \
  "$(spotlight_item FONTS true)" \
  "$(spotlight_item MENU_OTHER true)"


# -----------------------------------------------------------------------------
# # Kill affected applications
# -----------------------------------------------------------------------------

sudo killall cfprefsd corebrightnessd
for app in "Dock" "Finder"; do
  killall "${app}" > /dev/null 2>&1
done

echo "Done. Note that some of these changes require a logout/restart to take effect."
