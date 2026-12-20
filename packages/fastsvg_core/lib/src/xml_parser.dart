import 'diagnostics.dart';

/// Lightweight XML element produced by [parseSvgXml].
final class XmlElementNode {
  XmlElementNode({
    required this.name,
    required this.attributes,
    required this.children,
    required this.line,
    required this.column,
    this.prefix,
    this.isSvg = true,
    this.id,
    this.textContent,
  });

  /// Local element name with any namespace prefix stripped (e.g. `svg:rect` -> `rect`).
  final String name;

  /// Optional XML namespace prefix (e.g. `sodipodi`, `inkscape`, `svg`), or `null`.
  final String? prefix;
  final bool isSvg;
  int? _siblingIndex;
  int? get siblingIndex => _siblingIndex;
  final Map<String, String> attributes;
  final List<XmlElementNode> children;
  final int line;
  final int column;

  /// Cached `id` or `xml:id` attribute value (avoids hash lookups during compile).
  final String? id;

  /// Captured text/CDATA content for styles and accessibility metadata to keep
  /// allocations at zero for regular geometry nodes.
  final String? textContent;
}

/// Result of single-pass SVG XML parsing with pre-indexed `id` lookup,
/// `<style>` blocks, and security diagnostics (eliminates second DOM walk).
final class ParsedSvgXml {
  const ParsedSvgXml({
    required this.root,
    required this.idIndex,
    required this.styleBlocks,
    required this.diagnostics,
  });

  final XmlElementNode root;
  final Map<String, XmlElementNode> idIndex;
  final List<String> styleBlocks;
  final List<SvgDiagnostic> diagnostics;
}

/// Parses an SVG XML string into a [ParsedSvgXml] with single-pass indexing.
ParsedSvgXml parseSvgXmlIndexed(
  String source, {
  SvgLimits limits = const SvgLimits(),
}) {
  final scanner = _XmlScanner(source, limits);
  final root = scanner.parseDocument();
  return ParsedSvgXml(
    root: root,
    idIndex: scanner.idIndex,
    styleBlocks: scanner.styleBlocks,
    diagnostics: scanner.diagnostics,
  );
}

/// Parses an SVG XML string into a tree of [XmlElementNode]s under Secure Static
/// Mode rules: rejects DTDs, custom entities, mismatched tags, and enforces
/// [SvgLimits.maxDepth].
XmlElementNode parseSvgXml(
  String source, {
  SvgLimits limits = const SvgLimits(),
}) {
  return _XmlScanner(source, limits).parseDocument();
}

final class _XmlScanner {
  _XmlScanner(this.src, this.limits) : len = src.length;

  final String src;
  final int len;
  final SvgLimits limits;
  final idIndex = <String, XmlElementNode>{};
  final styleBlocks = <String>[];
  final diagnostics = <SvgDiagnostic>[];
  int pos = 0;

  int _line = 1, _lineStart = 0, _scanned = 0;

  // Element starts arrive in source order. Scan each code unit only once.
  (int, int) _lineColAt(int offset) {
    final end = offset.clamp(0, len);
    if (end < _scanned) {
      _line = 1;
      _scanned = _lineStart = 0;
    }
    while (_scanned < end) {
      final c = src.codeUnitAt(_scanned++);
      if (c == 13 || c == 10) {
        if (c != 10 || _scanned < 2 || src.codeUnitAt(_scanned - 2) != 13) {
          _line++;
        }
        _lineStart = _scanned;
      }
    }
    return (_line, end - _lineStart + 1);
  }

  Never _fail(SvgDiagnosticCode code, String message, [int? offset]) {
    final (l, c) = _lineColAt(offset ?? pos);
    throw SvgParseException(
      SvgDiagnostic(
        code: code,
        message: message,
        line: l,
        column: c,
        severity: SvgDiagnosticSeverity.error,
      ),
    );
  }

  @pragma('vm:prefer-inline')
  bool _startsWith(String token) {
    final tlen = token.length;
    if (pos + tlen > len) return false;
    for (var i = 0; i < tlen; i++) {
      if (src.codeUnitAt(pos + i) != token.codeUnitAt(i)) return false;
    }
    return true;
  }

