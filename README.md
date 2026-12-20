# SIMULACRA Apps Recreation for iOS 15+

This unofficial, non-commercial collection brings the applications of SIMULACRA to iPhone. Each app builds independently and runs completely offline. For legacy devices, see the [iOS 6 project](https://github.com/049Maya/simulacra-recreation-ios6).

## Applications

| Application | Release | Download | Source |
| --- | --- | --- | --- |
| Flapee Bird | [v1.0.0](https://github.com/049Maya/SIMULACRA-iOS15/releases/tag/flapeebird-v1.0.0) · ordinary mode | [Unsigned IPA](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.0.0/FlapeeBird-v1.0.0-Final-Unsigned.ipa) · [SHA-256](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.0.0/SHA256SUMS.txt) | [Swift and C](Apps/FlapeeBird/) |

## Installation and compatibility

Flapee Bird targets ARM64 iPhones running iOS 15.0 or later in portrait. The owner tested an iPhone 7 Plus on iOS 15.8.7 and an iPhone 13 on iOS 17.2. The initial round passed 72/72 checks and the final icon and identity round passed 24/24, with no observations.

Verify the download, sign a copy with a matching device profile and install through Xcode. See the [installation and build guide](Documentation/FlapeeBird/BUILD-INSTRUCTIONS.md).

## Independent compilation

With full Xcode and the iPhoneOS SDK selected on macOS, run `sh Apps/FlapeeBird/verify-build.sh` from the repository root. All game resources are included. Verification uses physical devices only.

## Known limitations

Royale, power-ups and revivals are deferred. Story integrations, demon variants, online services and leaderboards are outside ordinary mode. Native rendering can differ subtly and random sequences differ from Java. UserDefaults saves asynchronously, so a sudden exit can lose the latest score.

## AI transparency and development process

049Maya directed development, tested on hardware and approved the release. [Development credits](AI-DISCLOSURE.md) explain how ChatGPT, Codex and Gemini contributed.

## Acknowledgements

Thanks to Kaigan Games for the original game, artwork, audio, designs and gameplay, and to the SIMULACRA fandom. See [asset contributors and credits](CREDITS.md).

## Licensing

Authorized for non-commercial use only. See the [rights and font notices](NOTICE.md).

## Disclaimer

This independent project is unofficial. Kaigan Games does not distribute this build. It is unavailable on the App Store.
