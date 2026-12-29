import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import 'css_animation.dart';
import 'css_parser.dart';
import 'diagnostics.dart';
import 'effects.dart';
import 'io/source_loader.dart';
import 'io/source_types.dart';
import 'path_parser.dart';
import 'runtime_style.dart';
import 'scene.dart';
import 'value_parsers.dart';
import 'xml_parser.dart';

/// Entry point for parsing and compiling SVG documents into an immutable
/// [FastSvgScene].
abstract final class FastSvgDocument {
  /// Parses UTF-8 SVG bytes and compiles them into a [FastSvgScene].
  static FastSvgScene parseBytes(
    Uint8List bytes, {
    SvgCompileOptions options = const SvgCompileOptions(),
  }) {
    if (bytes.length > options.limits.maxSourceBytes) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message:
              'SVG byte size (${bytes.length}) exceeds limit (${options.limits.maxSourceBytes})',
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
    final String source;
    try {
      source = utf8.decode(bytes, allowMalformed: false);
    } on FormatException catch (error) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.malformedXml,
          message: 'Invalid UTF-8 at byte offset ${error.offset}',
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
    return parse(source, options: options);
  }

  /// Parses an SVG XML string and compiles it into a [FastSvgScene].
  static FastSvgScene parse(
    String source, {
    SvgCompileOptions options = const SvgCompileOptions(),
  }) {
    final limit = options.limits.maxSourceBytes;
    // A UTF-16 code unit encodes to at most three bytes. Only pay for
    // encoding when the cheap upper bound cannot settle the question.
    if (source.length > limit ||
        (source.length > limit ~/ 3 && utf8.encode(source).length > limit)) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message: 'SVG source exceeds UTF-8 byte limit ($limit)',
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
    final parsed = parseSvgXmlIndexed(source, limits: options.limits);
    final root = parsed.root;
    if (!root.isSvg || root.name != 'svg') {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.malformedXml,
          message: 'Expected root <svg> element, found <${root.name}>',
          line: root.line,
          column: root.column,
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
    final compiler = _SvgCompiler(parsed, options);
    final scene = compiler.compile();
    if (options.mode == SvgDiagnosticMode.strict &&
        scene.diagnostics.isNotEmpty) {
      throw SvgStrictException(scene.diagnostics);
    }
    return scene;
  }

  /// Fetches (or reads from [sourceCacheDirectory]) and compiles a remote SVG
  /// from an HTTP(S) [uri] into an immutable [FastSvgScene].
  ///
  /// Concurrent requests for the same resource are coalesced with
  /// reference-counted cancellation via [cancelToken]. Only validated SVGs are
  /// persisted to [sourceCacheDirectory].
  static Future<FastSvgScene> loadNetwork(
    Uri uri, {
    Map<String, String>? headers,
    SvgCompileOptions options = const SvgCompileOptions(),
    FastSvgCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int? maximumBytes,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
    FastSvgNetworkByteLoader? loader,
  }) => FastSvgSourceLoader.instance.loadNetwork(
    uri,
    headers: headers,
    options: options,
    cancelToken: cancelToken,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumBytes: maximumBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
    responseTimeout: responseTimeout,
    loader: loader,
  );

  /// Fetches raw SVG bytes over HTTP(S) or from [sourceCacheDirectory] with
  /// streaming byte-budget enforcement and cancellation via [cancelToken].
  static Future<FastSvgNetworkFetchResult> fetchNetworkBytes(
    Uri uri, {
    Map<String, String>? headers,
    FastSvgCancelToken? cancelToken,
    String? sourceCacheDirectory,
    int maximumBytes = 2 * 1024 * 1024,
    int? maximumSourceCacheBytes,
    Duration responseTimeout = const Duration(seconds: 30),
  }) => FastSvgSourceLoader.instance.fetchNetworkBytes(
    uri,
    headers: headers,
    cancelToken: cancelToken,
    sourceCacheDirectory: sourceCacheDirectory,
    maximumBytes: maximumBytes,
    maximumSourceCacheBytes: maximumSourceCacheBytes,
    responseTimeout: responseTimeout,
  );

  /// Clears cached raw SVG network payloads from [directoryPath].
  static Future<void> clearNetworkDiskCache(String directoryPath) =>
      FastSvgSourceLoader.instance.clearNetworkDiskCache(directoryPath);

  /// Reads and compiles a local SVG file at [path] into an immutable
  /// [FastSvgScene].
  ///
  /// Performs a pre-read `stat()` check to enforce [maximumBytes] (defaulting
  /// to `options.limits.maxSourceBytes`) and coalesces concurrent reads of the
  /// same file revision. Throws [UnsupportedError] on platforms without local
  /// filesystem access (e.g., Web).
  static Future<FastSvgScene> loadFile(
    String path, {
    SvgCompileOptions options = const SvgCompileOptions(),
    int? maximumBytes,
    FastSvgCancelToken? cancelToken,
  }) => FastSvgSourceLoader.instance.loadFile(
    path,
    options: options,
    maximumBytes: maximumBytes,
    cancelToken: cancelToken,
  );

  /// Reads raw bytes from a local SVG file at [path] with streaming
  /// byte-budget enforcement and cancellation via [cancelToken].
  static Future<Uint8List> readFileBytes(
    String path, {
    int maximumBytes = 2 * 1024 * 1024,
    FastSvgCancelToken? cancelToken,
  }) => FastSvgSourceLoader.instance.readFileBytes(
    path,
    maximumBytes: maximumBytes,
    cancelToken: cancelToken,
  );

  /// Stats a local SVG file at [path] to inspect its resolved path, byte size,
  /// and last-modified timestamp.
  static Future<FastSvgFileStat> statFile(
    String path, {
    FastSvgCancelToken? cancelToken,
  }) => FastSvgSourceLoader.instance.statFile(path, cancelToken: cancelToken);
}

final class _StyleState {
  const _StyleState({
    this.fill = const SvgSolidPaint(Color32(0xFF000000)),
    this.fillOpacity = 1.0,
    this.fillRule = FillRule2D.nonZero,
    this.clipRule = FillRule2D.nonZero,
    this.stroke = const SvgNoPaint(),
    this.strokeOpacity = 1.0,
    this.strokeWidth = 1.0,
    this.strokeCap = StrokeCap2D.butt,
    this.strokeJoin = StrokeJoin2D.miter,
    this.strokeMiterLimit = 4.0,
    this.strokeDashArray,
    this.dashPercentages,
    this.offsetPercentage = false,
    this.strokeDashOffset = 0.0,
    this.color,
    this.visible = true,
    this.pointerEnabled = true,
    this.antiAlias = true,
    this.paintOrder = defaultPaintOrder,
    this.markerStartId,
    this.markerMidId,
    this.markerEndId,
    this.fontSize = 16.0,
    this.customProps = const {},
  });

  final SvgPaintSource fill;
  final double fillOpacity;
  final FillRule2D fillRule;
  final FillRule2D clipRule;
  final SvgPaintSource stroke;
  final double strokeOpacity;
  final double strokeWidth;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final Float64List? strokeDashArray;
  // Percentage distances are relative to the viewport, independent of pathLength.
  final List<bool>? dashPercentages;
  final bool offsetPercentage;
  final double strokeDashOffset;
  final Color32? color;
  final bool visible;
  final bool pointerEnabled;
  final bool antiAlias;
  final List<SvgPaintStep> paintOrder;
  final String? markerStartId;
  final String? markerMidId;
  final String? markerEndId;
  final double fontSize;
  final Map<String, String> customProps;

  _StyleState copyWith({
    SvgPaintSource? fill,
    double? fillOpacity,
    FillRule2D? fillRule,
    FillRule2D? clipRule,
    SvgPaintSource? stroke,
    double? strokeOpacity,
    double? strokeWidth,
    StrokeCap2D? strokeCap,
    StrokeJoin2D? strokeJoin,
    double? strokeMiterLimit,
    Float64List? Function()? strokeDashArray,
    double? strokeDashOffset,
    Color32? color,
    bool? visible,
    bool? antiAlias,
    List<SvgPaintStep>? paintOrder,
    String? Function()? markerStartId,
    String? Function()? markerMidId,
    String? Function()? markerEndId,
    double? fontSize,
  }) => _StyleState(
    fill: fill ?? this.fill,
    fillOpacity: fillOpacity ?? this.fillOpacity,
    fillRule: fillRule ?? this.fillRule,
    clipRule: clipRule ?? this.clipRule,
    stroke: stroke ?? this.stroke,
    strokeOpacity: strokeOpacity ?? this.strokeOpacity,
    strokeWidth: strokeWidth ?? this.strokeWidth,
    strokeCap: strokeCap ?? this.strokeCap,
    strokeJoin: strokeJoin ?? this.strokeJoin,
    strokeMiterLimit: strokeMiterLimit ?? this.strokeMiterLimit,
    strokeDashArray: strokeDashArray != null
        ? strokeDashArray()
        : this.strokeDashArray,
    strokeDashOffset: strokeDashOffset ?? this.strokeDashOffset,
    dashPercentages: dashPercentages,
    offsetPercentage: offsetPercentage,
    color: color ?? this.color,
    visible: visible ?? this.visible,
    pointerEnabled: pointerEnabled,
    antiAlias: antiAlias ?? this.antiAlias,
    paintOrder: paintOrder ?? this.paintOrder,
    markerStartId: markerStartId != null ? markerStartId() : this.markerStartId,
    markerMidId: markerMidId != null ? markerMidId() : this.markerMidId,
    markerEndId: markerEndId != null ? markerEndId() : this.markerEndId,
    fontSize: fontSize ?? this.fontSize,
  );
}

final class _ViewportMetrics {
  const _ViewportMetrics(this.width, this.height, [this.x = 0, this.y = 0]);
  final double x, y;
  final double width;
  final double height;
  double get diagonal => math.sqrt((width * width + height * height) * 0.5);
}

final class _SvgCompiler {
  _SvgCompiler(ParsedSvgXml parsed, this.options)
    : root = parsed.root,
      _idIndex = parsed.idIndex,
      _styleBlocks = parsed.styleBlocks,
      _diagnostics = List<SvgDiagnostic>.of(parsed.diagnostics);

  final XmlElementNode root;
  final SvgCompileOptions options;

  final Map<String, XmlElementNode> _idIndex;
  final List<String> _styleBlocks;
  SvgStylesheet _stylesheet = SvgStylesheet.empty;
  final _ancestors = <XmlElementNode>[];
  // A paint server inherits from its definition, not its first consumer.
  // Skip this index entirely for simple icons without resource styles.
  late final _parents = _indexParents();

  Map<XmlElementNode, XmlElementNode> _indexParents() {
    final parents = <XmlElementNode, XmlElementNode>{};
    void visit(XmlElementNode parent) {
      for (final child in parent.children) {
        parents[child] = parent;
        visit(child);
      }
    }

    visit(root);
    return parents;
  }

  Map<String, String> _resourceCss(XmlElementNode node) {
    if (_stylesheet.isEmpty) return parseInlineStyle(node.attributes['style']);
    final ancestors = <XmlElementNode>[];
    for (
      var parent = _parents[node];
      parent != null;
      parent = _parents[parent]
    ) {
      ancestors.add(parent);
    }
    return _stylesheet.resolveDeclarations(
      node,
      ancestors.reversed.toList(),
      parseSvgClassList(node.attributes['class']),
      inlineStyle: node.attributes['style'],
    );
  }

  final _defaultTokens = <String, Color32>{};
  final _geometries = <DartVectorPath>[];
  final _geometryPrimitives = <int, SvgPrimitive>{};
  final _shapeGeomCache = <XmlElementNode, int>{};
  final _useNodeCache = <_UseCacheKey, (SvgNode?, int)>{};
  final _gradients = <SvgGradientDef>[];
  final _gradientIndex = <(String, double, double), int>{};
  final _resolvingGradients = <String>{};
  final _clips = <SvgClipDef>[];
  final _clipIndex = <(String, double, double), int>{};
  final _resolvingClips = <String>{};
  final _masks = <SvgMaskDef>[];
  final _maskIndex = <(String, double, double), int>{};
  final _resolvingMasks = <String>{};
  final _filters = <SvgFilterDef>[];
  final _filterIndex = <(String, double, double), int>{};
  final _markers = <SvgMarkerDef>[];
  final _markerIndex = <(String, double, double), int>{};
  final _resolvingMarkers = <String>{};
  final _images = <SvgImageAsset>[];
  final _imageIndex = <String, int>{};
  final _patterns = <SvgPatternDef>[];
  final _patternIndex = <(String, double, double), int>{};
  final _resolvingPatterns = <String>{};
  final _animations = <SvgAnimatedNodeBinding>[];
  final _useStack = <String>{};
  final List<SvgDiagnostic> _diagnostics;

  int _expandedNodes = 0;
  int _totalSegments = 0;

  void _diag(
    SvgDiagnosticCode code,
    String message,
    XmlElementNode node, {
    String? attribute,
    SvgDiagnosticSeverity severity = SvgDiagnosticSeverity.warning,
  }) {
    _diagnostics.add(
      SvgDiagnostic(
        code: code,
        message: message,
        line: node.line,
        column: node.column,
        elementId: node.id,
        attribute: attribute,
        severity: severity,
      ),
    );
  }

  void _checkRefDepth(XmlElementNode node, {int gradientDepth = 0}) {
    final depth =
        _useStack.length +
        _resolvingClips.length +
        _resolvingMasks.length +
        _resolvingMarkers.length +
        _resolvingPatterns.length +
        gradientDepth;
    if (depth > options.limits.maxDepth) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message: 'Reference depth exceeds limit (${options.limits.maxDepth})',
          elementId: node.id,
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
  }

  void _countExpandedNode(XmlElementNode node, [int count = 1]) {
    _expandedNodes += count;
    if (_expandedNodes > options.limits.maxExpandedNodes) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message:
              'Expanded node count exceeds limit (${options.limits.maxExpandedNodes})',
          line: node.line,
          column: node.column,
          elementId: node.id,
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
  }

  static int _countSceneNodes(List<SvgNode> nodes) {
    var total = 0;
    for (final n in nodes) {
      total++;
      if (n is SvgGroupNode) total += _countSceneNodes(n.children);
    }
    return total;
  }