  @pragma('vm:prefer-inline')
  void _skipWhitespace() {
    var p = pos;
    while (p < len) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D) {
        p++;
      } else {
        break;
      }
    }
    pos = p;
  }

  void _skipComment() {
    final start = pos;
    final end = src.indexOf('-->', pos + 4);
    if (end < 0) {
      _fail(SvgDiagnosticCode.malformedXml, 'Unterminated XML comment', start);
    }
    pos = end + 3;
  }

  void _skipProcessingInstruction() {
    final start = pos;
    final end = src.indexOf('?>', pos + 2);
    if (end < 0) {
      _fail(
        SvgDiagnosticCode.malformedXml,
        'Unterminated processing instruction',
        start,
      );
    }
    pos = end + 2;
  }

  void _skipCdata() {
    final start = pos;
    final end = src.indexOf(']]>', pos + 9);
    if (end < 0) {
      _fail(
        SvgDiagnosticCode.malformedXml,
        'Unterminated CDATA section',
        start,
      );
    }
    pos = end + 3;
  }

  @pragma('vm:prefer-inline')
  static bool _isNameStart(int ch) =>
      (ch >= 0x41 && ch <= 0x5A) ||
      (ch >= 0x61 && ch <= 0x7A) ||
      ch == 0x5F ||
      ch == 0x3A ||
      ch >= 0xC0;

  @pragma('vm:prefer-inline')
  static bool _isNameChar(int ch) =>
      (ch >= 0x61 && ch <= 0x7A) ||
      (ch >= 0x41 && ch <= 0x5A) ||
      (ch >= 0x30 && ch <= 0x39) ||
      ch == 0x2D ||
      ch == 0x5F ||
      ch == 0x3A ||
      ch == 0x2E ||
      ch >= 0xC0;

  @pragma('vm:prefer-inline')
  String _readName() {
    final start = pos;
    if (start >= len || !_isNameStart(src.codeUnitAt(start))) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected XML name');
    }
    var p = start + 1;
    while (p < len && _isNameChar(src.codeUnitAt(p))) {
      p++;
    }
    pos = p;
    return src.substring(start, p);
  }

  /// Zero-`StringBuffer` fast path when attribute value contains no `&` entity.
  String _readAttributeValue() {
    if (pos >= len) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected quoted attribute value');
    }
    final quote = src.codeUnitAt(pos++);
    if (quote != 0x22 && quote != 0x27) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected quoted attribute value');
    }
    final start = pos;
    var p = start;
    while (p < len) {
      final ch = src.codeUnitAt(p);
      if (ch == quote) {
        pos = p + 1;
        return src.substring(start, p);
      }
      if (ch == 0x26) {
        // Rare path: attribute contains an XML entity.
        return _readAttributeValueWithEntities(start, p, quote);
      }
      if (ch == 0x3C) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Unescaped "<" inside attribute value',
          p,
        );
      }
      p++;
    }
    _fail(
      SvgDiagnosticCode.malformedXml,
      'Unterminated attribute value',
      start - 1,
    );
  }

  String _readAttributeValueWithEntities(int start, int ampPos, int quote) {
    final buf = StringBuffer();
    if (ampPos > start) buf.write(src.substring(start, ampPos));
    pos = ampPos + 1;
    buf.write(_readEntity());
    while (pos < len) {
      final ch = src.codeUnitAt(pos++);
      if (ch == quote) return buf.toString();
      if (ch == 0x26) {
        buf.write(_readEntity());
      } else if (ch == 0x3C) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Unescaped "<" inside attribute value',
        );
      } else {
        buf.writeCharCode(ch);
      }
    }
    _fail(
      SvgDiagnosticCode.malformedXml,
      'Unterminated attribute value',
      start - 1,
    );
  }

  String _readEntity() {
    final start = pos;
    final semi = src.indexOf(';', start);
    if (semi < 0 || semi - start > 16) {
      _fail(SvgDiagnosticCode.malformedXml, 'Unterminated XML entity', start);
    }
    final name = src.substring(start, semi);
    pos = semi + 1;
    return switch (name) {
      'amp' => '&',
      'lt' => '<',
      'gt' => '>',
      'quot' => '"',
      'apos' => "'",
      _ when name.startsWith('#x') => _decodeCharRef(
        int.tryParse(name.substring(2), radix: 16),
        name,
      ),
      _ when name.startsWith('#') => _decodeCharRef(
        int.tryParse(name.substring(1), radix: 10),
        name,
      ),
      _ => _fail(
        SvgDiagnosticCode.dtdBlocked,
        'Custom XML entity "&$name;" is forbidden in Secure Static Mode',
        start,
      ),
    };
  }

  String _decodeCharRef(int? codePoint, String raw) {
    final hex = raw.startsWith('#x');
    final digits = raw.substring(hex ? 2 : 1);
    if (digits.trim() != digits ||
        digits.startsWith('+') ||
        codePoint == null ||
        !(codePoint == 9 ||
            codePoint == 10 ||
            codePoint == 13 ||
            (codePoint >= 0x20 && codePoint <= 0xd7ff) ||
            (codePoint >= 0xe000 && codePoint <= 0xfffd) ||
            (codePoint >= 0x10000 && codePoint <= 0x10ffff))) {
      _fail(
        SvgDiagnosticCode.malformedXml,
        'Invalid numeric character reference "&$raw;"',
      );
    }
    return String.fromCharCode(codePoint);
  }

  /// Zero-allocation attribute value validator/skipper for non-rendering
  /// editor/namespace attributes (`xmlns:*`, `sodipodi:*`, `inkscape:*`, etc.).
  void _skipAttributeValue() {
    if (pos >= len) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected quoted attribute value');
    }
    final quote = src.codeUnitAt(pos++);
    if (quote != 0x22 && quote != 0x27) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected quoted attribute value');
    }
    var p = pos;
    while (p < len) {
      final ch = src.codeUnitAt(p);
      if (ch == quote) {
        pos = p + 1;
        return;
      }
      if (ch == 0x26) {
        pos = p + 1;
        _readEntity();
        p = pos;
        continue;
      }
      if (ch == 0x3C) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Unescaped "<" inside attribute value',
          p,
        );
      }
      p++;
    }
    _fail(SvgDiagnosticCode.malformedXml, 'Unterminated attribute value');
  }

  /// Returns `null` if [qname] is a non-rendering editor/namespace attribute
  /// that should be skipped without allocating or overwriting SVG attributes.
  @pragma('vm:prefer-inline')
  static String? _normalizeAttrName(String qname) {
    final colon = qname.indexOf(':');
    if (colon < 0) return qname;
    if (qname == 'xml:id' || qname == 'xml:space') {
      return qname;
    }
    // A foreign attribute with local name "fill" or "href" has no SVG meaning.
    return null;
  }

  static const _svgUri = 'http://www.w3.org/2000/svg';
  static const _xlinkUri = 'http://www.w3.org/1999/xlink';

  XmlElementNode parseDocument() {
    // XML 1.0 Char. Validate the whole input, including skipped comments
    // and foreign content. Report offsets in UTF-16 code units.
    for (var i = 0; i < len; i++) {
      final c = src.codeUnitAt(i);
      if (c >= 0x20 && c < 0xd800) continue;
      if (c == 9 || c == 10 || c == 13 || (c >= 0xe000 && c <= 0xfffd)) {
        continue;
      }
      if (c >= 0xd800 && c <= 0xdbff && i + 1 < len) {
        final low = src.codeUnitAt(i + 1);
        if (low >= 0xdc00 && low <= 0xdfff) {
          i++;
          continue;
        }
      }
      _fail(SvgDiagnosticCode.malformedXml, 'Illegal XML character', i);
    }
    if (len > 0 && src.codeUnitAt(0) == 0xFEFF) {
      pos = 1;
    }
    XmlElementNode? root;
    while (pos < len) {
      _skipWhitespace();
      if (pos >= len) break;
      final ch = src.codeUnitAt(pos);
      if (ch == 0x3C) {
        if (pos + 1 < len) {
          final next = src.codeUnitAt(pos + 1);
          if (next == 0x21) {
            if (_startsWith('<!--')) {
              _skipComment();
              continue;
            }
            if (_startsWith('<!DOCTYPE') || _startsWith('<!ENTITY')) {
              _fail(
                SvgDiagnosticCode.dtdBlocked,
                'DOCTYPE and custom ENTITY declarations are forbidden in Secure Static Mode',
              );
            }
          } else if (next == 0x3F) {
            _skipProcessingInstruction();
            continue;
          }
        }
        if (root != null) {
          _fail(SvgDiagnosticCode.malformedXml, 'Multiple root XML elements');
        }
        root = _parseElement(0, const {
          '': _svgUri,
          'svg': _svgUri,
          'xlink': _xlinkUri,
        });
      } else {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Unexpected character outside root element',
        );
      }
    }
    if (root == null) {
      _fail(SvgDiagnosticCode.malformedXml, 'Empty XML document');
    }
    return root;
  }

  XmlElementNode _parseElement(int depth, Map<String, String> inherited) {
    if (depth > limits.maxDepth) {
      _fail(
        SvgDiagnosticCode.resourceLimitExceeded,
        'XML nesting depth exceeds limit (${limits.maxDepth})',
      );
    }
    final startPos = pos;
    final (line, column) = _lineColAt(startPos);
    Map<String, String>? localNamespaces;
    Map<String, String>? hrefs;
    if (pos >= len || src.codeUnitAt(pos++) != 0x3C) {
      _fail(SvgDiagnosticCode.malformedXml, 'Expected "<"');
    }
    final rawTag = _readName();
    final colon = rawTag.indexOf(':');
    final prefix = colon < 0 ? null : rawTag.substring(0, colon);
    final localTag = colon < 0 ? rawTag : rawTag.substring(colon + 1);
    Map<String, String>? attrs;
    String? elemId;
    Set<String>? skippedNames;
    var selfClosing = false;

    while (true) {
      final beforeSpace = pos;
      _skipWhitespace();
      if (pos >= len) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Unexpected EOF inside <$rawTag>',
          startPos,
        );
      }
      final ch = src.codeUnitAt(pos);
      if (ch == 0x2F) {
        pos++;
        if (pos >= len || src.codeUnitAt(pos++) != 0x3E) {
          _fail(
            SvgDiagnosticCode.malformedXml,
            'Expected ">" after "/" in <$rawTag>',
          );
        }
        selfClosing = true;
        break;
      }
      if (ch == 0x3E) {
        pos++;
        break;
      }
      if (pos == beforeSpace) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Expected whitespace before attribute',
        );
      }
      final rawAttr = _readName();
      final normAttr = _normalizeAttrName(rawAttr);
      if (normAttr == null
          ? !(skippedNames ??= <String>{}).add(rawAttr)
          : attrs?.containsKey(normAttr) == true) {
        _fail(SvgDiagnosticCode.malformedXml, 'Duplicate attribute "$rawAttr"');
      }
      _skipWhitespace();
      if (pos >= len || src.codeUnitAt(pos++) != 0x3D) {
        _fail(
          SvgDiagnosticCode.malformedXml,
          'Expected "=" after attribute "$rawAttr" in <$rawTag>',
        );
      }
      _skipWhitespace();
      if (normAttr == null) {
        if (rawAttr.startsWith('xmlns:')) {
          (localNamespaces ??= Map.of(inherited))[rawAttr.substring(6)] =
              _readAttributeValue();
        } else if (rawAttr.endsWith(':href')) {
          (hrefs ??= <String, String>{})[rawAttr.split(':').first] =
              _readAttributeValue();
        } else {
          _skipAttributeValue();
        }
        continue;
      }
      final val = _readAttributeValue();
      if (normAttr == 'xmlns') {
        (localNamespaces ??= Map.of(inherited))[''] = val;
      }
      (attrs ??= <String, String>{})[normAttr] = val;
      if (normAttr == 'id' || (normAttr == 'xml:id' && elemId == null)) {
        elemId = val;
      } else if (normAttr.length > 2 &&
          normAttr.codeUnitAt(0) == 0x6F &&
          normAttr.codeUnitAt(1) == 0x6E) {
        diagnostics.add(
          SvgDiagnostic(
            code: SvgDiagnosticCode.eventHandlerBlocked,
            message:
                'Event handler attribute "$normAttr" is forbidden in Secure Static Mode',
            line: line,
            column: column,
            elementId: elemId,
            attribute: normAttr,
            severity: SvgDiagnosticSeverity.error,
          ),
        );
      }
    }

    // Declarations apply to the entire start tag, regardless of order.
    final namespaces = localNamespaces ?? inherited;
    final isSvg = namespaces[prefix ?? ''] == _svgUri;
    if (!isSvg) elemId = null;
    if (hrefs != null) {
      for (final entry in hrefs.entries) {
        if (namespaces[entry.key] != _xlinkUri) continue;
        if (attrs?.containsKey('xlink:href') == true) {
          _fail(SvgDiagnosticCode.malformedXml, 'Duplicate XLink href');
        }
        (attrs ??= <String, String>{})['xlink:href'] = entry.value;
      }
    }
    if (localTag == 'script') {
      diagnostics.add(
        SvgDiagnostic(
          code: SvgDiagnosticCode.scriptBlocked,
          message: '<script> elements are forbidden in Secure Static Mode',
          line: line,
          column: column,
          elementId: elemId,
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }

    if (selfClosing) {
      final node = XmlElementNode(
        name: localTag,
        prefix: prefix,
        isSvg: isSvg,
        attributes: attrs ?? const <String, String>{},
        children: const [],
        line: line,
        column: column,
        id: elemId,
      );
      if (elemId != null && elemId.isNotEmpty) {
        idIndex.putIfAbsent(elemId, () => node);
      }
      return node;
    }

    List<XmlElementNode>? children;
    final captureText =
        isSvg &&
        (localTag == 'style' || localTag == 'title' || localTag == 'desc');
    StringBuffer? textBuf;
    while (pos < len) {
      final ch = src.codeUnitAt(pos);
      if (ch != 0x3C) {
        var p = pos;
        var chunkStart = pos;
        while (p < len) {
          final c = src.codeUnitAt(p);
          if (c == 0x3C) break;
          if (c == 0x26) {
            if (captureText && p > chunkStart) {
              (textBuf ??= StringBuffer()).write(src.substring(chunkStart, p));
            }
            pos = p + 1;
            final decoded = _readEntity();
            if (captureText) {
              (textBuf ??= StringBuffer()).write(decoded);
            }
            p = pos;
            chunkStart = p;
            continue;
          }
          p++;
        }
        if (captureText && p > chunkStart) {
          (textBuf ??= StringBuffer()).write(src.substring(chunkStart, p));
        }
        pos = p;
        continue;
      }
      if (pos + 1 < len) {
        final next = src.codeUnitAt(pos + 1);
        if (next == 0x2F) {
          pos += 2;
          final closeRaw = _readName();
          _skipWhitespace();
          if (pos >= len || src.codeUnitAt(pos++) != 0x3E) {
            _fail(
              SvgDiagnosticCode.malformedXml,
              'Expected ">" in closing tag </$closeRaw>',
            );
          }
          if (closeRaw != rawTag) {
            _fail(
              SvgDiagnosticCode.malformedXml,
              'Mismatched closing tag </$closeRaw> for <$rawTag>',
            );
          }
          final text = textBuf?.toString();
          if (isSvg && localTag == 'style' && text != null && text.isNotEmpty) {
            styleBlocks.add(text);
          }
          final node = XmlElementNode(
            name: localTag,
            prefix: prefix,
            isSvg: isSvg,
            attributes: attrs ?? const <String, String>{},
            children: children ?? const [],
            line: line,
            column: column,
            id: elemId,
            textContent: text,
          );
          if (elemId != null && elemId.isNotEmpty) {
            idIndex.putIfAbsent(elemId, () => node);
          }
          return node;
        }
        if (next == 0x21) {
          if (_startsWith('<!--')) {
            _skipComment();
            continue;
          }
          if (_startsWith('<![CDATA[')) {
            final cdataStart = pos + 9;
            _skipCdata();
            if (captureText) {
              (textBuf ??= StringBuffer()).write(
                src.substring(cdataStart, pos - 3),
              );
            }
            continue;
          }
          if (_startsWith('<!DOCTYPE') || _startsWith('<!ENTITY')) {
            _fail(
              SvgDiagnosticCode.dtdBlocked,
              'DOCTYPE and custom ENTITY declarations are forbidden',
            );
          }
        } else if (next == 0x3F) {
          _skipProcessingInstruction();
          continue;
        }
      }
      final child = _parseElement(depth + 1, namespaces);
      if (child.isSvg) {
        child._siblingIndex = children?.length ?? 0;
        (children ??= <XmlElementNode>[]).add(child);
      }
    }

    _fail(SvgDiagnosticCode.malformedXml, 'Unclosed tag <$rawTag>', startPos);
  }
}
