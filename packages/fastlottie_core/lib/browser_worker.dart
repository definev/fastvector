/// Browser worker entry point support.
///
/// Re-exports the web worker protocol alongside the worker runtime helpers
/// canonically documented in `package:fastlottie_core/workers.dart`.
///
/// @nodoc
library;

export 'src/platform/isolate_stub.dart';
export 'src/worker/raster_web_protocol.dart';
export 'src/worker/raster_worker.dart';
export 'src/worker/worker_messages.dart';
