/// Diagnostic codes emitted during SVG parsing, compilation, and rendering.
enum SvgDiagnosticCode {
  malformedXml,
  dtdBlocked,
  scriptBlocked,
  eventHandlerBlocked,
  externalRefBlocked,
  resourceLimitExceeded,
  cycleDetected,
  unsupportedElement,
  unsupportedAttribute,
  invalidValue,
  unresolvedRef,
}

enum SvgDiagnosticSeverity { warning, error }

enum SvgDiagnosticMode {
  /// Render all supported content and collect diagnostics on the scene.
  tolerant,

  /// Throw [SvgStrictException] on any unsupported feature or diagnostic error.
  strict,
}

/// Structured diagnostic pointing back to the SVG source location and node.
final class SvgDiagnostic {
  const SvgDiagnostic({
    required this.code,
    required this.message,
    this.line,
    this.column,
    this.elementId,
    this.attribute,
    this.severity = SvgDiagnosticSeverity.warning,
  });

  final SvgDiagnosticCode code;
  final String message;
  final int? line;
  final int? column;
  final String? elementId;
  final String? attribute;
  final SvgDiagnosticSeverity severity;

  @override
  String toString() {
    final loc = line != null ? ' ($line:${column ?? 1})' : '';
    final id = elementId != null ? ' [#$elementId]' : '';
    final attr = attribute != null ? ' @$attribute' : '';
    return '${severity.name}:${code.name}$loc$id$attr: $message';
  }
}

/// Resource budgets protecting against untrusted or pathological SVG inputs.
final class SvgLimits {
  const SvgLimits({
    this.maxSourceBytes = 2 * 1024 * 1024,
    this.maxDepth = 64,
    this.maxExpandedNodes = 50000,
    this.maxSegments = 200000,
    this.maxImageBytes = 4 * 1024 * 1024,
    this.maxImagePixels = 16 * 1024 * 1024,
    this.maxImageDimension = 4096,
  });

  final int maxSourceBytes;

  /// Maximum XML nesting, resource reference depth and primitives per filter.
  final int maxDepth;
  final int maxExpandedNodes;

  /// Document geometry budget. Also limits dash intervals per stroke at draw time.
  final int maxSegments;

  /// Maximum encoded byte length per embedded `<image>` payload (default 4 MiB).
  final int maxImageBytes;

  /// Maximum decoded pixel count per `<image>` (default 16M = 64 MiB BGRA8).
  final int maxImagePixels;

  /// Maximum width or height per decoded `<image>` (default 4096 px).
  final int maxImageDimension;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SvgLimits &&
          other.maxSourceBytes == maxSourceBytes &&
          other.maxDepth == maxDepth &&
          other.maxExpandedNodes == maxExpandedNodes &&
          other.maxSegments == maxSegments &&
          other.maxImageBytes == maxImageBytes &&
          other.maxImagePixels == maxImagePixels &&
          other.maxImageDimension == maxImageDimension;

  @override
  int get hashCode => Object.hash(
    maxSourceBytes,
    maxDepth,
    maxExpandedNodes,
    maxSegments,
    maxImageBytes,
    maxImagePixels,
    maxImageDimension,
  );
}

/// Options controlling SVG parsing and static scene compilation.
final class SvgCompileOptions {
  const SvgCompileOptions({
    this.mode = SvgDiagnosticMode.tolerant,
    this.limits = const SvgLimits(),
    this.preserveIds = true,
    this.allowExternalImageRefs = false,
    this.systemLanguage,
  });

  final SvgDiagnosticMode mode;
  final SvgLimits limits;

  /// Seam for Phase 3 runtime customization: retain element IDs in the scene.
  final bool preserveIds;

  /// Whether non-`data:` `<image href="...">` URIs are retained for caller
  /// resolvers instead of blocked in Secure Static Mode.
  final bool allowExternalImageRefs;

  /// BCP 47 language tag for conditional SVG content. Null selects the fallback.
  final String? systemLanguage;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SvgCompileOptions &&
          other.mode == mode &&
          other.limits == limits &&
          other.preserveIds == preserveIds &&
          other.allowExternalImageRefs == allowExternalImageRefs &&
          other.systemLanguage == systemLanguage;

  @override
  int get hashCode => Object.hash(
    mode,
    limits,
    preserveIds,
    allowExternalImageRefs,
    systemLanguage,
  );
}

/// Fatal parse or security violation (malformed XML, DTD/XXE, budget exceeded).
final class SvgParseException implements Exception {
  const SvgParseException(this.diagnostic);

  final SvgDiagnostic diagnostic;

  @override
  String toString() => 'SvgParseException: $diagnostic';
}

/// Thrown in [SvgDiagnosticMode.strict] when any diagnostic is emitted.
final class SvgStrictException implements Exception {
  const SvgStrictException(this.diagnostics);

  final List<SvgDiagnostic> diagnostics;

  @override
  String toString() =>
      'SvgStrictException (${diagnostics.length}): ${diagnostics.first}';
}
