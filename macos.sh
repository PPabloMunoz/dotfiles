#!/usr/bin/env bash
# macOS defaults — coding essentials + Finder/Dock.
# Idempotent: safe to re-run. Some settings need logout/restart to apply.
set -euo pipefail

[ "$(uname -s)" = "Darwin" ] || { echo "macOS only" >&2; exit 1; }

echo "Applying macOS defaults…"

# --- Typing / keyboard (coding) ---
# Disable press-and-hold accents (get special chars via Option key instead)
defaults write -g ApplePressAndHoldEnabled -bool false
# Fast key repeat, short delay before it kicks in
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
# No auto-capitalisation / spelling correction while coding
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
# Expand save/print dialogs by default
defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults write -g PMPrintingExpandedStateForPrint -bool true

# --- Trackpad: tap to click ---
defaults write com.apple.AppleMultitouchTrackpad Clicking -int 1
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1

# --- Finder ---
defaults write -g AppleShowAllExtensions -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv" # list view
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
# Don't litter network/USB drives with .DS_Store
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# --- Dock ---
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

# --- Screenshots ---
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# --- Mission Control: single Spaces space across displays (AeroSpace friendly) ---
defaults write com.apple.spaces span-displays -bool true

killall Finder >/dev/null 2>&1 || true
killall Dock >/dev/null 2>&1 || true

echo "Done. Log out/in for all settings to take effect."
