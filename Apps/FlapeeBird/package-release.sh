#!/bin/sh
set -eu
cd "$(dirname "$0")"
mkdir -p Releases
ipa="$PWD/Releases/FlapeeBird-v1.0.0-Final-Unsigned.ipa"
[ ! -e "$ipa" ] || { echo "Already exists: $ipa" >&2; exit 1; }
sh verify-build.sh
work=$(mktemp -d "$PWD/Build/package.XXXXXX")
mkdir "$work/Payload"
cp -R "Build/iphoneos/Build/Products/Release-iphoneos/Flapee Bird.app" "$work/Payload/"
xcrun strip -S -x "$work/Payload/Flapee Bird.app/Flapee Bird"
(cd "$work" && zip -Xqr "$ipa" Payload)
unzip -tq "$ipa"
shasum -a 256 "$ipa"
