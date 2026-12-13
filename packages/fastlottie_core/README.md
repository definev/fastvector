# FastLottie Core

Pure-Dart Lottie JSON, dotLottie v1/v2 and TGS decoding, scene evaluation, software rendering and frame caching.

Use `DotLottieManifest.fromBytes(bytes).animationIds` to list the animations
in a bundle. Pass `options: const FastLottieOptions(animationId: 'success')`
to select an animation. Use `themeIdsFor(animationId)` on the manifest to
list compatible v2 themes. Pass `FastLottieOptions(themeId: 'dark', colors:
FastLottieColors({'accent': 0x3168ff}))` to select a color theme and override
a named fill or stroke. Opaque RGB overrides also work with JSON and TGS.

Call `scene.withStyle(themeId: 'dark', colors: FastLottieColors({'accent': 0x3168ff}))`
to reuse the compiled animation in a new scene. Use `scene.withStyle()` to
restore its initial theme and authored colors.

Compile source bytes with `LottieScene.fromBytes`, then render with `LottieSoftwareSession` or draw to a `VectorCanvas`. The [workspace guide](https://github.com/definev/fastlottie#development) includes a headless rendering example.
