# SIMULACRA Apps Recreation for iOS 15+

This unofficial, non-commercial collection brings the applications of SIMULACRA to iPhone. Each app builds independently and runs completely offline. For legacy devices, see the [iOS 6 project](https://github.com/049Maya/simulacra-recreation-ios6).

## Applications

| Application | Release | Download | Source |
| --- | --- | --- | --- |
| Flapee Bird | [v1.1.0](https://github.com/049Maya/SIMULACRA-iOS15/releases/tag/flapeebird-v1.1.0) · Ordinary and Royale | [Unsigned IPA](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.1.0/FlapeeBird-v1.1.0-Final-Unsigned.ipa) · [SHA-256](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.1.0/SHA256SUMS.txt) | [Swift and C](Apps/FlapeeBird/) |

[Historical v1.0.0 release](https://github.com/049Maya/SIMULACRA-iOS15/releases/tag/flapeebird-v1.0.0)

Start in Ordinary and follow the animated tutorial. Tap to flap through gaps as difficulty adapts. Tap **UNLOCK ROYALE** above the score panel once for permanent local access. Return with **ORDINARY** below Royale Play or enter again with **ROYALE** above the ordinary score. The app remembers your choice.

Royale has three stages with transitions at 5 and 15 points. The original Royale interface shows a local leaderboard with seven fixed rivals. Both modes share your personal best. Eggs (∞) never run out. Jetstream and revival prices rise independently even though nothing is deducted.

After launch, tap Jetstream for about five seconds of protected automatic flight. Scoring continues until the course clears. Tap to relaunch and recharge. After a collision, choose revival during the countdown to keep your stage and score. Relaunch after recovery, or choose DIE to finish the run.

Your first Royale score above both 34 and your previous best triggers Winner Royale and ends that run. Later records let you keep flying until defeat. Royale improvements accumulate in a chest across launches until claimed. Open it to collect the improvement once.

## Installation and compatibility

Flapee Bird targets ARM64 iPhones running iOS 15.0 or later in portrait. The owner passed 42/42 checks on iPhone 7 Plus (iOS 15.8.7) and 42/42 on iPhone 13 (iOS 17.2), for 84/84 overall. No observations, crashes, visual defects, unusual heating or performance issues were reported. A direct upgrade from public v1.0.0 was not physically tested. The first Winner Royale celebration was not retested on the final build. Exact frame rates were not measured.

Save the unsigned IPA and SHA256SUMS.txt together and run `shasum -a 256 -c SHA256SUMS.txt` in that folder. After verification, open the IPA in TrollStore on a [compatible device and OS](https://github.com/opa334/TrollStore). We recommend TrollStore where supported. The game requires iOS 15.0 or later, and TrollStore has separate compatibility requirements. See the [installation and build guide](Documentation/FlapeeBird/BUILD-INSTRUCTIONS.md).

## Independent compilation

With full Xcode and the iPhoneOS SDK selected on macOS, run `sh Apps/FlapeeBird/verify-build.sh` from the repository root. All game resources are included. Verification uses physical devices only.

## Known limitations

Local access and unlimited eggs replace story progression, shops and ads. There are no online services or demon variants. SpriteKit adapts layout to safe areas and approximates lighting, stream, splashes, flashes and easing. Native physics uses fixed steps and a ceiling. Random sequences differ from Java. Abrupt termination can lose recent asynchronous saves.

Older unlocked profiles with a best above 34 count as having already celebrated. Shared scores lack mode history, so even an ordinary-only record can suppress that first celebration. A new unlock retains eligibility.

## AI transparency and development process

049Maya directed development, tested on hardware and approved the release. [Development credits](AI-DISCLOSURE.md) explain how ChatGPT, Codex and Gemini contributed.

## Acknowledgements

Thanks to Kaigan Games for the original game, artwork, audio, designs and gameplay, and to the SIMULACRA fandom. See [asset contributors and credits](CREDITS.md).

## Licensing

Authorized for non-commercial use only. See the [rights and font notices](NOTICE.md).

## Disclaimer

This independent project is unofficial. Kaigan Games does not distribute this build. It is unavailable on the App Store.
