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
must fit the supported vector subset. Use `FastLottieOptions(themeId: 'dark')`
to pick a v2 color theme. Pass `colors: const {'accent': Color(0xff3168ff)}`
to a source widget to override a solid fill or stroke by slot ID. Image layers
and state machine playback are unsupported.

For render modes, cache tuning, and web worker deployment, see the [FastLottie guide](https://github.com/definev/fastlottie#usage-guide).
