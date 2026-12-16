## 2.1.0

- Initial standalone release of `fastlottie_core`, extracted from `fastlottie` and aligned with `fastlottie` `2.1.0`.
- Pure-Dart Lottie JSON, dotLottie v1/v2 (`DotLottieManifest`, `FastLottieOptions.animationId`), and Telegram sticker (`.tgs`) decoding, compilation, and software rendering built on `fastvector`.
- Dynamic property binding and live styling (`FastLottieStyle`, `LottieTarget`, `LottieScene.withStyle`) for dotLottie v2 color themes, color slots, gradients, opacity, stroke width, and transforms without recompiling the source.
- Support for animated Round Corners and static Repeaters.
- Frame caching (`FLQ`, `FLR32`, `LZ4` + native C cache acceleration via Dart Native Assets hooks), network fetching/coalescing, and isolate/browser worker pools.
