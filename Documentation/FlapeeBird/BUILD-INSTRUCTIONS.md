# Build and install Flapee Bird

## Install the release

Save the IPA and SHA256SUMS.txt together. In that directory run `shasum -a 256 -c SHA256SUMS.txt` before signing. Stock iOS requires a signed app. Sign a copy with a compatible iOS signing tool, an Apple Development identity and a provisioning profile covering your device and `io.github.049maya.flapeebird`. Connect the iPhone and select it in Xcode under Window → Devices and Simulators. Under Installed Apps use + to select the signed IPA.

## Build independently

On macOS select full Xcode with an iPhoneOS SDK (release toolchain Xcode 27.2). From Apps/FlapeeBird run `sh verify-build.sh` for an unsigned ARM64 Release build of the FoundationCheck scheme. Inspect iphoneos.log and `Build/iphoneos/Build/Products/Release-iphoneos/Flapee Bird.app`.

For an IPA run `sh package-release.sh`. It builds again, strips a staging copy and checks the archive under Releases. Move any earlier output aside first. SDK and timestamp differences can change the checksum. Sign as above.
