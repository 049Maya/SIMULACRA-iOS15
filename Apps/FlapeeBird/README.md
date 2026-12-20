# Flapee Bird for iOS

This unofficial, non-commercial native recreation of Flapee Bird from SIMULACRA: Pipe Dreams runs entirely offline. Version 1.1.0 (build 2) is an unsigned ARM64 iPhone app for iOS 15.0 or later, in portrait.

The owner passed 42/42 checks on iPhone 7 Plus (iOS 15.8.7) and 42/42 on iPhone 13 (iOS 17.2), for 84/84 overall. No observations, crashes, visual defects, unusual heating or performance issues were reported. A direct upgrade from public v1.0.0 was not physically tested. The first Winner Royale celebration was not retested on the final build. Exact frame rates were not measured.

## Installation

Verify the [unsigned IPA](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.1.0/FlapeeBird-v1.1.0-Final-Unsigned.ipa) against [SHA256SUMS](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.1.0/SHA256SUMS.txt). We recommend TrollStore where compatible. Check its [device and OS requirements](https://github.com/opa334/TrollStore) separately. The game’s iOS minimum does not guarantee TrollStore support. See the [build guide](../../Documentation/FlapeeBird/BUILD-INSTRUCTIONS.md) for development signing. Both versions use `io.github.049maya.flapeebird`. Avoid deleting the app if you want to preserve local data.

## Playing

Start in Ordinary and follow the animated tutorial. Tap to flap through gaps as difficulty adapts. Tap **UNLOCK ROYALE** above the score panel once for permanent local access. Return with **ORDINARY** below Royale Play or enter again with **ROYALE** above the ordinary score. The app remembers your choice.

Royale has three stages with transitions at 5 and 15 points. The original Royale interface shows a local leaderboard with seven fixed rivals. Both modes share your personal best. Eggs (∞) never run out. Jetstream and revival prices rise independently even though nothing is deducted.

After launch, tap Jetstream for about five seconds of protected automatic flight. Scoring continues until the course clears. Tap to relaunch and recharge. After a collision, choose revival during the countdown to keep your stage and score. Relaunch after recovery, or choose DIE to finish the run.

Your first Royale score above both 34 and your previous best triggers Winner Royale and ends that run. Later records let you keep flying until defeat. Royale improvements accumulate in a chest across launches until claimed. Open it to collect the improvement once.

## Differences and limitations

Local access and unlimited eggs replace story progression, shops and ads. There are no online services or demon variants. SpriteKit adapts layout to safe areas and approximates lighting, stream, splashes, flashes and easing. Native physics uses fixed steps and a ceiling. Random sequences differ from Java. Abrupt termination can lose recent asynchronous saves.

Older unlocked profiles with a best above 34 count as having already celebrated. Shared scores lack mode history, so even an ordinary-only record can suppress that first celebration. A new unlock retains eligibility.

## Credits and development

Thank you to Kaigan Games for creating the original game, and to the original artists, asset dumpers, SIMULACRA developers and Game 31 contributors. The [Game 31 source collection](https://github.com/imzahahs/game31) supplies reference behavior and original assets. The iOS adaptation by 049Maya uses native Swift, UIKit and SpriteKit with a C translation of gameplay logic. See the [legacy credits](App/Art/Credits.txt), [license](App/Art/LICENSE) and [Gaegu notice](App/Art/Gaegu-OFL.txt) from The Gaegu Project Authors.

The owner supplied an AI-assisted restoration of the original standalone Flapee Bird icon. The device icons are resized copies of the unmodified PNG. The restoration applies only to the app icon.

AI assistance contributed to source investigation, architecture, native implementation, debugging, regression tests, documentation and build preparation. The owner directed development, defined scope, reviewed fidelity, performed physical tests and approved checkpoints. Device results come from the owner.
