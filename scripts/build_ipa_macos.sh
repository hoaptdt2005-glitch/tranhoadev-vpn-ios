#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Installing xcodegen via Homebrew..."
  brew install xcodegen
fi

xcodegen generate
xcodebuild \
  -project TranHoaDevVPN.xcodeproj \
  -scheme TranHoaDevVPN \
  -configuration Release \
  -sdk iphoneos \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  clean build

rm -rf dist
mkdir -p dist/Payload
cp -R build/Build/Products/Release-iphoneos/TranHoaDevVPN.app dist/Payload/
(cd dist && zip -qry TranHoaDevVPN_iOS_1.15.24.ipa Payload)
echo "[+] Built iOS IPA: $(pwd)/dist/TranHoaDevVPN_iOS_1.15.24.ipa"
