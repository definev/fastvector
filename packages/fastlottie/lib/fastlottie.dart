/// A fast 2D Lottie, dotLottie and Telegram sticker renderer for Flutter.
///
/// Start with [FastLottie.asset], [FastLottie.bytes], or [FastLottie.network]
/// for single widgets, share a [FastLottieComposition] across repeated icons,
/// or customize rendering and memory budgets with [FastLottieRasterCache],
/// [FastLottiePictureCache], and [FastLottiePlayer].
///
/// {@category User Guide}
/// {@category Choosing a Mode}
/// {@category Supported Features}
/// {@category Migration}
library;

export 'package:fastlottie_core/fastlottie_core.dart'
    show
        FastLottieStyle,
        LottieMarker,
        LottieTarget,
        LottieBinding,
        LottieProperty,
        LottieValue,
        LottieKeyframe,
        LottieOperation,
        LottieSelector,
        FastLottieCompliance,
        FastLottieOptions,
        FastLottieWarning,
        UnsupportedLottieException;
export 'package:fastlottie_core/network.dart'
    show
        FastLottieCancelCallback,
        FastLottieCancelToken,
        FastLottieNetworkByteLoader,
        FastLottieNetworkCancelledException,
        FastLottieNetworkException,
        FastLottieNetworkFetchResult;
export 'package:fastvector/fastvector.dart' show isSimdSupported;

export 'decoding.dart';
export 'src/flutter/composition.dart'
    show FastLottieComposition, FlutterLottieTarget;
export 'src/flutter/player.dart'
    show
        FastLottieCache,
        FastLottieFallbackPainter,
        FastLottiePictureCache,
        FastLottiePlayer,
        FastLottieRasterCache,
        FastLottieRenderMode;
export 'src/flutter/wasm.dart' show ensureSimdReady;
export 'src/flutter/widget.dart'
    show
        FastLottie,
        FastLottieAsset,
        FastLottieBytes,
        FastLottieErrorBuilder,
        FastLottieNetwork,
        FastLottiePlayback,
        FastLottiePlaybackScope,
        FastLottieView;
