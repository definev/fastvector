# FastLottie

Flutter widgets, playback and caching for Lottie JSON, dotLottie v1/v2 and Telegram stickers.

```dart
import 'package:fastlottie/fastlottie.dart';

final sticker = FastLottie.asset('assets/sticker.tgs');
final animation = FastLottie.asset('assets/anim.lottie');
final success = FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
);
```

Bundles use the manifest default or first animation. The selected animation
must fit the supported vector subset. A source widget accepts
`style: FastLottieStyle(themeId: 'dark', values: [LottieTarget.slot('accent').rgb(0x3168ff)])`.
For path, opacity, stroke, gradient and transform edits on a loaded composition,
enable `FastLottieOptions(indexProperties: true)` before calling `withStyle`.
Image layers and state machine playback are unsupported.

For render modes, cache tuning, and web worker deployment, see the [FastLottie guide](https://github.com/definev/fastlottie#usage-guide).
