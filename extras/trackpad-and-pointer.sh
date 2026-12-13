#!/bin/bash
# Optional comfort settings (run as your normal user, no sudo), then log out and back in:
#   - tap to click, double-tap-and-drag, three-finger drag (Mission Control / desktop swipes move to four fingers)
#   - 1.5x larger pointer
# Undo: System Settings > Accessibility > Pointer Control > Trackpad Options, and Accessibility > Display > Pointer size.
set -e
for d in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write $d Clicking -bool true
  defaults write $d Dragging -bool true
  defaults write $d DragLock -bool false
  defaults write $d TrackpadThreeFingerDrag -bool true
  defaults write $d TrackpadThreeFingerVertSwipeGesture -int 0
  defaults write $d TrackpadThreeFingerHorizSwipeGesture -int 0
  defaults write $d TrackpadFourFingerVertSwipeGesture -int 2
  defaults write $d TrackpadFourFingerHorizSwipeGesture -int 2
done
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
defaults write com.apple.universalaccess mouseDriverCursorSize -float 1.5
killall Dock 2>/dev/null || true
echo "Done. Log out and back in to apply everything."
