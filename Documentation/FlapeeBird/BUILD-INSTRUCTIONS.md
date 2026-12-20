# Build and install Flapee Bird

## Install the release

Save the unsigned IPA and SHA256SUMS.txt together and run `shasum -a 256 -c SHA256SUMS.txt` in that folder. After verification, open the IPA in TrollStore on a [compatible device and OS](https://github.com/opa334/TrollStore). We recommend TrollStore where supported. The game requires iOS 15.0 or later, and TrollStore has separate compatibility requirements.

hi guys, maya here, chatgpt gave shitty advice. my advice is use trollstore/trollstore lite, legacy-ios toolkit will reject the iPA due to improper signatures, while trollstore will install it just fine! cheers!

## Build independently

On macOS select full Xcode with an iPhoneOS SDK (release toolchain Xcode 27.2). From Apps/FlapeeBird run `sh verify-build.sh` for an unsigned ARM64 Release build of the FoundationCheck scheme. Inspect iphoneos.log and `Build/iphoneos/Build/Products/Release-iphoneos/Flapee Bird.app`.

For an IPA run `mkdir -p Releases` and then `sh package-release.sh`. It builds again, strips a staging copy and checks the archive under Releases. Move any earlier output aside first. SDK and timestamp differences can change the checksum.