  double _rootFontSize = 16;
  double _vw = 300, _vh = 150;
  double? _length(
    String? raw, {
    required double reference,
    double fontSize = 16,
  }) => parseSvgLength(
    raw,
    reference: reference,
    fontSize: fontSize,
    rootFontSize: _rootFontSize,
    viewportWidth: _vw,
    viewportHeight: _vh,
  );

  bool _matchesConditions(XmlElementNode node) {
    if (node.attributes.containsKey('requiredExtensions')) return false;
    // No legacy SVG feature sets are advertised by this static renderer.
    if (node.attributes.containsKey('requiredFeatures') &&
        _ancestors.lastOrNull?.name == 'switch') {
      return false;
    }
    final languages = node.attributes['systemLanguage'];
    if (languages == null) return true;
    final locale = options.systemLanguage?.toLowerCase();
    return locale != null &&
        languages.split(',').any((v) {
          final tag = v.trim().toLowerCase();
          return tag.isNotEmpty &&
              (locale == tag || locale.startsWith('$tag-'));
        });
  }

  FastSvgScene compile() {
    if (_styleBlocks.isNotEmpty) {
      _stylesheet = SvgStylesheet.parseAll(
        _styleBlocks,
        onUnsupported: (selector) => _diag(
          SvgDiagnosticCode.unsupportedAttribute,
          'Unsupported CSS selector "$selector"',
          root,
          attribute: 'style',
        ),
      );
    }

    final viewBox = parseViewBox(root.attributes['viewBox']);
    final par = parsePreserveAspectRatio(
      root.attributes['preserveAspectRatio'],
    );
    final rootClasses = parseSvgClassList(root.attributes['class']);
    final rootInline = _resolveElementCss(root, rootClasses);
    final rawW = _prop(root, rootInline, 'width');
    final rawH = _prop(root, rootInline, 'height');
    _vw = viewBox?.width ?? 300;
    _vh = viewBox?.height ?? 150;
    final defaultW = viewBox?.width ?? 300.0;
    final defaultH = viewBox?.height ?? 150.0;
    final width =
        _length(rawW, reference: defaultW) ??
        (viewBox != null && viewBox.width > 0 ? viewBox.width : defaultW);
    final height =
        _length(rawH, reference: defaultH) ??
        (viewBox != null && viewBox.height > 0 ? viewBox.height : defaultH);

    final metrics = _ViewportMetrics(
      viewBox?.width ?? width,
      viewBox?.height ?? height,
      viewBox?.left ?? 0,
      viewBox?.top ?? 0,
    );

    _vw = metrics.width;
    _vh = metrics.height;
    final rootStyle = _resolveStyle(
      root,
      const _StyleState(),
      metrics,
      isRoot: true,
      inlineStyle: rootInline,
    );
    _rootFontSize = rootStyle.fontSize;
    for (final entry in rootStyle.customProps.entries) {
      final col = parseSvgColor(entry.value);
      if (col != null) _defaultTokens[entry.key] = col;
    }
    final rootColor = rootStyle.color;
    final childRootStyle = _StyleState(
      fill: rootStyle.fill,
      fillOpacity: rootStyle.fillOpacity,
      fillRule: rootStyle.fillRule,
      clipRule: rootStyle.clipRule,
      stroke: rootStyle.stroke,
      strokeOpacity: rootStyle.strokeOpacity,
      strokeWidth: rootStyle.strokeWidth,
      strokeCap: rootStyle.strokeCap,
      strokeJoin: rootStyle.strokeJoin,
      strokeMiterLimit: rootStyle.strokeMiterLimit,
      strokeDashArray: rootStyle.strokeDashArray,
      dashPercentages: rootStyle.dashPercentages,
      offsetPercentage: rootStyle.offsetPercentage,
      strokeDashOffset: rootStyle.strokeDashOffset,
      color: null,
      visible: rootStyle.visible,
      pointerEnabled: rootStyle.pointerEnabled,
      antiAlias: rootStyle.antiAlias,
      paintOrder: rootStyle.paintOrder,
      markerStartId: rootStyle.markerStartId,
      markerMidId: rootStyle.markerMidId,
      markerEndId: rootStyle.markerEndId,
      fontSize: rootStyle.fontSize,
      customProps: rootStyle.customProps,
    );
    final children = <SvgNode>[];
    _ancestors.add(root);
    try {
      for (final child in root.children) {
        final compiled = _compileElement(child, childRootStyle, metrics);
        if (compiled != null) children.add(compiled);
      }
    } finally {
      _ancestors.removeLast();
    }

    final opacityRaw = _prop(root, rootInline, 'opacity');
    final rootOpacity = opacityRaw == null
        ? 1.0
        : parseFractionOrPercent(
                _resolveCssVarString(opacityRaw, rootStyle.customProps),
              ) ??
              1.0;
    final clip = parseUrlRef(_prop(root, rootInline, 'clip-path'));
    final mask = parseUrlRef(_prop(root, rootInline, 'mask'));
    final filter = parseUrlRef(_prop(root, rootInline, 'filter'));
    if (width <= 0 ||
        height <= 0 ||
        viewBox?.isEmpty == true ||
        _prop(root, rootInline, 'display') == 'none') {
      children.clear();
    }
    final labels = <String>[];
    for (final tag in const ['title', 'desc']) {
      final text = root.children
          .where((n) => n.name == tag)
          .firstOrNull
          ?.textContent
          ?.trim();
      if (text != null && text.isNotEmpty) labels.add(text);
    }
    final rootTransform = _transform(
      root,
      rootInline,
      _ViewportMetrics(width, height),
      rootStyle,
    );
    final rootAnimIdx = _compileNodeAnimations(
      root,
      rootClasses,
      rootInline,
      metrics,
      rootStyle,
      baseOpacity: rootOpacity,
      baseStrokeDashOffset: rootStyle.strokeDashOffset,
    );
    final needsRootWrapper =
        rootOpacity != 1 ||
        clip != null ||
        mask != null ||
        filter != null ||
        rootAnimIdx != null;
    return FastSvgScene(
      semanticsLabel: labels.isEmpty ? null : labels.join('\n'),
      limits: options.limits,
      rootTransform: rootAnimIdx == null ? rootTransform : null,
      width: width,
      height: height,
      viewBox: viewBox,
      preserveAspectRatio: par,
      rootColor: rootColor,
      geometries: _geometries,
      gradients: _gradients,
      clips: _clips,
      masks: _masks,
      filters: _filters,
      markers: _markers,
      images: _images,
      patterns: _patterns,
      animations: _animations,
      disablesAnimationsOnReducedMotion:
          _stylesheet.disablesAnimationsOnReducedMotion,
      defaultTokens: _defaultTokens,
      children: !needsRootWrapper
          ? children
          : [
              SvgGroupNode(
                id: options.preserveIds ? root.id : null,
                classes: rootClasses.isEmpty
                    ? const []
                    : List<String>.unmodifiable(rootClasses),
                transform: rootAnimIdx != null ? rootTransform : null,
                opacity: rootOpacity,
                clipIndex: clip == null
                    ? null
                    : _resolveClipPath(clip, root, metrics),
                maskIndex: mask == null
                    ? null
                    : _resolveMask(mask, root, metrics),
                filterIndex: filter == null
                    ? null
                    : _resolveFilter(filter, root, metrics),
                animationIndex: rootAnimIdx,
                children: List.unmodifiable(children),
              ),
            ],
      diagnostics: _diagnostics,
    );
  }

  List<XmlElementNode> _ancestorsFor(XmlElementNode node) {
    if (identical(node, root)) return const [];
    if (_ancestors.isNotEmpty && identical(_parents[node], _ancestors.last)) {
      return _ancestors;
    }
    final ancestors = <XmlElementNode>[];
    for (
      var parent = _parents[node];
      parent != null;
      parent = _parents[parent]
    ) {
      ancestors.add(parent);
    }
    return ancestors.reversed.toList();
  }

  (Offset2D, Rect2D) _resolveTransformOriginAndBox(
    XmlElementNode node,
    Map<String, String> css,
    _ViewportMetrics vp,
    _StyleState style, {
    Rect2D Function()? bounds,
    bool hasStroke = false,
    double strokeWidth = 0,
  }) {
    final originRaw = _prop(node, css, 'transform-origin');
    final box = _prop(node, css, 'transform-box') ?? 'view-box';
    var ref = Rect2D.fromLTWH(vp.x, vp.y, vp.width, vp.height);
    if (box == 'fill-box' || box == 'stroke-box') {
      if (bounds != null) {
        ref = bounds();
        if (box == 'stroke-box' && hasStroke) {
          ref = ref.inflate(strokeWidth / 2);
        }
      }
    }
    if (originRaw == null) {
      return (Offset2D(ref.left, ref.top), ref);
    }
    final parts = _resolveCssVarString(
      originRaw,
      style.customProps,
    ).trim().split(RegExp(r'\s+'));
    String x = parts.first, y = parts.length > 1 ? parts[1] : 'center';
    if (x == 'top' || x == 'bottom' || y == 'left' || y == 'right') {
      final t = x;
      x = y;
      y = t;
    }
    double? coord(String v, double size, bool horizontal) {
      if (v == 'center') return size / 2;
      if (v == (horizontal ? 'left' : 'top')) return 0;
      if (v == (horizontal ? 'right' : 'bottom')) return size;
      return _length(v, reference: size, fontSize: style.fontSize);
    }

    final dx = coord(x, ref.width, true);
    final dy = coord(y, ref.height, false);
    if (dx == null || dy == null || parts.length > 2) {
      return (Offset2D(ref.left, ref.top), ref);
    }
    return (Offset2D(ref.left + dx, ref.top + dy), ref);
  }

  int? _compileNodeAnimations(
    XmlElementNode node,
    List<String> classes,
    Map<String, String> inline,
    _ViewportMetrics vp,
    _StyleState style, {
    required double baseOpacity,
    required double baseStrokeDashOffset,
    Rect2D Function()? bounds,
    Color32? baseFillColor,
    Color32? baseStrokeColor,
    bool hasStroke = false,
    double baseStrokeWidth = 1.0,
  }) {
    if (!_stylesheet.hasKeyframes) return null;

    final specs = <CssAnimationSpec>[];
    if (inline.containsKey('animation') ||
        inline.containsKey('animation-name')) {
      specs.addAll(
        parseCssAnimationSpecs(inline, customProps: style.customProps),
      );
    }
    final triggered = _stylesheet.resolveTriggeredAnimations(
      node,
      _ancestorsFor(node),
      classes,
    );
    for (final tr in triggered) {
      specs.addAll(
        parseCssAnimationSpecs(
          tr.declarations,
          customProps: style.customProps,
          hostCondition: tr.condition,
        ),
      );
    }
    if (specs.isEmpty) return null;

    final baseTranslate =
        parseCssTranslateProperty(
          _prop(node, inline, 'translate'),
          fontSize: style.fontSize,
        ) ??
        (CssLengthValue.zero, CssLengthValue.zero);
    final baseRotate =
        parseCssRotateProperty(_prop(node, inline, 'rotate')) ?? 0.0;
    final baseScale =
        parseCssScaleProperty(_prop(node, inline, 'scale')) ?? (1.0, 1.0);
    final baseTransformOps =
        parseCssTransformOps(
          _prop(node, inline, 'transform'),
          fontSize: style.fontSize,
        ) ??
        const <CssTransformOp>[];

    final compiledTracks = <CssAnimationTrack>[];
    for (final spec in specs) {
      final kf = _stylesheet.keyframes[spec.name];
      if (kf == null) continue;
      final track = compileCssAnimationTrack(
        spec: spec,
        keyframes: kf,
        baseOpacity: baseOpacity,
        baseStrokeDashOffset: baseStrokeDashOffset,
        baseTranslate: baseTranslate,
        baseRotate: baseRotate,
        baseScale: baseScale,
        baseTransformOps: baseTransformOps,
        baseFillColor: baseFillColor,
        baseStrokeColor: baseStrokeColor,
        baseStrokeWidth: baseStrokeWidth,
        fontSize: style.fontSize,
        customProps: style.customProps,
      );
      if (track != null) compiledTracks.add(track);
    }
    if (compiledTracks.isEmpty) return null;

    final (origin, refBox) = _resolveTransformOriginAndBox(
      node,
      inline,
      vp,
      style,
      bounds: bounds,
      hasStroke: hasStroke,
      strokeWidth: baseStrokeWidth,
    );
    final idx = _animations.length;
    _animations.add(
      SvgAnimatedNodeBinding(
        tracks: List<CssAnimationTrack>.unmodifiable(compiledTracks),
        transformOrigin: origin,
        referenceBox: refBox,
        baseTranslate: baseTranslate,
        baseRotate: baseRotate,
        baseScale: baseScale,
        baseTransformOps: baseTransformOps.isEmpty ? null : baseTransformOps,
      ),
    );
    return idx;
  }

  Map<String, String> _resolveElementCss(
    XmlElementNode node,
    List<String> classes,
  ) {
    final styleAttr = node.attributes['style'];
    if (_stylesheet.isEmpty) {
      if (styleAttr == null || styleAttr.isEmpty) return const {};
      return parseInlineStyle(styleAttr);
    }
    if (!identical(node, root) &&
        (_ancestors.isEmpty || !identical(_parents[node], _ancestors.last))) {
      return _resourceCss(node);
    }
    return _stylesheet.resolveDeclarations(
      node,
      _ancestors,
      classes,
      inlineStyle: styleAttr,
    );
  }

  String? _prop(XmlElementNode node, Map<String, String> inline, String name) =>
      inline[name] ?? node.attributes[name];

  String? _href(XmlElementNode node) =>
      node.attributes['href'] ?? node.attributes['xlink:href'];

