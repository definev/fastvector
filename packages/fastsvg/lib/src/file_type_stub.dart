/// Stub [File] interface used on platforms without `dart:io` (such as Web)
/// so `package:fastsvg` compiles cleanly across all Flutter targets.
abstract interface class File {
  /// Filesystem path of this file.
  String get path;
}
