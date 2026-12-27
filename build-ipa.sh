#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
xcodebuild \
  -project AutoSkipAd.xcodeproj \
  -scheme AutoSkipAd \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  DEVELOPMENT_TEAM="" \
  clean build
rm -rf build/Payload
mkdir -p build/Payload
cp -R "build/DerivedData/Build/Products/Release-iphoneos/AutoSkipAd.app" build/Payload/
cd build
zip -qry AutoSkipAd-unsigned.ipa Payload
echo "IPA output: $(pwd)/AutoSkipAd-unsigned.ipa"
