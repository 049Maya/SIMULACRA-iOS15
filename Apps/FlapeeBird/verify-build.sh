#!/bin/sh
set -eu
cd "$(dirname "$0")"
xcodebuild -project FoundationCheck.xcodeproj -scheme FoundationCheck -configuration Release -sdk iphoneos -destination generic/platform=iOS ARCHS=arm64 -derivedDataPath "$PWD/Build/iphoneos" CODE_SIGNING_ALLOWED=NO clean build > iphoneos.log 2>&1
tail -3 iphoneos.log
