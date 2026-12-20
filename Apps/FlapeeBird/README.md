# Flapee Bird for iOS

This unofficial, non-commercial native recreation of Flapee Bird from SIMULACRA: Pipe Dreams runs completely offline on modern iPhones. Version 1.0.0 (1) is an unsigned ordinary-mode release for ARM64, portrait, iOS 15.0 or later.

Play through the original menus and animated tutorial into ordinary mode with dynamic difficulty. The native presentation adapts to the full screen and recreates the original parallax scenery, bird stream, ground splashes, death effects, lighting and atmosphere. Original audio recovers across interruptions and app lifecycle changes. Best scores stay on the device.

## Installation and verification

[Download the unsigned IPA](https://github.com/049Maya/SIMULACRA-iOS15/releases/download/flapeebird-v1.0.0/FlapeeBird-v1.0.0-Final-Unsigned.ipa) and follow the [build and installation guide](../../Documentation/FlapeeBird/BUILD-INSTRUCTIONS.md). A compatible signing and installation method is required. The owner reported 72/72 checks passed across iPhone 7 Plus (iOS 15.8.7) and iPhone 13 (iOS 17.2) for the [original Stage 8 candidate. The final release uses `io.github.049maya.flapeebird` and a restored icon. The owner passed 24/24 additional checks for these changes, bringing the total to 96/96 with no observations. All nine stages are approved. Scores from the temporary identifier stay in that app’s container.

## Scope and differences

Advanced gameplay is deferred to a later release. Royale, power-ups and revivals are absent. Story integrations, demon variants, online services and leaderboards are excluded. Native rendering can differ subtly from the original engine. Random generation does not match Java RNG sequences exactly. UserDefaults writes to disk asynchronously, so abrupt termination can lose a recent update.

## Credits and development

Thank you to Kaigan Games for creating the original game, and to the original artists, asset dumpers, SIMULACRA developers and Game 31 contributors. The [Game 31 source collection](https://github.com/imzahahs/game31) supplies reference behavior and original assets. The iOS adaptation by 049Maya uses native Swift, UIKit and SpriteKit with a C translation of ordinary-mode logic. See the [legacy credits](App/Art/Credits.txt), [license](App/Art/LICENSE) and [Gaegu notice](App/Art/Gaegu-OFL.txt) from The Gaegu Project Authors.

The owner supplied an AI-assisted restoration of the original standalone Flapee Bird icon. The device icons are resized copies of the unmodified PNG. The restoration applies only to the app icon.

AI assistance contributed to source investigation, architecture, native implementation, debugging, regression tests, documentation and build preparation. The owner directed development, defined scope, reviewed fidelity, performed physical tests and approved checkpoints. Device results come from the owner.
