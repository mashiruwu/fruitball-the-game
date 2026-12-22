#!/bin/bash
# Draws the App Store images (iPhone 6.9", 1320 x 2868) from the photos capture.sh took.
# Usage: compose.sh <screens-dir> <out-dir>
# Builds for Mac Catalyst so the stickers are the game's own UIKit drawings (FruitArt, PlayerArt).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; game="$here/../../jugglingfruits"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
# What GameScene.swift needs from the rest of the app, as no-ops.
cat > "$work/Stubs.swift" <<'SWIFT'
enum ScreenshotMode { static let scene: String? = nil; static var isOn: Bool { false } }
enum SoundEffect { case kick, perfect, splat, fruitChange, coin, tap }
final class SFX { static let shared = SFX(); func play(_ effect: SoundEffect, volume: Float = 1) {} }
final class GameService { static let shared = GameService(); func submitScore(_ score: Int, ids: [String], completion: @escaping () -> Void) { completion() } }
SWIFT
sdk="$(xcrun --show-sdk-path --sdk macosx)"; ios="$sdk/System/iOSSupport"
xcrun swiftc -parse-as-library -O -target arm64-apple-ios17.0-macabi -sdk "$sdk" \
  -Fsystem "$ios/System/Library/Frameworks" -I "$ios/usr/lib/swift" -L "$ios/usr/lib/swift" \
  "$here/Artwork.swift" "$game/GameScene.swift" "$work/Stubs.swift" -o "$work/compose"
"$work/compose" "$here/content.json" "$@"
