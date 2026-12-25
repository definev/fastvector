/// Standalone Lottie JSON, dotLottie and TGS decoding, compilation and software rendering.
library;

export 'decoding.dart';
export 'src/network/network_loader.dart';
export 'src/network/network_types.dart';
export 'src/platform/compile_pool_stub.dart'
    if (dart.library.io) 'src/platform/compile_pool_io.dart'
    show runInCompilePool;
export 'src/renderer/raster_core.dart'
    show
        LottieImageAsset,
        LottieMarker,
        LottieScene,
        RasterScene,
        RasterWorkspace,
        defaultFuseFillTransforms,
        rasterSemanticsVersion,
        renderSceneSoftware;
export 'src/renderer/software_session.dart';
export 'src/scene/options.dart';
export 'src/worker/worker_assets.dart';
export 'src/worker/worker_pool.dart';
