#!/usr/bin/env bash
# Builds build/Avora.app. Set SIGN_IDENTITY to sign with a real certificate;
# the default ad-hoc signature makes macOS ask for permissions again after each rebuild.
# APP_STORE=1 builds the sandboxed copy for the Mac App Store instead, for Apple silicon and Intel,
# and wraps it in build/Avora.xcarchive, which Xcode signs and uploads.
set -euo pipefail

cd "$(dirname "$0")/.."
flags=(-c release)
app_store="${APP_STORE:-0}"
if [ "$app_store" = "1" ]; then
  # A build folder of its own, so the two copies never share compiled files.
  flags+=(--arch arm64 --arch x86_64 -Xswiftc -DAPP_STORE --scratch-path .build/app-store)
fi
swift build "${flags[@]}"

app="build/Avora.app"
resources="$app/Contents/Resources"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$resources"
cp "$(swift build "${flags[@]}" --show-bin-path)/Avora" "$app/Contents/MacOS/Avora"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/Brand/avoraTemplate.png Resources/Brand/avoraTemplate@2x.png Resources/Brand/AvoraMark.png "$resources/"
cp Resources/Fonts/Sora.ttf "$resources/"
cp Resources/Fonts/OFL.txt "$resources/Sora-OFL.txt"

iconset="build/AppIcon.iconset"
rm -rf "$iconset"
mkdir -p "$iconset"
icon() { cp "Resources/Brand/AppIcon/avora-icon-$1.png" "$iconset/$2.png"; }
icon 16 icon_16x16
icon 32 icon_16x16@2x
icon 32 icon_32x32
icon 64 icon_32x32@2x
icon 128 icon_128x128
icon 256 icon_128x128@2x
icon 256 icon_256x256
icon 512 icon_256x256@2x
icon 512 icon_512x512
icon 1024 icon_512x512@2x
iconutil --convert icns --output "$resources/AppIcon.icns" "$iconset"
rm -rf "$iconset"

if [ "$app_store" = "1" ]; then
  binary="$app/Contents/MacOS/Avora"
  archive="build/Avora.xcarchive"
  rm -rf "$archive"
  mkdir -p "$archive/Products/Applications" "$archive/dSYMs"
  dsymutil "$binary" -o "$archive/dSYMs/Avora.app.dSYM"

  # A universal build names the oldest supported macOS as its SDK, and the store refuses old SDKs.
  value() { plutil -extract "$1" raw Resources/Info.plist; }
  sdk=$(xcrun --sdk macosx --show-sdk-version)
  sdk_build=$(xcrun --sdk macosx --show-sdk-build-version)
  xcrun vtool -set-build-version macos "$(value LSMinimumSystemVersion)" "$sdk" -replace -output "$binary" "$binary"

  # App Store Connect reads the Xcode and SDK versions from keys Xcode would have written.
  xcode=$(xcodebuild -version)
  set_key() { plutil -replace "$1" -string "$2" "$app/Contents/Info.plist"; }
  set_key DTXcode "$(awk '/^Xcode/ { split($2, v, "."); printf "%02d%d%d", v[1], v[2], v[3] }' <<< "$xcode")"
  set_key DTXcodeBuild "$(awk '/^Build version/ { print $3 }' <<< "$xcode")"
  set_key DTSDKName "macosx$sdk"
  set_key DTSDKBuild "$sdk_build"
  set_key DTPlatformName macosx
  set_key DTPlatformVersion "$sdk"
  set_key DTPlatformBuild "$sdk_build"
  set_key DTCompiler com.apple.compilers.llvm.clang.1_0
  set_key BuildMachineOSBuild "$(sw_vers -buildVersion)"

  codesign --force --options runtime --entitlements Resources/AppStore.entitlements --sign - "$app"
  codesign --verify --strict "$app"
  ditto "$app" "$archive/Products/Applications/Avora.app"
  plutil -create xml1 "$archive/Info.plist"
  add() { plutil -insert "$1" "$2" "$3" "$archive/Info.plist"; }
  add ArchiveVersion -integer 2
  add CreationDate -date "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  add Name -string Avora
  add SchemeName -string Avora
  add ApplicationProperties -json '{"ApplicationPath": "Applications/Avora.app", "Architectures": ["arm64", "x86_64"]}'
  for key in CFBundleIdentifier CFBundleShortVersionString CFBundleVersion; do
    add "ApplicationProperties.$key" -string "$(value "$key")"
  done
  echo "$archive"
  exit
fi

# Notarization needs the hardened runtime and a timestamp, which an ad-hoc signature can't have.
# The runtime blocks the microphone and camera unless the entitlements name them.
identity="${SIGN_IDENTITY:--}"
timestamp="--timestamp"
if [ "$identity" = "-" ]; then timestamp="--timestamp=none"; fi
codesign --force --options runtime "$timestamp" --entitlements Resources/Avora.entitlements --sign "$identity" "$app"
codesign --verify --strict "$app"

echo "$app"