  _StyleState _resolveStyle(
    XmlElementNode node,
    _StyleState parent,
    _ViewportMetrics vp, {
    bool isRoot = false,
    Map<String, String>? inlineStyle,
  }) {
    final attrs = node.attributes;
    final inline = inlineStyle ?? parseInlineStyle(attrs['style']);
    if (attrs.isEmpty && inline.isEmpty) return parent;

    String? fontSizeRaw;
    String? colorRaw;
    String? visRaw;
    String? shapeRenderingRaw;
    String? paintOrderRaw;
    String? fillRaw;
    String? fillOpRaw;
    String? fillRuleRaw;
    String? clipRuleRaw;
    String? strokeRaw;
    String? strokeOpRaw;
    String? strokeWidthRaw;
    String? capRaw;
    String? joinRaw;
    String? miterRaw;
    String? dashRaw;
    String? dashOffRaw;
    String? markerAll;
    String? mStart;
    String? mMid;
    String? mEnd;
    Map<String, String>? localCustomProps;
    var pointerEnabled = parent.pointerEnabled;
    var anyStyle = false;
    final hasInline = inline.isNotEmpty;
    for (var pass = 0; pass < (hasInline ? 2 : 1); pass++) {
      final source = pass == 0 ? attrs : inline;
      for (final entry in source.entries) {
        final key = entry.key;
        if (key.length > 2 &&
            key.codeUnitAt(0) == 0x2D &&
            key.codeUnitAt(1) == 0x2D) {
          (localCustomProps ??= Map<String, String>.of(
            parent.customProps,
          ))[key] = entry.value;
          anyStyle = true;
          continue;
        }
        switch (key) {
          case 'pointer-events':
            anyStyle = true;
            switch (entry.value) {
              case 'none':
                pointerEnabled = false;
              case 'auto' || 'visiblePainted':
                pointerEnabled = true;
              case 'inherit':
                pointerEnabled = parent.pointerEnabled;
              default:
                _diag(
                  SvgDiagnosticCode.unsupportedAttribute,
                  'Unsupported pointer-events value "${entry.value}"',
                  node,
                  attribute: key,
                );
            }
          case 'font-size':
            fontSizeRaw = entry.value;
            anyStyle = true;
          case 'color':
            colorRaw = entry.value;
            anyStyle = true;
          case 'visibility':
            visRaw = entry.value;
            anyStyle = true;
          case 'shape-rendering':
            shapeRenderingRaw = entry.value;
            anyStyle = true;
          case 'paint-order':
            paintOrderRaw = entry.value;
            anyStyle = true;
          case 'fill':
            fillRaw = entry.value;
            anyStyle = true;
          case 'fill-opacity':
            fillOpRaw = entry.value;
            anyStyle = true;
          case 'fill-rule':
            fillRuleRaw = entry.value;
            anyStyle = true;
          case 'clip-rule':
            clipRuleRaw = entry.value;
            anyStyle = true;
          case 'stroke':
            strokeRaw = entry.value;
            anyStyle = true;
          case 'stroke-opacity':
            strokeOpRaw = entry.value;
            anyStyle = true;
          case 'stroke-width':
            strokeWidthRaw = entry.value;
            anyStyle = true;
          case 'stroke-linecap':
            capRaw = entry.value;
            anyStyle = true;
          case 'stroke-linejoin':
            joinRaw = entry.value;
            anyStyle = true;
          case 'stroke-miterlimit':
            miterRaw = entry.value;
            anyStyle = true;
          case 'stroke-dasharray':
            dashRaw = entry.value;
            anyStyle = true;
          case 'stroke-dashoffset':
            dashOffRaw = entry.value;
            anyStyle = true;
          case 'marker':
            markerAll = entry.value;
            anyStyle = true;
          case 'marker-start':
            mStart = entry.value;
            anyStyle = true;
          case 'marker-mid':
            mMid = entry.value;
            anyStyle = true;
          case 'marker-end':
            mEnd = entry.value;
            anyStyle = true;
        }
      }
    }
    if (!anyStyle) return parent;

    var fill = parent.fill;
    var fillOpacity = parent.fillOpacity;
    var fillRule = parent.fillRule;
    var clipRule = parent.clipRule;
    var stroke = parent.stroke;
    var strokeOpacity = parent.strokeOpacity;
    var strokeWidth = parent.strokeWidth;
    var strokeCap = parent.strokeCap;
    var strokeJoin = parent.strokeJoin;
    var strokeMiterLimit = parent.strokeMiterLimit;
    var strokeDashArray = parent.strokeDashArray;
    var dashPercentages = parent.dashPercentages;
    var offsetPercentage = parent.offsetPercentage;
    var strokeDashOffset = parent.strokeDashOffset;
    var color = parent.color;
    var visible = parent.visible;
    var antiAlias = parent.antiAlias;
    var paintOrder = parent.paintOrder;
    var markerStartId = parent.markerStartId;
    var markerMidId = parent.markerMidId;
    var markerEndId = parent.markerEndId;
    var fontSize = parent.fontSize;
    final customProps = localCustomProps ?? parent.customProps;

    @pragma('vm:prefer-inline')
    String? resolveVal(String? raw) {
      if (raw == null || raw.length < 7) return raw;
      final c0 = raw.codeUnitAt(0);
      if (c0 != 0x76 && c0 != 0x56 && c0 > 0x20) return raw;
      return _resolveCssVarString(raw, customProps);
    }

    fontSizeRaw = resolveVal(fontSizeRaw);
    colorRaw = resolveVal(colorRaw);
    visRaw = resolveVal(visRaw);
    shapeRenderingRaw = resolveVal(shapeRenderingRaw);
    paintOrderRaw = resolveVal(paintOrderRaw);
    fillOpRaw = resolveVal(fillOpRaw);
    fillRuleRaw = resolveVal(fillRuleRaw);
    clipRuleRaw = resolveVal(clipRuleRaw);
    strokeOpRaw = resolveVal(strokeOpRaw);
    strokeWidthRaw = resolveVal(strokeWidthRaw);
    capRaw = resolveVal(capRaw);
    joinRaw = resolveVal(joinRaw);
    miterRaw = resolveVal(miterRaw);
    dashRaw = resolveVal(dashRaw);
    dashOffRaw = resolveVal(dashOffRaw);

    if (fontSizeRaw != null) {
      final fs = _length(fontSizeRaw, reference: fontSize, fontSize: fontSize);
      if (fs != null && fs > 0) fontSize = fs;
    }

    if (colorRaw != null && colorRaw != 'inherit') {
      final c = parseSvgColor(colorRaw);
      if (c != null) {
        color = c;
        if (fill is SvgCurrentColorPaint) {
          fill = SvgCurrentColorPaint(localColor: c);
        }
        if (stroke is SvgCurrentColorPaint) {
          stroke = SvgCurrentColorPaint(localColor: c);
        }
      } else {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid color "$colorRaw"',
          node,
          attribute: 'color',
        );
      }
    }

    if (visRaw != null && visRaw != 'inherit') {
      visible = visRaw == 'visible';
    }

    if (shapeRenderingRaw != null && shapeRenderingRaw != 'inherit') {
      antiAlias =
          shapeRenderingRaw != 'crispEdges' &&
          shapeRenderingRaw != 'optimizeSpeed';
    }

    if (paintOrderRaw != null && paintOrderRaw != 'inherit') {
      paintOrder = parsePaintOrder(paintOrderRaw);
    }

    if (fillRaw != null && fillRaw != 'inherit') {
      final parsed = _parsePaint(
        fillRaw,
        isRoot ? null : color,
        node,
        'fill',
        vp,
        customProps,
      );
      if (parsed != null) fill = parsed;
    }

    if (fillOpRaw != null && fillOpRaw != 'inherit') {
      final v = parseFractionOrPercent(fillOpRaw);
      if (v != null) fillOpacity = v;
    }

    if (fillRuleRaw != null && fillRuleRaw != 'inherit') {
      fillRule = fillRuleRaw == 'evenodd'
          ? FillRule2D.evenOdd
          : FillRule2D.nonZero;
    }

    if (clipRuleRaw != null && clipRuleRaw != 'inherit') {
      clipRule = clipRuleRaw == 'evenodd'
          ? FillRule2D.evenOdd
          : FillRule2D.nonZero;
    }

    if (strokeRaw != null && strokeRaw != 'inherit') {
      final parsed = _parsePaint(
        strokeRaw,
        isRoot ? null : color,
        node,
        'stroke',
        vp,
        customProps,
      );
      if (parsed != null) stroke = parsed;
    }

    if (strokeOpRaw != null && strokeOpRaw != 'inherit') {
      final v = parseFractionOrPercent(strokeOpRaw);
      if (v != null) strokeOpacity = v;
    }

    if (strokeWidthRaw != null && strokeWidthRaw != 'inherit') {
      final v = _length(
        strokeWidthRaw,
        reference: vp.diagonal,
        fontSize: fontSize,
      );
      if (v != null && v >= 0) {
        strokeWidth = v;
      } else {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid stroke-width "$strokeWidthRaw"',
          node,
          attribute: 'stroke-width',
        );
      }
    }

    if (capRaw != null && capRaw != 'inherit') {
      strokeCap = switch (capRaw) {
        'round' => StrokeCap2D.round,
        'square' => StrokeCap2D.square,
        _ => StrokeCap2D.butt,
      };
    }

    if (joinRaw != null &&
        !const {'inherit', 'round', 'miter', 'bevel'}.contains(joinRaw)) {
      _diag(
        SvgDiagnosticCode.unsupportedAttribute,
        'Unsupported stroke-linejoin "$joinRaw"',
        node,
        attribute: 'stroke-linejoin',
      );
    }
    if (joinRaw != null && joinRaw != 'inherit') {
      strokeJoin = switch (joinRaw) {
        'round' => StrokeJoin2D.round,
        'bevel' => StrokeJoin2D.bevel,
        _ => StrokeJoin2D.miter,
      };
    }

    if (miterRaw != null && miterRaw != 'inherit') {
      final v = double.tryParse(miterRaw.trim());
      if (v != null && v.isFinite && v >= 1.0) {
        strokeMiterLimit = v;
      }
    }

    if (dashRaw != null && dashRaw != 'inherit') {
      final trimmed = dashRaw.trim();
      if (trimmed == 'none') {
        strokeDashArray = null;
      } else {
        final parsed = _parseDashArray(trimmed, vp, fontSize, node);
        if (parsed != null) {
          strokeDashArray = parsed.isEmpty ? null : parsed;
          dashPercentages = trimmed.contains('%')
              ? trimmed
                    .split(RegExp(r'[\s,]+'))
                    .where((v) => v.isNotEmpty)
                    .map((v) => v.endsWith('%'))
                    .toList()
              : null;
        }
      }
    }

    if (dashOffRaw != null && dashOffRaw != 'inherit') {
      final v = _length(dashOffRaw, reference: vp.diagonal, fontSize: fontSize);
      if (v != null) {
        strokeDashOffset = v;
        offsetPercentage = dashOffRaw.trimRight().endsWith('%');
      }
    }

    if (markerAll != null && markerAll != 'inherit') {
      final id = markerAll == 'none' ? null : parseUrlRef(markerAll);
      markerStartId = id;
      markerMidId = id;
      markerEndId = id;
    }
    if (mStart != null && mStart != 'inherit') {
      markerStartId = mStart == 'none' ? null : parseUrlRef(mStart);
    }
    if (mMid != null && mMid != 'inherit') {
      markerMidId = mMid == 'none' ? null : parseUrlRef(mMid);
    }
    if (mEnd != null && mEnd != 'inherit') {
      markerEndId = mEnd == 'none' ? null : parseUrlRef(mEnd);
    }

