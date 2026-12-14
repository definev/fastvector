# FastLottie Core

Pure-Dart Lottie JSON, dotLottie v1/v2 and TGS decoding, scene evaluation, software rendering and frame caching.

Use `DotLottieManifest.fromBytes(bytes).animationIds` to list the animations
in a bundle. Pass `options: const FastLottieOptions(animationId: 'success')`
to select an animation. Use `themeIdsFor(animationId)` on the manifest to
list compatible v2 themes.

```dart
final scene = LottieScene.fromBytes(bytes,
  options: const FastLottieOptions(indexProperties: true));
final edited = scene.withStyle(FastLottieStyle(themeId: 'dark', values: [
  LottieTarget.slot('accent').rgb(0x3168ff),
  LottieTarget.path(['**', 'Outline']).strokeWidth(3),
  LottieTarget.path(['Badge']).rotateBy(15),
]));
final restored = edited.withStyle();
```

Styles replace the previous snapshot. Rules run in order, after the theme.
Use `scene.bindings` to inspect paths, slots and constant solid RGB values.
Indexing is optional for theme and color slot changes. Other rules enable it
at load time or require `indexProperties: true` on the original scene.
The same rules apply to JSON and TGS. Only dotLottie uses the theme ID.

Compile source bytes with `LottieScene.fromBytes`, then render with `LottieSoftwareSession` or draw to a `VectorCanvas`. The [workspace guide](https://github.com/definev/fastlottie#development) includes a headless rendering example.