    return _StyleState(
      fill: fill,
      fillOpacity: fillOpacity,
      fillRule: fillRule,
      clipRule: clipRule,
      stroke: stroke,
      strokeOpacity: strokeOpacity,
      strokeWidth: strokeWidth,
      strokeCap: strokeCap,
      strokeJoin: strokeJoin,
      strokeMiterLimit: strokeMiterLimit,
      strokeDashArray: strokeDashArray,
      dashPercentages: dashPercentages,
      offsetPercentage: offsetPercentage,
      strokeDashOffset: strokeDashOffset,
      color: color,
      visible: visible,
      pointerEnabled: pointerEnabled,
      antiAlias: antiAlias,
      paintOrder: paintOrder,
      markerStartId: markerStartId,
      markerMidId: markerMidId,
      markerEndId: markerEndId,
      fontSize: fontSize,
      customProps: customProps,
    );
  }

  String _resolveCssVarString(
    String raw,
    Map<String, String> customProps, [
    int depth = 0,
  ]) {
    if (depth >= 8) return raw;
    final ref = parseCssVarRef(raw);
    if (ref == null) return raw;
    final declared = customProps[ref.name];
    if (declared != null && declared.isNotEmpty) {
      return _resolveCssVarString(declared, customProps, depth + 1);
    }
    if (ref.fallback != null) {
      return _resolveCssVarString(ref.fallback!, customProps, depth + 1);
    }
    return raw;
  }

  Float64List? _parseDashArray(
    String raw,
    _ViewportMetrics vp,
    double fontSize,
    XmlElementNode node,
  ) {
    final vals = <double>[];
    final len = raw.length;
    var p = 0;
    while (p < len) {
      while (p < len) {
        final ch = raw.codeUnitAt(p);
        if (ch == 0x20 ||
            ch == 0x09 ||
            ch == 0x0A ||
            ch == 0x0D ||
            ch == 0x2C) {
          p++;
        } else {
          break;
        }
      }
      if (p >= len) break;
      final start = p;
      while (p < len) {
        final ch = raw.codeUnitAt(p);
        if (ch == 0x20 ||
            ch == 0x09 ||
            ch == 0x0A ||
            ch == 0x0D ||
            ch == 0x2C) {
          break;
        }
        p++;
      }
      final tok = raw.substring(start, p);
      final v = _length(tok, reference: vp.diagonal, fontSize: fontSize);
      if (v == null || v < 0) {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid stroke-dasharray token "$tok"',
          node,
          attribute: 'stroke-dasharray',
        );
        return null;
      }
      vals.add(v);
    }
    if (vals.isEmpty) return null;
    var sum = 0.0;
    for (final v in vals) {
      sum += v;
    }
    if (sum <= 0.0) return Float64List(0);
    if (vals.length.isOdd) {
      vals.addAll(List<double>.of(vals));
    }
    return Float64List.fromList(vals);
  }

  SvgPaintSource? _parsePaint(
    String raw,
    Color32? inheritedColor,
    XmlElementNode node,
    String attr,
    _ViewportMetrics vp,
    Map<String, String> customProps, [
    int varDepth = 0,
    bool allowServer = true,
  ]) {
    final s = raw.trim();
    if (s == 'context-fill' || s == 'context-stroke') {
      return SvgContextPaint(s == 'context-stroke');
    }
    if (s == 'none') return const SvgNoPaint();
    if (s.toLowerCase() == 'currentcolor') {
      return SvgCurrentColorPaint(localColor: inheritedColor);
    }
    if (varDepth < 8) {
      final varRef = parseCssVarRef(s);
      if (varRef != null) {
        final declared = customProps[varRef.name];
        SvgPaintSource fallback = const SvgNoPaint();
        final fbRaw = declared ?? varRef.fallback;
        if (fbRaw != null && fbRaw.isNotEmpty) {
          fallback =
              _parsePaint(
                fbRaw,
                inheritedColor,
                node,
                attr,
                vp,
                customProps,
                varDepth + 1,
                allowServer,
              ) ??
              const SvgNoPaint();
        }
        return SvgTokenPaint(varRef.name, fallback: fallback);
      }
    }
    final urlId = allowServer ? parseUrlRef(s) : null;
    if (urlId != null) {
      final targetEl = _idIndex[urlId];
      if (targetEl != null && targetEl.name == 'pattern') {
        final patIdx = _resolvePattern(urlId, node, vp);
        if (patIdx != null) return SvgPatternPaint(patIdx);
      } else {
        final gradIdx = _resolveGradient(urlId, node, vp);
        if (gradIdx != null) return SvgGradientPaint(gradIdx);
      }
      final close = s.indexOf(')');
      if (close > 0 && close + 1 < s.length) {
        final tail = s.substring(close + 1).trim();
        if (tail.isNotEmpty) {
          return _parsePaint(
            tail,
            inheritedColor,
            node,
            attr,
            vp,
            customProps,
            varDepth,
            false,
          );
        }
      }
      return const SvgNoPaint();
    }
    final color = parseSvgColor(s);
    if (color != null) return SvgSolidPaint(color);
    _diag(
      SvgDiagnosticCode.invalidValue,
      'Unsupported or invalid paint "$raw"',
      node,
      attribute: attr,
    );
    return null;
  }

  // Only color and custom properties inherit here. Resolving an entire
  // shape style could recursively request the same paint server.
  (Color32?, Map<String, String>) _stopScope(XmlElementNode element) {
    final chain = <XmlElementNode>[];
    for (XmlElementNode? e = element; e != null && e != root; e = _parents[e]) {
      chain.add(e);
    }
    Color32? color;
    final props = <String, String>{};
    for (final e in [root, ...chain.reversed]) {
      final css = _resourceCss(e);
      for (final entry in css.entries) {
        if (entry.key.startsWith('--')) props[entry.key] = entry.value;
      }
      final raw = _prop(e, css, 'color');
      if (e != root && raw != null) {
        color = parseSvgColor(_resolveCssVarString(raw, props)) ?? color;
      }
    }
    return (color, props);
  }

  int? _resolveGradient(
    String id,
    XmlElementNode refNode,
    _ViewportMetrics vp,
  ) {
    if (_gradientIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null ||
        (target.name != 'linearGradient' && target.name != 'radialGradient')) {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'Gradient reference "#$id" not found',
        refNode,
      );
      return null;
    }
    if (!_resolvingGradients.add(id)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic gradient href reference involving "#$id"',
        target,
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    try {
      _checkRefDepth(target, gradientDepth: 1);
      final chain = <XmlElementNode>[target];
      var cur = target;
      final seen = <String>{id};
      while (true) {
        final href = _href(cur);
        if (href == null || !href.startsWith('#')) break;
        final nextId = href.substring(1);
        if (!seen.add(nextId)) {
          _diag(
            SvgDiagnosticCode.cycleDetected,
            'Cyclic gradient href chain at "#$nextId"',
            cur,
            severity: SvgDiagnosticSeverity.error,
          );
          break;
        }
        final next = _idIndex[nextId];
        if (next == null ||
            (next.name != 'linearGradient' && next.name != 'radialGradient')) {
          break;
        }
        _checkRefDepth(next, gradientDepth: chain.length + 1);
        chain.add(next);
        cur = next;
      }

      String? attr(String name) {
        for (final el in chain) {
          final v = el.attributes[name];
          if (v != null) return v;
        }
        return null;
      }

      final stops = <SvgGradientStop>[];
      for (final el in chain) {
        final stopEls = el.children.where((c) => c.name == 'stop').toList();
        if (stopEls.isNotEmpty) {
          var prevOffset = 0.0;
          final (inheritedColor, inheritedProps) = _stopScope(el);
          for (final stop in stopEls) {
            final inline = _resourceCss(stop);
            final rawOff =
                parseFractionOrPercent(stop.attributes['offset']) ?? 0.0;
            final off = rawOff < prevOffset ? prevOffset : rawOff;
            prevOffset = off;
            final colorRaw = _prop(stop, inline, 'stop-color') ?? '#000000';
            final localProps = inline.keys.any((key) => key.startsWith('--'))
                ? {...inheritedProps, ...inline}
                : inheritedProps;
            final tokName = parseCssVarRef(colorRaw)?.name;
            final effectiveRaw = _resolveCssVarString(colorRaw, localProps);
            final isCur = effectiveRaw.trim().toLowerCase() == 'currentcolor';
            final localColor = _prop(stop, inline, 'color');
            final color = localColor == null
                ? inheritedColor
                : parseSvgColor(_resolveCssVarString(localColor, localProps)) ??
                      inheritedColor;
            final col =
                (isCur ? color : parseSvgColor(effectiveRaw)) ??
                const Color32(0xFF000000);
            final opacityRaw = _prop(stop, inline, 'stop-opacity') ?? '1';
            final op =
                parseFractionOrPercent(
                  _resolveCssVarString(opacityRaw, localProps),
                ) ??
                1.0;
            stops.add(
              SvgGradientStop(
                offset: off,
                color: col,
                opacity: op,
                isCurrentColor: isCur && color == null,
                tokenName: tokName,
              ),
            );
          }
          break;
        }
      }

      final isRadial = target.name == 'radialGradient';
      final units = attr('gradientUnits') == 'userSpaceOnUse'
          ? SvgUnits.userSpaceOnUse
          : SvgUnits.objectBoundingBox;
      final tileMode = switch (attr('spreadMethod')) {
        'reflect' => TileMode2D.mirror,
        'repeat' => TileMode2D.repeat,
        _ => TileMode2D.clamp,
      };
      final gradTransform = parseSvgTransform(attr('gradientTransform'));

      double coord(String? raw, double fallback, double refLen) {
        if (raw == null) return fallback;
        final s = raw.trim();
        if (units == SvgUnits.objectBoundingBox) {
          if (s.endsWith('%')) {
            final v = double.tryParse(s.substring(0, s.length - 1).trim());
            return (v != null && v.isFinite) ? v / 100.0 : fallback;
          }
          final v = double.tryParse(s);
          return (v != null && v.isFinite) ? v : fallback;
        }
        return _length(s, reference: refLen) ?? fallback;
      }

      final fr = isRadial ? coord(attr('fr'), 0.0, vp.diagonal) : 0.0;
      if (fr < 0 || !fr.isFinite) {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid focal radius',
          target,
          attribute: 'fr',
        );
      }
      final def = isRadial
          ? SvgGradientDef(
              isRadial: true,
              units: units,
              tileMode: tileMode,
              stops: List.unmodifiable(stops),
              cx: coord(
                attr('cx'),
                units == SvgUnits.objectBoundingBox ? 0.5 : vp.width * 0.5,
                vp.width,
              ),
              cy: coord(
                attr('cy'),
                units == SvgUnits.objectBoundingBox ? 0.5 : vp.height * 0.5,
                vp.height,
              ),
              r: coord(
                attr('r'),
                units == SvgUnits.objectBoundingBox ? 0.5 : vp.diagonal * 0.5,
                vp.diagonal,
              ),
              fx: attr('fx') == null
                  ? null
                  : coord(
                      attr('fx'),
                      units == SvgUnits.objectBoundingBox
                          ? 0.5
                          : vp.width * 0.5,
                      vp.width,
                    ),
              fy: attr('fy') == null
                  ? null
                  : coord(
                      attr('fy'),
                      units == SvgUnits.objectBoundingBox
                          ? 0.5
                          : vp.height * 0.5,
                      vp.height,
                    ),
              fr: fr < 0 || !fr.isFinite ? 0.0 : fr,
              transform: gradTransform,
            )
          : SvgGradientDef(
              isRadial: false,
              units: units,
              tileMode: tileMode,
              stops: List.unmodifiable(stops),
              x1: coord(attr('x1'), 0.0, vp.width),
              y1: coord(attr('y1'), 0.0, vp.height),
              x2: coord(
                attr('x2'),
                units == SvgUnits.objectBoundingBox ? 1.0 : vp.width,
                vp.width,
              ),
              y2: coord(attr('y2'), 0.0, vp.height),
              transform: gradTransform,
            );

      final idx = _gradients.length;
      _gradients.add(def);
      _gradientIndex[(id, vp.width, vp.height)] = idx;
      return idx;
    } finally {
      _resolvingGradients.remove(id);
    }
  }

  int? _resolveClipPath(
    String id,
    XmlElementNode refNode,
    _ViewportMetrics vp,
  ) {
    if (_clipIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null || target.name != 'clipPath') {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'clipPath reference "#$id" not found',
        refNode,
      );
      return null;
    }
    if (!_resolvingClips.add(id)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic clipPath reference involving "#$id"',
        target,
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    try {
      _checkRefDepth(target);
      final units = target.attributes['clipPathUnits'] == 'objectBoundingBox'
          ? SvgUnits.objectBoundingBox
          : SvgUnits.userSpaceOnUse;
      final clipVp = units == SvgUnits.objectBoundingBox
          ? const _ViewportMetrics(1.0, 1.0)
          : vp;
      final clipStyle = _resourceCss(target);
      final parentClipRef = parseUrlRef(_prop(target, clipStyle, 'clip-path'));
      final parentClipIdx = parentClipRef == null
          ? null
          : _resolveClipPath(parentClipRef, target, vp);

      final (_, clipRootProps) = _stopScope(target);
      var clipFontSize = 16.0;
      final clipFsRaw = _prop(target, clipStyle, 'font-size');
      if (clipFsRaw != null && clipFsRaw != 'inherit') {
        final fs = _length(
          _resolveCssVarString(clipFsRaw, clipRootProps),
          reference: clipFontSize,
          fontSize: clipFontSize,
        );
        if (fs != null && fs > 0) clipFontSize = fs;
      }

      Affine2D? combineXf(Affine2D? a, Affine2D? b) => switch ((a, b)) {
        (null, null) => null,
        (final x?, null) => x,
        (null, final y?) => y,
        (final x?, final y?) => x * y,
      };

      final children = <SvgClipChild>[];
      void collectClipChild(
        XmlElementNode child,
        Affine2D? parentXf,
        FillRule2D inheritedRule,
        double inheritedFontSize,
        Map<String, String> inheritedProps,
      ) {
        _countExpandedNode(child);
        if (!_matchesConditions(child)) return;
        final inline = _resourceCss(child);
        if (_prop(child, inline, 'display') == 'none' ||
            _prop(child, inline, 'visibility') == 'hidden') {
          return;
        }
        final props = inline.keys.any((k) => k.startsWith('--'))
            ? {...inheritedProps, ...inline}
            : inheritedProps;
        var fontSize = inheritedFontSize;
        final fsRaw = _prop(child, inline, 'font-size');
        if (fsRaw != null && fsRaw != 'inherit') {
          final fs = _length(
            _resolveCssVarString(fsRaw, props),
            reference: fontSize,
            fontSize: fontSize,
          );
          if (fs != null && fs > 0) fontSize = fs;
        }
        final ruleRaw = _prop(child, inline, 'clip-rule');
        final rule = ruleRaw == null || ruleRaw == 'inherit'
            ? inheritedRule
            : (ruleRaw == 'evenodd' ? FillRule2D.evenOdd : FillRule2D.nonZero);

        if (child.name == 'g' || child.name == 'a' || child.name == 'switch') {
          final ownXf = _transformWithScope(
            child,
            inline,
            clipVp,
            fontSize,
            props,
          );
          final xf = combineXf(parentXf, ownXf);
          for (final grandChild in child.children) {
            if (child.name == 'switch' && !_matchesConditions(grandChild)) {
              continue;
            }
            collectClipChild(grandChild, xf, rule, fontSize, props);
            if (child.name == 'switch') break;
          }
          return;
        }
        if (child.name == 'use') {
          final ownXf = _transformWithScope(
            child,
            inline,
            clipVp,
            fontSize,
            props,
          );
          final xf = combineXf(parentXf, ownXf);
          final href = _href(child);
          if (href != null && href.startsWith('#')) {
            final refId = href.substring(1);
            final useTarget = _idIndex[refId];
            if (useTarget != null && _useStack.add(refId)) {
              try {
                _checkRefDepth(child);
                final ux =
                    _length(
                      child.attributes['x'],
                      reference: clipVp.width,
                      fontSize: fontSize,
                    ) ??
                    0.0;
                final uy =
                    _length(
                      child.attributes['y'],
                      reference: clipVp.height,
                      fontSize: fontSize,
                    ) ??
                    0.0;
                final useXf = (ux != 0 || uy != 0)
                    ? (xf ?? Affine2D.identity) * Affine2D(1, 0, 0, 1, ux, uy)
                    : xf;
                collectClipChild(useTarget, useXf, rule, fontSize, props);
              } finally {
                _useStack.remove(refId);
              }
            }
          }
          return;
        }
        final geomIdx = _compileShapeGeometry(
          child,
          clipVp,
          fontSize,
          inline,
          props,
        );
        if (geomIdx != null) {
          final ownXf = _transformWithScope(
            child,
            inline,
            clipVp,
            fontSize,
            props,
            bounds: () => _geometries[geomIdx].getBounds(),
          );
          final xf = combineXf(parentXf, ownXf);
          children.add(
            SvgClipChild(geometryIndex: geomIdx, fillRule: rule, transform: xf),
          );
        }
      }

      final clipXf = _transformWithScope(
        target,
        clipStyle,
        clipVp,
        clipFontSize,
        clipRootProps,
      );
      final clipRule = _prop(target, clipStyle, 'clip-rule') == 'evenodd'
          ? FillRule2D.evenOdd
          : FillRule2D.nonZero;
      for (final child in target.children) {
        collectClipChild(child, clipXf, clipRule, clipFontSize, clipRootProps);
      }

      final idx = _clips.length;
      _clips.add(
        SvgClipDef(
          units: units,
          children: List.unmodifiable(children),
          parentClipIndex: parentClipIdx,
        ),
      );
      _clipIndex[(id, vp.width, vp.height)] = idx;
      return idx;
    } finally {
      _resolvingClips.remove(id);
    }
  }

  int? _resolveMask(String id, XmlElementNode refNode, _ViewportMetrics vp) {
    if (_maskIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null || target.name != 'mask') {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'mask reference "#$id" not found',
        refNode,
      );
      return null;
    }
    if (!_resolvingMasks.add(id)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic mask reference involving "#$id"',
        target,
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    try {
      _checkRefDepth(target);
      final inline = _resourceCss(target);
      final units = target.attributes['maskUnits'] == 'userSpaceOnUse'
          ? SvgUnits.userSpaceOnUse
          : SvgUnits.objectBoundingBox;
      final contentUnits =
          target.attributes['maskContentUnits'] == 'objectBoundingBox'
          ? SvgUnits.objectBoundingBox
          : SvgUnits.userSpaceOnUse;
      final maskTypeRaw = _prop(target, inline, 'mask-type');
      final maskType = maskTypeRaw == 'alpha'
          ? SvgMaskType.alpha
          : SvgMaskType.luminance;

      double regionCoord(
        String attr,
        double defBBox,
        double defUser,
        double ref,
      ) {
        final raw = target.attributes[attr];
        if (units == SvgUnits.objectBoundingBox) {
          if (raw == null) return defBBox;
          final s = raw.trim();
          if (s.endsWith('%')) {
            final v = double.tryParse(s.substring(0, s.length - 1).trim());
            return (v != null && v.isFinite) ? v / 100.0 : defBBox;
          }
          final v = double.tryParse(s);
          return (v != null && v.isFinite) ? v : defBBox;
        }
        return _length(raw, reference: ref) ?? defUser;
      }

      final x = regionCoord('x', -0.1, -0.1 * vp.width, vp.width);
      final y = regionCoord('y', -0.1, -0.1 * vp.height, vp.height);
      final w = regionCoord('width', 1.2, 1.2 * vp.width, vp.width);
      final h = regionCoord('height', 1.2, 1.2 * vp.height, vp.height);

      final contentVp = contentUnits == SvgUnits.objectBoundingBox
          ? const _ViewportMetrics(1.0, 1.0)
          : vp;
      final maskStyle = _resolveStyle(
        target,
        const _StyleState(),
        contentVp,
        inlineStyle: inline,
      );
      final kids = <SvgNode>[];
      for (final child in target.children) {
        final compiled = _compileElement(child, maskStyle, contentVp);
        if (compiled != null) kids.add(compiled);
      }

      final idx = _masks.length;
      _masks.add(
        SvgMaskDef(
          units: units,
          contentUnits: contentUnits,
          maskType: maskType,
          x: x,
          y: y,
          width: w,
          height: h,
          children: List.unmodifiable(kids),
        ),
      );
      _maskIndex[(id, vp.width, vp.height)] = idx;
      return idx;
    } finally {
      _resolvingMasks.remove(id);
    }
  }

  int? _resolveFilter(String id, XmlElementNode refNode, _ViewportMetrics vp) {
    if (_filterIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null || target.name != 'filter') {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'filter reference "#$id" not found',
        refNode,
      );
      return null;
    }

    final units = target.attributes['filterUnits'] == 'userSpaceOnUse'
        ? SvgUnits.userSpaceOnUse
        : SvgUnits.objectBoundingBox;
    final primUnits = target.attributes['primitiveUnits'] == 'objectBoundingBox'
        ? SvgUnits.objectBoundingBox
        : SvgUnits.userSpaceOnUse;

    double regionCoord(
      String attr,
      double defBBox,
      double defUser,
      double ref,
    ) {
      final raw = target.attributes[attr];
      if (units == SvgUnits.objectBoundingBox) {
        if (raw == null) return defBBox;
        final s = raw.trim();
        if (s.endsWith('%')) {
          final v = double.tryParse(s.substring(0, s.length - 1).trim());
          return (v != null && v.isFinite) ? v / 100.0 : defBBox;
        }
        final v = double.tryParse(s);
        return (v != null && v.isFinite) ? v : defBBox;
      }
      return _length(raw, reference: ref) ?? defUser;
    }

    final x = regionCoord('x', -0.1, -0.1 * vp.width, vp.width);
    final y = regionCoord('y', -0.1, -0.1 * vp.height, vp.height);
    final w = regionCoord('width', 1.2, 1.2 * vp.width, vp.width);
    final h = regionCoord('height', 1.2, 1.2 * vp.height, vp.height);

    if (target.children.length > options.limits.maxDepth) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message:
              'Filter exceeds primitive limit (${options.limits.maxDepth})',
          elementId: id,
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
    final (_, filterProps) = _stopScope(target);
    final primitives = <SvgFilterPrimitive>[];
    for (final child in target.children) {
      final inline = _resourceCss(child);
      final localProps = inline.keys.any((k) => k.startsWith('--'))
          ? {...filterProps, ...inline}
          : filterProps;
      final result = child.attributes['result'];
      for (final key in const ['in', 'in2']) {
        final input = child.attributes[key];
        if (const {
          'FillPaint',
          'StrokePaint',
          'BackgroundImage',
          'BackgroundAlpha',
        }.contains(input)) {
          _diag(
            SvgDiagnosticCode.unsupportedAttribute,
            'Unsupported filter input "$input"',
            child,
            attribute: key,
          );
        }
      }
      final in1 = child.attributes['in'];
      switch (child.name) {
        case 'feGaussianBlur':
          final nums = child.attributes['stdDeviation'] == null
              ? const <double>[]
              : parseNumberList(child.attributes['stdDeviation']!);
          final sx = nums.isNotEmpty ? nums[0] : 0.0;
          final sy = nums.length >= 2 ? nums[1] : sx;
          primitives.add(
            FeGaussianBlur(
              input: in1,
              stdDeviationX: sx,
              stdDeviationY: sy,
              result: result,
            ),
          );

        case 'feOffset':
          final refW = primUnits == SvgUnits.objectBoundingBox ? 1.0 : vp.width;
          final refH = primUnits == SvgUnits.objectBoundingBox
              ? 1.0
              : vp.height;
          final dx = _length(child.attributes['dx'], reference: refW) ?? 0.0;
          final dy = _length(child.attributes['dy'], reference: refH) ?? 0.0;
          primitives.add(FeOffset(input: in1, dx: dx, dy: dy, result: result));

        case 'feFlood':
          final colorRaw = _prop(child, inline, 'flood-color') ?? '#000000';
          final tokName = parseCssVarRef(colorRaw)?.name;
          final effectiveRaw = _resolveCssVarString(colorRaw, localProps);
          final isCur = effectiveRaw.trim().toLowerCase() == 'currentcolor';
          final col = isCur
              ? const Color32(0xFF000000)
              : (parseSvgColor(effectiveRaw) ?? const Color32(0xFF000000));
          final opRaw = _prop(child, inline, 'flood-opacity');
          final op = opRaw == null
              ? 1.0
              : (parseFractionOrPercent(
                      _resolveCssVarString(opRaw, localProps),
                    ) ??
                    1.0);
          primitives.add(
            FeFlood(
              color: col,
              opacity: op,
              isCurrentColor: isCur,
              tokenName: tokName,
              result: result,
            ),
          );

        case 'feComposite':
          final opRaw = (child.attributes['operator'] ?? 'over').trim();
          final op = switch (opRaw) {
            'over' => FeCompositeOp.over,
            'in' => FeCompositeOp.inOp,
            'out' => FeCompositeOp.outOp,
            'atop' => FeCompositeOp.atop,
            'xor' => FeCompositeOp.xor,
            'lighter' => FeCompositeOp.lighter,
            _ => null,
          };
          if (op == null) {
            _diag(
              SvgDiagnosticCode.unsupportedAttribute,
              'feComposite operator "$opRaw" is not yet supported',
              child,
              attribute: 'operator',
            );
          } else {
            primitives.add(
              FeComposite(
                input1: in1,
                input2: child.attributes['in2'],
                operator: op,
                result: result,
              ),
            );
          }

        case 'feBlend':
          final mode =
              parseMixBlendMode(child.attributes['mode']) ??
              BlendMode2D.srcOver;
          primitives.add(
            FeBlend(
              input1: in1,
              input2: child.attributes['in2'],
              mode: mode,
              result: result,
            ),
          );

        case 'feMerge':
          final inputs = [
            for (final node in child.children)
              if (node.name == 'feMergeNode') node.attributes['in'],
          ];
          primitives.add(FeMerge(inputs: inputs, result: result));

        case 'feColorMatrix':
          final type = child.attributes['type'] ?? 'matrix';
          final matrix = buildSvgColorMatrix(type, child.attributes['values']);
          if (matrix != null) {
            primitives.add(
              FeColorMatrix(input: in1, matrix: matrix, result: result),
            );
          } else {
            _diag(
              SvgDiagnosticCode.invalidValue,
              'Invalid feColorMatrix type="$type" values',
              child,
            );
          }

        case 'feDropShadow':
          final refW = primUnits == SvgUnits.objectBoundingBox ? 1.0 : vp.width;
          final refH = primUnits == SvgUnits.objectBoundingBox
              ? 1.0
              : vp.height;
          final dx = _length(child.attributes['dx'], reference: refW) ?? 2.0;
          final dy = _length(child.attributes['dy'], reference: refH) ?? 2.0;
          final nums = child.attributes['stdDeviation'] == null
              ? const <double>[2.0]
              : parseNumberList(child.attributes['stdDeviation']!);
          final sx = nums.isNotEmpty ? nums[0] : 2.0;
          final sy = nums.length >= 2 ? nums[1] : sx;
          final colorRaw = _prop(child, inline, 'flood-color') ?? '#000000';
          final tokName = parseCssVarRef(colorRaw)?.name;
          final effectiveRaw = _resolveCssVarString(colorRaw, localProps);
          final isCur = effectiveRaw.trim().toLowerCase() == 'currentcolor';
          final col = isCur
              ? const Color32(0xFF000000)
              : (parseSvgColor(effectiveRaw) ?? const Color32(0xFF000000));
          final opRaw = _prop(child, inline, 'flood-opacity');
          final op = opRaw == null
              ? 1.0
              : (parseFractionOrPercent(
                      _resolveCssVarString(opRaw, localProps),
                    ) ??
                    1.0);
          primitives.add(
            FeDropShadow(
              input: in1,
              dx: dx,
              dy: dy,
              stdDeviationX: sx,
              stdDeviationY: sy,
              color: col,
              opacity: op,
              isCurrentColor: isCur,
              tokenName: tokName,
              result: result,
            ),
          );

        default:
          _diag(
            SvgDiagnosticCode.unsupportedElement,
            'Filter primitive <${child.name}> is not yet supported',
            child,
          );
      }
    }

    final idx = _filters.length;
    _filters.add(
      SvgFilterDef(
        units: units,
        primitiveUnits: primUnits,
        x: x,
        y: y,
        width: w,
        height: h,
        primitives: List.unmodifiable(primitives),
      ),
    );
    _filterIndex[(id, vp.width, vp.height)] = idx;
    return idx;
  }

  int? _resolveMarker(String id, XmlElementNode refNode, _ViewportMetrics vp) {
    if (_markerIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null || target.name != 'marker') {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'marker reference "#$id" not found',
        refNode,
      );
      return null;
    }
    if (!_resolvingMarkers.add(id)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic marker reference involving "#$id"',
        target,
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    try {
      _checkRefDepth(target);
      final mw =
          _length(target.attributes['markerWidth'], reference: vp.width) ?? 3.0;
      final mh =
          _length(target.attributes['markerHeight'], reference: vp.height) ??
          3.0;
      final vb = parseViewBox(target.attributes['viewBox']);
      final par = parsePreserveAspectRatio(
        target.attributes['preserveAspectRatio'],
      );
      final childVp = _ViewportMetrics(
        vb?.width ?? mw,
        vb?.height ?? mh,
        vb?.left ?? 0,
        vb?.top ?? 0,
      );
      final refX =
          _length(target.attributes['refX'], reference: childVp.width) ?? 0.0;
      final refY =
          _length(target.attributes['refY'], reference: childVp.height) ?? 0.0;
      final units = target.attributes['markerUnits'] == 'userSpaceOnUse'
          ? SvgMarkerUnits.userSpaceOnUse
          : SvgMarkerUnits.strokeWidth;

      final orientRaw = (target.attributes['orient'] ?? '0').trim();
      final SvgMarkerOrientMode orientMode;
      var orientAngle = 0.0;
      if (orientRaw == 'auto') {
        orientMode = SvgMarkerOrientMode.auto;
      } else if (orientRaw == 'auto-start-reverse') {
        orientMode = SvgMarkerOrientMode.autoStartReverse;
      } else {
        orientMode = SvgMarkerOrientMode.angle;
        final angle = parseSvgAngle(orientRaw);
        if (angle == null) {
          _diag(
            SvgDiagnosticCode.invalidValue,
            'Invalid marker angle "$orientRaw"',
            target,
            attribute: 'orient',
          );
        }
        orientAngle = angle ?? 0;
      }

      final overflow = target.attributes['overflow'];
      final overflowVisible = overflow == 'visible' || overflow == 'auto';
      final markerStyle = _resolveStyle(
        target,
        const _StyleState(),
        childVp,
        inlineStyle: _resourceCss(target),
      );
      final kids = <SvgNode>[];
      for (final child in target.children) {
        final compiled = _compileElement(child, markerStyle, childVp);
        if (compiled != null) kids.add(compiled);
      }

      final idx = _markers.length;
      _markers.add(
        SvgMarkerDef(
          refX: refX,
          refY: refY,
          markerWidth: mw,
          markerHeight: mh,
          viewBox: vb,
          preserveAspectRatio: par,
          units: units,
          orientMode: orientMode,
          orientAngleDegrees: orientAngle,
          overflowVisible: overflowVisible,
          children: List.unmodifiable(kids),
        ),
      );
      _markerIndex[(id, vp.width, vp.height)] = idx;
      return idx;
    } finally {
      _resolvingMarkers.remove(id);
    }
  }

  int? _resolvePattern(String id, XmlElementNode refNode, _ViewportMetrics vp) {
    if (_patternIndex[(id, vp.width, vp.height)] case final existing?) {
      return existing;
    }
    final target = _idIndex[id];
    if (target == null || target.name != 'pattern') {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        'pattern reference "#$id" not found',
        refNode,
      );
      return null;
    }
    if (!_resolvingPatterns.add(id)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic pattern reference involving "#$id"',
        target,
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    try {
      _checkRefDepth(target);
      // Collect href inheritance chain (child first, ancestor last).
      final chain = <XmlElementNode>[target];
      final seen = <String>{id};
      var cur = target;
      while (true) {
        final rawHref = _href(cur);
        if (rawHref == null || !rawHref.startsWith('#')) break;
        final refId = rawHref.substring(1);
        if (!seen.add(refId)) {
          _diag(
            SvgDiagnosticCode.cycleDetected,
            'Cyclic pattern href chain involving "#$refId"',
            cur,
            severity: SvgDiagnosticSeverity.error,
          );
          break;
        }
        final parent = _idIndex[refId];
        if (parent == null || parent.name != 'pattern') break;
        chain.add(parent);
        if (chain.length > options.limits.maxDepth) {
          throw SvgParseException(
            SvgDiagnostic(
              code: SvgDiagnosticCode.resourceLimitExceeded,
              message:
                  'Pattern href depth exceeds limit (${options.limits.maxDepth})',
              elementId: cur.id,
              severity: SvgDiagnosticSeverity.error,
            ),
          );
        }
        cur = parent;
      }

      String? attr(String name) {
        for (final el in chain) {
          final v = el.attributes[name];
          if (v != null && v.isNotEmpty) return v;
        }
        return null;
      }

      final units = attr('patternUnits') == 'userSpaceOnUse'
          ? SvgUnits.userSpaceOnUse
          : SvgUnits.objectBoundingBox;
      final contentUnits = attr('patternContentUnits') == 'objectBoundingBox'
          ? SvgUnits.objectBoundingBox
          : SvgUnits.userSpaceOnUse;
      final refW = units == SvgUnits.objectBoundingBox ? 1.0 : vp.width;
      final refH = units == SvgUnits.objectBoundingBox ? 1.0 : vp.height;

      final x = _length(attr('x'), reference: refW) ?? 0.0;
      final y = _length(attr('y'), reference: refH) ?? 0.0;
      final w = _length(attr('width'), reference: refW) ?? 0.0;
      final h = _length(attr('height'), reference: refH) ?? 0.0;
      final vb = parseViewBox(attr('viewBox'));
      final par = parsePreserveAspectRatio(attr('preserveAspectRatio'));
      final patTransform = parseSvgTransform(attr('patternTransform'));

      XmlElementNode? contentHost;
      for (final el in chain) {
        if (el.children.isNotEmpty) {
          contentHost = el;
          break;
        }
      }

      final childVp = vb != null
          ? _ViewportMetrics(vb.width, vb.height)
          : contentUnits == SvgUnits.objectBoundingBox
          ? const _ViewportMetrics(1.0, 1.0)
          : (units == SvgUnits.userSpaceOnUse && w > 0 && h > 0)
          ? _ViewportMetrics(w, h)
          : vp;

      final kids = <SvgNode>[];
      if (contentHost != null) {
        final patStyle = _resolveStyle(
          contentHost,
          const _StyleState(),
          childVp,
          inlineStyle: _resolveElementCss(
            contentHost,
            parseSvgClassList(contentHost.attributes['class']),
          ),
        );
        _ancestors.add(contentHost);
        try {
          for (final child in contentHost.children) {
            final compiled = _compileElement(child, patStyle, childVp);
            if (compiled != null) kids.add(compiled);
          }
        } finally {
          _ancestors.removeLast();
        }
      }

      // Detect Figma-style single-image fill fast path.
      SvgImageNode? directImage;
      Affine2D? directImageXf;
      if (kids.length == 1) {
        SvgNode curNode = kids.first;
        Affine2D? accumXf;
        while (curNode is SvgGroupNode &&
            curNode.children.length == 1 &&
            curNode.opacity == 1.0 &&
            curNode.blendMode == BlendMode2D.srcOver &&
            curNode.clipIndex == null &&
            curNode.maskIndex == null &&
            curNode.filterIndex == null &&
            curNode.viewportClip == null) {
          if (curNode.transform case final xf?) {
            accumXf = accumXf == null ? xf : accumXf * xf;
          }
          curNode = curNode.children.first;
        }
        if (curNode is SvgImageNode &&
            curNode.visible &&
            curNode.opacity == 1.0 &&
            curNode.blendMode == BlendMode2D.srcOver &&
            curNode.clipIndex == null &&
            curNode.maskIndex == null &&
            curNode.filterIndex == null &&
            _images[curNode.imageIndex].embeddedScene == null) {
          if (curNode.transform case final xf?) {
            accumXf = accumXf == null ? xf : accumXf * xf;
          }
          directImage = curNode;
          directImageXf = accumXf;
        }
      }

      final idx = _patterns.length;
      _patterns.add(
        SvgPatternDef(
          x: x,
          y: y,
          width: w,
          height: h,
          units: units,
          contentUnits: contentUnits,
          viewBox: vb,
          preserveAspectRatio: par,
          transform: patTransform,
          children: List.unmodifiable(kids),
          directImage: directImage,
          directImageTransform: directImageXf,
        ),
      );
      _patternIndex[(id, vp.width, vp.height)] = idx;
      return idx;
    } finally {
      _resolvingPatterns.remove(id);
    }
  }

  int? _registerImageAsset(String rawHref, XmlElementNode node) {
    final href = rawHref.trim();
    if (href.isEmpty) return null;
    if (_imageIndex[href] case final existing?) return existing;

    final lower = href.length >= 5 ? href.substring(0, 5).toLowerCase() : '';
    if (lower != 'data:') {
      if (!options.allowExternalImageRefs) {
        _diag(
          SvgDiagnosticCode.externalRefBlocked,
          'External <image> reference "$href" is blocked in Secure Static Mode',
          node,
          attribute: 'href',
          severity: SvgDiagnosticSeverity.error,
        );
        return null;
      }
      final idx = _images.length;
      _images.add(SvgImageAsset(href: href, isExternal: true));
      _imageIndex[href] = idx;
      return idx;
    }

    final comma = href.indexOf(',');
    if (comma < 5) {
      _diag(
        SvgDiagnosticCode.invalidValue,
        'Malformed data: URI in <image>',
        node,
        attribute: 'href',
      );
      return null;
    }
    final meta = href.substring(5, comma).trim();
    final start = comma + 1;
    final isBase64 = meta.toLowerCase().contains(';base64');
    final semi = meta.indexOf(';');
    final mime = (semi >= 0 ? meta.substring(0, semi) : meta)
        .trim()
        .toLowerCase();

    Uint8List? bytes;
    if (isBase64) {
      // Quick pre-decode size estimate (~3/4 of base64 char count).
      if (((href.length - start) * 3) ~/ 4 >
          options.limits.maxImageBytes + 64) {
        _diag(
          SvgDiagnosticCode.resourceLimitExceeded,
          'Embedded <image> exceeds maxImageBytes (${options.limits.maxImageBytes})',
          node,
          attribute: 'href',
          severity: SvgDiagnosticSeverity.error,
        );
        return null;
      }
      try {
        // Decode directly from the attribute for unwrapped data. Only
        // materialize a second string if whitespace might need removal.
        var i = start;
        while (i < href.length) {
          final c = href.codeUnitAt(i);
          if (c <= 0x20 || c >= 0x80) break;
          i++;
        }
        bytes = i == href.length
            ? base64.decoder.convert(href, start)
            : base64Decode(
                href.substring(start).replaceAll(RegExp(r'\s+'), ''),
              );
      } on FormatException {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid base64 payload in <image> data: URI',
          node,
          attribute: 'href',
        );
        return null;
      }
    } else {
      final payload = href.substring(start);
      try {
        bytes = utf8.encode(Uri.decodeComponent(payload));
      } on ArgumentError {
        bytes = utf8.encode(payload);
      }
    }

    if (bytes.length > options.limits.maxImageBytes) {
      _diag(
        SvgDiagnosticCode.resourceLimitExceeded,
        'Embedded <image> payload (${bytes.length} B) exceeds limit (${options.limits.maxImageBytes} B)',
        node,
        attribute: 'href',
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }

    FastSvgScene? embeddedScene;
    if (mime == 'image/svg+xml' ||
        VectorImageDecoder.sniff(bytes) == EncodedImageFormat.svg) {
      if (options.limits.maxDepth <= 1) {
        _diag(
          SvgDiagnosticCode.resourceLimitExceeded,
          'Nested SVG <image> exceeds depth budget',
          node,
          attribute: 'href',
          severity: SvgDiagnosticSeverity.error,
        );
        return null;
      }
      try {
        final remNodes = options.limits.maxExpandedNodes - _expandedNodes;
        final remSegments = options.limits.maxSegments - _totalSegments;
        if (remNodes <= 0 || remSegments <= 0) {
          throw SvgParseException(
            SvgDiagnostic(
              code: SvgDiagnosticCode.resourceLimitExceeded,
              message:
                  'Nested SVG <image> exceeds document node/segment budget',
              line: node.line,
              column: node.column,
              elementId: node.id,
              attribute: 'href',
              severity: SvgDiagnosticSeverity.error,
            ),
          );
        }
        final childLimits = SvgLimits(
          maxSourceBytes: options.limits.maxSourceBytes,
          maxDepth: options.limits.maxDepth - 1,
          maxExpandedNodes: remNodes,
          maxSegments: remSegments,
          maxImageBytes: options.limits.maxImageBytes,
          maxImagePixels: options.limits.maxImagePixels,
          maxImageDimension: options.limits.maxImageDimension,
        );
        embeddedScene = FastSvgDocument.parseBytes(
          bytes,
          options: SvgCompileOptions(
            mode: options.mode,
            limits: childLimits,
            preserveIds: options.preserveIds,
            allowExternalImageRefs: options.allowExternalImageRefs,
            systemLanguage: options.systemLanguage,
          ),
        );
        var nestedSegs = 0;
        for (final g in embeddedScene.geometries) {
          nestedSegs += g.verbCount;
        }
        _totalSegments += nestedSegs;
        if (_totalSegments > options.limits.maxSegments) {
          throw SvgParseException(
            SvgDiagnostic(
              code: SvgDiagnosticCode.resourceLimitExceeded,
              message:
                  'Path segments ($_totalSegments) exceed limit (${options.limits.maxSegments})',
              line: node.line,
              column: node.column,
              elementId: node.id,
              severity: SvgDiagnosticSeverity.error,
            ),
          );
        }
        _countExpandedNode(node, _countSceneNodes(embeddedScene.children));
      } on SvgStrictException {
        rethrow;
      } on SvgParseException catch (e) {
        if (e.diagnostic.code == SvgDiagnosticCode.dtdBlocked ||
            e.diagnostic.code == SvgDiagnosticCode.resourceLimitExceeded) {
          rethrow;
        }
        _diag(
          SvgDiagnosticCode.malformedXml,
          'Failed to parse embedded SVG <image>: $e',
          node,
          attribute: 'href',
        );
        return null;
      } catch (e) {
        _diag(
          SvgDiagnosticCode.malformedXml,
          'Failed to parse embedded SVG <image>: $e',
          node,
          attribute: 'href',
        );
        return null;
      }
    }

    final idx = _images.length;
    _images.add(
      SvgImageAsset(
        href: href,
        isExternal: false,
        mimeType: mime.isEmpty ? null : mime,
        encodedBytes: embeddedScene == null ? bytes : null,
        embeddedScene: embeddedScene,
      ),
    );
    _imageIndex[href] = idx;
    return idx;
  }

  Affine2D? _transform(
    XmlElementNode node,
    Map<String, String> css,
    _ViewportMetrics vp,
    _StyleState style, {
    Rect2D Function()? bounds,
  }) => _transformWithScope(
    node,
    css,
    vp,
    style.fontSize,
    style.customProps,
    strokeWidth: style.strokeWidth,
    hasStroke: style.stroke is! SvgNoPaint,
    bounds: bounds,
  );

  Affine2D? _transformWithScope(
    XmlElementNode node,
    Map<String, String> css,
    _ViewportMetrics vp,
    double fontSize,
    Map<String, String> customProps, {
    double strokeWidth = 0.0,
    bool hasStroke = false,
    Rect2D Function()? bounds,
  }) {
    final raw = _prop(node, css, 'transform');
    if (raw == null || raw == 'none') return null;
    final xf = parseSvgTransform(raw);
    if (xf == null) {
      _diag(
        SvgDiagnosticCode.invalidValue,
        'Invalid transform "$raw"',
        node,
        attribute: 'transform',
      );
      return null;
    }
    final origin = _prop(node, css, 'transform-origin');
    final box = _prop(node, css, 'transform-box') ?? 'view-box';
    if (origin == null && box == 'view-box') return xf;
    var ref = Rect2D.fromLTWH(vp.x, vp.y, vp.width, vp.height);
    if (box == 'fill-box' || box == 'stroke-box') {
      if (bounds == null) {
        _diag(
          SvgDiagnosticCode.unsupportedAttribute,
          'Missing $box bounds',
          node,
          attribute: 'transform-box',
        );
        return xf;
      }
      ref = bounds();
      if (box == 'stroke-box' && hasStroke) {
        ref = ref.inflate(strokeWidth / 2);
      }
    } else if (box != 'view-box') {
      _diag(
        SvgDiagnosticCode.unsupportedAttribute,
        'Unsupported transform-box "$box"',
        node,
        attribute: 'transform-box',
      );
      return xf;
    }
    final parts = _resolveCssVarString(
      origin ?? '0 0',
      customProps,
    ).trim().split(RegExp(r'\s+'));
    String x = parts.first, y = parts.length > 1 ? parts[1] : 'center';
    if (x == 'top' || x == 'bottom' || y == 'left' || y == 'right') {
      final t = x;
      x = y;
      y = t;
    }
    double? coord(String v, double size, bool horizontal) {
      if (v == 'center') return size / 2;
      if (v == (horizontal ? 'left' : 'top')) return 0;
      if (v == (horizontal ? 'right' : 'bottom')) return size;
      return _length(v, reference: size, fontSize: fontSize);
    }

    final dx = coord(x, ref.width, true), dy = coord(y, ref.height, false);
    if (dx == null || dy == null || parts.length > 2) {
      _diag(
        SvgDiagnosticCode.invalidValue,
        'Invalid transform-origin "$origin"',
        node,
        attribute: 'transform-origin',
      );
      return xf;
    }
    final ox = ref.left + dx, oy = ref.top + dy;
    return Affine2D(1, 0, 0, 1, ox, oy) * xf * Affine2D(1, 0, 0, 1, -ox, -oy);
  }

  SvgNode? _compileElement(
    XmlElementNode node,
    _StyleState parentStyle,
    _ViewportMetrics vp,
  ) {
    _countExpandedNode(node);
    if (!_matchesConditions(node)) return null;
    switch (node.name) {
      case 'defs' ||
          'title' ||
          'desc' ||
          'metadata' ||
          'style' ||
          'linearGradient' ||
          'radialGradient' ||
          'pattern' ||
          'clipPath' ||
          'mask' ||
          'filter' ||
          'marker' ||
          'symbol' ||
          'script':
        return null;
      case 'text':
        _diag(
          SvgDiagnosticCode.unsupportedElement,
          'Element <${node.name}> is scheduled for Phase 4',
          node,
        );
        return null;
    }

    final rawClass = node.attributes['class'];
    final classes = rawClass == null || rawClass.isEmpty
        ? const <String>[]
        : parseSvgClassList(rawClass);
    final rawRole = node.attributes['data-role'];
    final semanticRole = (rawRole == null && classes.isEmpty)
        ? null
        : resolveSemanticRole(rawRole, classes);
    final inline = _resolveElementCss(node, classes);
    if (_prop(node, inline, 'display') == 'none') return null;

    final style = _resolveStyle(node, parentStyle, vp, inlineStyle: inline);
    final opacityRaw = _prop(node, inline, 'opacity');
    final opacity =
        parseFractionOrPercent(
          opacityRaw == null
              ? null
              : _resolveCssVarString(opacityRaw, style.customProps),
        ) ??
        1.0;
    final blendMode =
        parseMixBlendMode(_prop(node, inline, 'mix-blend-mode')) ??
        BlendMode2D.srcOver;
    final isolate = _prop(node, inline, 'isolation') == 'isolate';
    late final transform = _transform(node, inline, vp, style);
    final clipRef = parseUrlRef(_prop(node, inline, 'clip-path'));
    final clipIdx = clipRef == null
        ? null
        : _resolveClipPath(clipRef, node, vp);
    final maskRef = parseUrlRef(_prop(node, inline, 'mask'));
    final maskIdx = maskRef == null ? null : _resolveMask(maskRef, node, vp);
    final filterRef = parseUrlRef(_prop(node, inline, 'filter'));
    final filterIdx = filterRef == null
        ? null
        : _resolveFilter(filterRef, node, vp);
    final keptId = options.preserveIds ? node.id : null;
    final keptClasses = classes.isEmpty
        ? const <String>[]
        : List<String>.unmodifiable(classes);

    switch (node.name) {
      case 'g' || 'a' || 'switch':
        final kids = <SvgNode>[];
        _ancestors.add(node);
        try {
          for (final child in node.children) {
            if (node.name == 'switch' && !_matchesConditions(child)) continue;
            final compiled = _compileElement(child, style, vp);
            if (compiled != null) kids.add(compiled);
            if (node.name == 'switch') break;
          }
        } finally {
          _ancestors.removeLast();
        }
        Rect2D groupBounds() => FastSvgScene.objectBounds(
          SvgGroupNode(children: kids),
          _geometries,
          _images,
        );
        final groupAnimIdx = _compileNodeAnimations(
          node,
          classes,
          inline,
          vp,
          style,
          baseOpacity: opacity,
          baseStrokeDashOffset: style.strokeDashOffset,
          bounds: groupBounds,
        );
        return SvgGroupNode(
          id: keptId,
          classes: keptClasses,
          semanticRole: semanticRole,
          transform: _transform(node, inline, vp, style, bounds: groupBounds),
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          clipIndex: clipIdx,
          maskIndex: maskIdx,
          filterIndex: filterIdx,
          animationIndex: groupAnimIdx,
          children: List.unmodifiable(kids),
        );

      case 'svg':
        final nestedAnimIdx = _compileNodeAnimations(
          node,
          classes,
          inline,
          vp,
          style,
          baseOpacity: opacity,
          baseStrokeDashOffset: style.strokeDashOffset,
        );
        return _compileNestedSvg(
          node,
          style,
          vp,
          inlineStyle: inline,
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          transform: transform,
          clipIdx: clipIdx,
          maskIdx: maskIdx,
          filterIdx: filterIdx,
          animationIndex: nestedAnimIdx,
          keptId: keptId,
          keptClasses: keptClasses,
          semanticRole: semanticRole,
        );

      case 'use':
        final useAnimIdx = _compileNodeAnimations(
          node,
          classes,
          inline,
          vp,
          style,
          baseOpacity: opacity,
          baseStrokeDashOffset: style.strokeDashOffset,
        );
        return _compileUse(
          node,
          style,
          vp,
          inlineStyle: inline,
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          transform: transform,
          clipIdx: clipIdx,
          maskIdx: maskIdx,
          filterIdx: filterIdx,
          animationIndex: useAnimIdx,
          keptId: keptId,
          keptClasses: keptClasses,
          semanticRole: semanticRole,
        );

      case 'image':
        final href = _href(node);
        if (href == null || href.trim().isEmpty) return null;
        final imgIdx = _registerImageAsset(href, node);
        if (imgIdx == null) return null;
        final ix =
            _length(
              _prop(node, inline, 'x'),
              reference: vp.width,
              fontSize: style.fontSize,
            ) ??
            0.0;
        final iy =
            _length(
              _prop(node, inline, 'y'),
              reference: vp.height,
              fontSize: style.fontSize,
            ) ??
            0.0;
        final iw = _length(
          _prop(node, inline, 'width'),
          reference: vp.width,
          fontSize: style.fontSize,
        );
        final ih = _length(
          _prop(node, inline, 'height'),
          reference: vp.height,
          fontSize: style.fontSize,
        );
        if ((iw != null && iw <= 0) || (ih != null && ih <= 0)) return null;
        final par = parsePreserveAspectRatio(
          node.attributes['preserveAspectRatio'],
        );
        final imgRender = _prop(
          node,
          inline,
          'image-rendering',
        )?.trim().toLowerCase();
        final quality =
            (imgRender == 'pixelated' ||
                imgRender == 'crisp-edges' ||
                imgRender == 'optimizespeed')
            ? FilterQuality2D.none
            : FilterQuality2D.medium;
        Rect2D imgBounds() => Rect2D.fromLTWH(
          ix,
          iy,
          iw ?? _images[imgIdx].embeddedScene?.width ?? 0,
          ih ?? _images[imgIdx].embeddedScene?.height ?? 0,
        );
        final imgAnimIdx = _compileNodeAnimations(
          node,
          classes,
          inline,
          vp,
          style,
          baseOpacity: opacity,
          baseStrokeDashOffset: style.strokeDashOffset,
          bounds: imgBounds,
        );
        return SvgImageNode(
          imageIndex: imgIdx,
          x: ix,
          y: iy,
          width: iw,
          height: ih,
          preserveAspectRatio: par,
          filterQuality: quality,
          visible: style.visible,
          pointerEnabled: style.pointerEnabled,
          id: keptId,
          classes: keptClasses,
          semanticRole: semanticRole,
          transform: _transform(node, inline, vp, style, bounds: imgBounds),
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          clipIndex: clipIdx,
          maskIndex: maskIdx,
          filterIndex: filterIdx,
          animationIndex: imgAnimIdx,
        );

      case 'path' ||
          'rect' ||
          'circle' ||
          'ellipse' ||
          'line' ||
          'polyline' ||
          'polygon':
        final geomIdx = _compileShapeGeometry(
          node,
          vp,
          style.fontSize,
          inline,
          style.customProps,
        );
        if (geomIdx == null) return null;
        final nonScalingStroke =
            _prop(node, inline, 'vector-effect') == 'non-scaling-stroke';
        final mStart = style.markerStartId == null
            ? null
            : _resolveMarker(style.markerStartId!, node, vp);
        final mMid = style.markerMidId == null
            ? null
            : _resolveMarker(style.markerMidId!, node, vp);
        final mEnd = style.markerEndId == null
            ? null
            : _resolveMarker(style.markerEndId!, node, vp);

        var dash = style.strokeDashArray;
        var offset = style.strokeDashOffset;
        final declared = node.attributes['pathLength'];
        if (declared != null) {
          final length = double.tryParse(declared);
          if (length == null || length <= 0 || !length.isFinite) {
            _diag(
              SvgDiagnosticCode.invalidValue,
              'Expected a positive pathLength',
              node,
              attribute: 'pathLength',
            );
          } else if (dash != null) {
            final actual = _geometries[geomIdx].computeMetrics().fold<double>(
              0,
              (n, m) => n + m.length,
            );
            final factor = actual / length;
            if (factor > 0 &&
                factor.isFinite &&
                (offset * factor).isFinite &&
                dash.every((v) => (v * factor).isFinite)) {
              final percents = style.dashPercentages;
              dash = Float64List.fromList([
                for (var i = 0; i < dash.length; i++)
                  percents != null && percents[i % percents.length]
                      ? dash[i]
                      : dash[i] * factor,
              ]);
              if (!style.offsetPercentage) offset *= factor;
            } else if (actual > 0) {
              _diag(
                SvgDiagnosticCode.invalidValue,
                'Invalid dash scale',
                node,
                attribute: 'pathLength',
              );
            }
          }
        }
        final shapeAnimIdx = _compileNodeAnimations(
          node,
          classes,
          inline,
          vp,
          style,
          baseOpacity: opacity,
          baseStrokeDashOffset: offset,
          bounds: _geometries[geomIdx].getBounds,
          baseFillColor: switch (style.fill) {
            SvgSolidPaint(:final color) => color,
            _ => null,
          },
          baseStrokeColor: switch (style.stroke) {
            SvgSolidPaint(:final color) => color,
            _ => null,
          },
          hasStroke: style.stroke is! SvgNoPaint && style.strokeWidth > 0,
          baseStrokeWidth: style.strokeWidth,
        );
        return SvgShapeNode(
          id: keptId,
          classes: keptClasses,
          semanticRole: semanticRole,
          geometryIndex: geomIdx,
          primitive: _geometryPrimitives[geomIdx],
          fill: style.fill,
          fillOpacity: style.fillOpacity,
          fillRule: style.fillRule,
          stroke: style.stroke,
          strokeOpacity: style.strokeOpacity,
          strokeWidth: style.strokeWidth,
          strokeCap: style.strokeCap,
          strokeJoin: style.strokeJoin,
          strokeMiterLimit: style.strokeMiterLimit,
          strokeDashArray: dash,
          strokeDashOffset: offset,
          nonScalingStroke: nonScalingStroke,
          antiAlias: style.antiAlias,
          paintOrder: style.paintOrder,
          markerStartIndex: mStart,
          markerMidIndex: mMid,
          markerEndIndex: mEnd,
          visible: style.visible,
          pointerEnabled: style.pointerEnabled,
          transform: _transform(
            node,
            inline,
            vp,
            style,
            bounds: _geometries[geomIdx].getBounds,
          ),
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          clipIndex: clipIdx,
          maskIndex: maskIdx,
          filterIndex: filterIdx,
          animationIndex: shapeAnimIdx,
        );

      default:
        _diag(
          SvgDiagnosticCode.unsupportedElement,
          'Unsupported SVG element <${node.name}>',
          node,
        );
        return null;
    }
  }

  SvgNode? _compileNestedSvg(
    XmlElementNode node,
    _StyleState style,
    _ViewportMetrics parentVp, {
    required Map<String, String> inlineStyle,
    required double opacity,
    required BlendMode2D blendMode,
    required bool isolate,
    required Affine2D? transform,
    required int? clipIdx,
    required int? maskIdx,
    required int? filterIdx,
    int? animationIndex,
    required String? keptId,
    required List<String> keptClasses,
    required SvgSemanticRole? semanticRole,
  }) {
    final x =
        _length(
          _prop(node, inlineStyle, 'x'),
          reference: parentVp.width,
          fontSize: style.fontSize,
        ) ??
        0.0;
    final y =
        _length(
          _prop(node, inlineStyle, 'y'),
          reference: parentVp.height,
          fontSize: style.fontSize,
        ) ??
        0.0;
    final w =
        _length(
          _prop(node, inlineStyle, 'width'),
          reference: parentVp.width,
          fontSize: style.fontSize,
        ) ??
        parentVp.width;
    final h =
        _length(
          _prop(node, inlineStyle, 'height'),
          reference: parentVp.height,
          fontSize: style.fontSize,
        ) ??
        parentVp.height;
    if (w <= 0 || h <= 0) return null;

    final vb = parseViewBox(node.attributes['viewBox']);
    if (vb != null && (vb.width <= 0 || vb.height <= 0)) return null;
    final par = parsePreserveAspectRatio(
      node.attributes['preserveAspectRatio'],
    );
    final vpRect = Rect2D.fromLTWH(x, y, w, h);
    final overflow = _prop(node, inlineStyle, 'overflow')?.trim().toLowerCase();
    final vpClip = overflow == 'visible' ? null : vpRect;
    final innerXf = vb != null
        ? par.computeTransform(vb, vpRect)
        : Affine2D(1, 0, 0, 1, x, y);
    final childVp = _ViewportMetrics(
      vb?.width ?? w,
      vb?.height ?? h,
      vb?.left ?? 0,
      vb?.top ?? 0,
    );

    final kids = <SvgNode>[];
    _ancestors.add(node);
    try {
      for (final child in node.children) {
        final compiled = _compileElement(child, style, childVp);
        if (compiled != null) kids.add(compiled);
      }
    } finally {
      _ancestors.removeLast();
    }

    final innerGroup = SvgGroupNode(
      viewportClip: vpClip,
      transform: innerXf,
      children: List.unmodifiable(kids),
    );

    if (transform == null &&
        clipIdx == null &&
        maskIdx == null &&
        filterIdx == null &&
        animationIndex == null &&
        opacity == 1.0 &&
        blendMode == BlendMode2D.srcOver &&
        !isolate) {
      return SvgGroupNode(
        id: keptId,
        classes: keptClasses,
        semanticRole: semanticRole,
        viewportClip: vpClip,
        transform: innerXf,
        children: List.unmodifiable(kids),
      );
    }
    return SvgGroupNode(
      id: keptId,
      classes: keptClasses,
      semanticRole: semanticRole,
      transform: transform,
      opacity: opacity,
      blendMode: blendMode,
      isolate: isolate,
      clipIndex: clipIdx,
      maskIndex: maskIdx,
      filterIndex: filterIdx,
      animationIndex: animationIndex,
      children: [innerGroup],
    );
  }

  SvgNode? _compileUse(
    XmlElementNode node,
    _StyleState style,
    _ViewportMetrics vp, {
    required Map<String, String> inlineStyle,
    required double opacity,
    required BlendMode2D blendMode,
    required bool isolate,
    required Affine2D? transform,
    required int? clipIdx,
    required int? maskIdx,
    required int? filterIdx,
    int? animationIndex,
    required String? keptId,
    required List<String> keptClasses,
    required SvgSemanticRole? semanticRole,
  }) {
    final href = _href(node);
    if (href == null || href.isEmpty) return null;
    if (!href.startsWith('#')) {
      _diag(
        SvgDiagnosticCode.externalRefBlocked,
        'External <use> reference "$href" is blocked in Secure Static Mode',
        node,
        attribute: 'href',
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }
    final refId = href.substring(1);
    final target = _idIndex[refId];
    if (target == null) {
      _diag(
        SvgDiagnosticCode.unresolvedRef,
        '<use> target "#$refId" not found',
        node,
        attribute: 'href',
      );
      return null;
    }
    if (!_useStack.add(refId)) {
      _diag(
        SvgDiagnosticCode.cycleDetected,
        'Cyclic <use> reference involving "#$refId"',
        node,
        attribute: 'href',
        severity: SvgDiagnosticSeverity.error,
      );
      return null;
    }

    try {
      _checkRefDepth(target);
      final ux =
          _length(
            _prop(node, inlineStyle, 'x'),
            reference: vp.width,
            fontSize: style.fontSize,
          ) ??
          0.0;
      final uy =
          _length(
            _prop(node, inlineStyle, 'y'),
            reference: vp.height,
            fontSize: style.fontSize,
          ) ??
          0.0;
      final combinedXf = (ux != 0 || uy != 0)
          ? (transform ?? Affine2D.identity) * Affine2D(1, 0, 0, 1, ux, uy)
          : transform;

      if (target.name == 'symbol') {
        final w =
            _length(
              _prop(node, inlineStyle, 'width') ?? target.attributes['width'],
              reference: vp.width,
              fontSize: style.fontSize,
            ) ??
            vp.width;
        final h =
            _length(
              _prop(node, inlineStyle, 'height') ?? target.attributes['height'],
              reference: vp.height,
              fontSize: style.fontSize,
            ) ??
            vp.height;
        if (w <= 0 || h <= 0) return null;
        final vb = parseViewBox(target.attributes['viewBox']);
        if (vb != null && (vb.width <= 0 || vb.height <= 0)) return null;
        final par = parsePreserveAspectRatio(
          target.attributes['preserveAspectRatio'],
        );
        final symRect = Rect2D.fromLTWH(0, 0, w, h);
        final symClasses = parseSvgClassList(target.attributes['class']);
        final symInline = _resolveElementCss(target, symClasses);
        final overflow = _prop(
          target,
          symInline,
          'overflow',
        )?.trim().toLowerCase();
        final symClip = overflow == 'visible' ? null : symRect;
        final symXf = vb != null ? par.computeTransform(vb, symRect) : null;
        final childVp = _ViewportMetrics(
          vb?.width ?? w,
          vb?.height ?? h,
          vb?.left ?? 0,
          vb?.top ?? 0,
        );
        final symStyle = _resolveStyle(
          target,
          style,
          childVp,
          inlineStyle: symInline,
        );
        final kids = <SvgNode>[];
        _ancestors.add(target);
        try {
          for (final child in target.children) {
            final compiled = _compileElement(child, symStyle, childVp);
            if (compiled != null) kids.add(compiled);
          }
        } finally {
          _ancestors.removeLast();
        }
        return SvgGroupNode(
          id: keptId,
          classes: keptClasses,
          semanticRole: semanticRole,
          transform: combinedXf,
          opacity: opacity,
          blendMode: blendMode,
          isolate: isolate,
          clipIndex: clipIdx,
          maskIndex: maskIdx,
          filterIndex: filterIdx,
          animationIndex: animationIndex,
          children: [
            SvgGroupNode(
              viewportClip: symClip,
              transform: symXf,
              children: List.unmodifiable(kids),
            ),
          ],
        );
      }

      // Memoize repeated <use> compilations when stylesheet is empty and the
      // inherited style + viewport match (avoids re-compiling large <g> motifs
      // hundreds of times in SVGs like ornamental.svg / swiss-xvii.svg).
      SvgNode? compiledTarget;
      if (_stylesheet.isEmpty) {
        final cacheKey = _UseCacheKey(target, style, vp.width, vp.height);
        if (_useNodeCache[cacheKey] case final cached?) {
          // Memoization saves compile work, but every instance is drawn.
          _countExpandedNode(node, cached.$2);
          compiledTarget = cached.$1;
        } else {
          final before = _expandedNodes;
          compiledTarget = _compileElement(target, style, vp);
          _useNodeCache[cacheKey] = (compiledTarget, _expandedNodes - before);
        }
      } else {
        compiledTarget = _compileElement(target, style, vp);
      }
      if (compiledTarget == null) return null;
      return SvgGroupNode(
        id: keptId,
        classes: keptClasses,
        semanticRole: semanticRole,
        transform: combinedXf,
        opacity: opacity,
        blendMode: blendMode,
        isolate: isolate,
        clipIndex: clipIdx,
        maskIndex: maskIdx,
        filterIndex: filterIdx,
        animationIndex: animationIndex,
        children: [compiledTarget],
      );
    } finally {
      _useStack.remove(refId);
    }
  }

  int? _compileShapeGeometry(
    XmlElementNode node,
    _ViewportMetrics vp,
    double fontSize,
    Map<String, String> css,
    Map<String, String> props,
  ) {
    if (_shapeGeomCache[node] case final cached?) {
      return cached;
    }

    var vpDependent = false;
    double? len(String attr, double ref) {
      final value = _prop(node, css, attr);
      if (value == null) return null;
      if (value.contains('var(')) vpDependent = true;
      final raw = _resolveCssVarString(value, props);
      final trimmed = raw.trimRight();
      if (trimmed.endsWith('%') ||
          trimmed.endsWith('em') ||
          trimmed.endsWith('ex')) {
        vpDependent = true;
      }
      final v = _length(raw, reference: ref, fontSize: fontSize);
      if (v == null) {
        _diag(
          SvgDiagnosticCode.invalidValue,
          'Invalid length "$raw"',
          node,
          attribute: attr,
        );
      }
      return v;
    }

    final DartVectorPath path;
    SvgPrimitive? primitive;
    switch (node.name) {
      case 'path':
        final d = node.attributes['d'];
        if (d == null || d.isEmpty) return null;
        // Pre-size verb/coord arrays from `d.length` to avoid repeated reallocs.
        final estVerbs = (d.length >> 3).clamp(8, 8192);
        final estCoords = (d.length >> 2).clamp(16, 16384);
        path = DartVectorPath(initialVerbs: estVerbs, initialCoords: estCoords);
        final remaining = options.limits.maxSegments - _totalSegments;
        final segs = parseSvgPathData(
          d,
          path,
          maxSegments: remaining,
          onDiagnostic: _diagnostics.add,
          line: node.line,
          column: node.column,
          elementId: node.id,
        );
        _totalSegments += segs;
        if (path.isEmpty) return null;

      case 'rect':
        final x = len('x', vp.width) ?? 0.0;
        final y = len('y', vp.height) ?? 0.0;
        final w = len('width', vp.width) ?? 0.0;
        final h = len('height', vp.height) ?? 0.0;
        if (w <= 0 || h <= 0) return null;
        var rx = len('rx', vp.width);
        var ry = len('ry', vp.height);
        if (rx == null && ry != null) rx = ry;
        if (ry == null && rx != null) ry = rx;
        final crx = (rx ?? 0.0).clamp(0.0, w * 0.5);
        final cry = (ry ?? 0.0).clamp(0.0, h * 0.5);
        path = DartVectorPath(initialVerbs: 8, initialCoords: 24);
        if (crx <= 0 || cry <= 0) {
          final rect = Rect2D.fromLTWH(x, y, w, h);
          path.addRect(rect);
          primitive = SvgRectPrimitive(rect);
        } else {
          primitive = SvgRRectPrimitive(Rect2D.fromLTWH(x, y, w, h), crx, cry);
          const q = math.pi * 0.5;
          path
            ..arcTo(
              Rect2D.fromLTWH(x + w - 2 * crx, y, 2 * crx, 2 * cry),
              -q,
              q,
              true,
            )
            ..arcTo(
              Rect2D.fromLTWH(
                x + w - 2 * crx,
                y + h - 2 * cry,
                2 * crx,
                2 * cry,
              ),
              0,
              q,
              false,
            )
            ..arcTo(
              Rect2D.fromLTWH(x, y + h - 2 * cry, 2 * crx, 2 * cry),
              q,
              q,
              false,
            )
            ..arcTo(Rect2D.fromLTWH(x, y, 2 * crx, 2 * cry), math.pi, q, false)
            ..close();
        }

      case 'circle':
        final cx = len('cx', vp.width) ?? 0.0;
        final cy = len('cy', vp.height) ?? 0.0;
        final r = len('r', vp.diagonal) ?? 0.0;
        if (r <= 0) return null;
        path = DartVectorPath(initialVerbs: 6, initialCoords: 26);
        _addEllipse(path, cx, cy, r, r);
        primitive = SvgCirclePrimitive(cx, cy, r);

      case 'ellipse':
        final cx = len('cx', vp.width) ?? 0.0;
        final cy = len('cy', vp.height) ?? 0.0;
        final rx = len('rx', vp.width) ?? 0.0;
        final ry = len('ry', vp.height) ?? 0.0;
        if (rx <= 0 || ry <= 0) return null;
        path = DartVectorPath(initialVerbs: 6, initialCoords: 26);
        _addEllipse(path, cx, cy, rx, ry);

      case 'line':
        final x1 = len('x1', vp.width) ?? 0.0;
        final y1 = len('y1', vp.height) ?? 0.0;
        final x2 = len('x2', vp.width) ?? 0.0;
        final y2 = len('y2', vp.height) ?? 0.0;
        path = DartVectorPath(initialVerbs: 2, initialCoords: 4)
          ..moveTo(x1, y1)
          ..lineTo(x2, y2);

      case 'polyline' || 'polygon':
        final rawPts = node.attributes['points'];
        if (rawPts == null || rawPts.isEmpty) return null;
        final nums = parseNumberList(rawPts);
        if (nums.length < 2) return null;
        final segCount = nums.length >> 1;
        if (_totalSegments + segCount > options.limits.maxSegments) {
          throw SvgParseException(
            SvgDiagnostic(
              code: SvgDiagnosticCode.resourceLimitExceeded,
              message:
                  'Polyline/polygon segment count exceeds limit (${options.limits.maxSegments})',
              line: node.line,
              column: node.column,
              elementId: node.id,
              attribute: 'points',
              severity: SvgDiagnosticSeverity.error,
            ),
          );
        }
        _totalSegments += segCount;
        path = DartVectorPath(
          initialVerbs: segCount + 1,
          initialCoords: segCount * 2,
        );
        path.moveTo(nums[0], nums[1]);
        for (var i = 2; i + 1 < nums.length; i += 2) {
          path.lineTo(nums[i], nums[i + 1]);
        }
        if (node.name == 'polygon') path.close();

      default:
        return null;
    }

    if (node.name != 'path' &&
        node.name != 'polygon' &&
        node.name != 'polyline') {
      _totalSegments += path.verbCount;
      if (_totalSegments > options.limits.maxSegments) {
        throw SvgParseException(
          SvgDiagnostic(
            code: SvgDiagnosticCode.resourceLimitExceeded,
            message:
                'Geometry exceeds segment limit (${options.limits.maxSegments})',
            elementId: node.id,
            severity: SvgDiagnosticSeverity.error,
          ),
        );
      }
    }
    final idx = _geometries.length;
    _geometries.add(path);
    if (primitive != null) _geometryPrimitives[idx] = primitive;
    if (!vpDependent) _shapeGeomCache[node] = idx;
    return idx;
  }

  static void _addEllipse(
    DartVectorPath path,
    double cx,
    double cy,
    double rx,
    double ry,
  ) {
    const k = 0.5522847498307936;
    final kx = rx * k;
    final ky = ry * k;
    path
      ..moveTo(cx + rx, cy)
      ..cubicTo(cx + rx, cy + ky, cx + kx, cy + ry, cx, cy + ry)
      ..cubicTo(cx - kx, cy + ry, cx - rx, cy + ky, cx - rx, cy)
      ..cubicTo(cx - rx, cy - ky, cx - kx, cy - ry, cx, cy - ry)
      ..cubicTo(cx + kx, cy - ry, cx + rx, cy - ky, cx + rx, cy)
      ..close();
  }
}

final class _UseCacheKey {
  const _UseCacheKey(this.target, this.style, this.vpW, this.vpH);

  final XmlElementNode target;
  final _StyleState style;
  final double vpW;
  final double vpH;

  @override
  bool operator ==(Object other) =>
      other is _UseCacheKey &&
      identical(target, other.target) &&
      identical(style, other.style) &&
      vpW == other.vpW &&
      vpH == other.vpH;

  @override
  int get hashCode =>
      Object.hash(identityHashCode(target), identityHashCode(style), vpW, vpH);
}
