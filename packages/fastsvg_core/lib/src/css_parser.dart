import 'css_animation.dart';
import 'xml_parser.dart';

/// A single keyframe stop inside `@keyframes` (e.g. `12%, 78% { opacity: 0; }`).
final class CssKeyframeStop {
  const CssKeyframeStop(this.offsets, this.declarations);

  /// Normalized keyframe positions in `[0.0, 1.0]`.
  final List<double> offsets;

  /// CSS declarations at these offsets.
  final List<CssDeclaration> declarations;
}

/// Parsed `@keyframes <name> { ... }` rule.
final class CssKeyframesRule {
  const CssKeyframesRule(this.name, this.stops);

  final String name;
  final List<CssKeyframeStop> stops;
}

/// Animation declarations matched through an external host trigger selector
/// (such as `[data-gesture="play"] .vi-icon-ai .vi-part-star`).
final class CssTriggeredDeclarations {
  const CssTriggeredDeclarations(this.condition, this.declarations);

  final CssHostCondition condition;
  final Map<String, String> declarations;
}

/// Parsed CSS `var(--name)` or `var(--name, fallback)` reference.
final class CssVarRef {
  const CssVarRef(this.name, {this.fallback});

  /// Custom property name including leading `--` (e.g. `--brand-primary`).
  final String name;

  /// Optional raw fallback expression after the first top-level comma.
  final String? fallback;
}

/// Parses `var(--token)` or `var(--token, fallback)` without using `RegExp`.
CssVarRef? parseCssVarRef(String? raw) {
  if (raw == null || raw.length < 7) return null;
  var start = 0;
  var end = raw.length;
  while (start < end && raw.codeUnitAt(start) <= 0x20) {
    start++;
  }
  while (end > start && raw.codeUnitAt(end - 1) <= 0x20) {
    end--;
  }
  if (end - start < 7) return null;
  if (raw.codeUnitAt(start) != 0x76 && raw.codeUnitAt(start) != 0x56) {
    return null;
  }
  final c1 = raw.codeUnitAt(start + 1);
  final c2 = raw.codeUnitAt(start + 2);
  if ((c1 != 0x61 && c1 != 0x41) ||
      (c2 != 0x72 && c2 != 0x52) ||
      raw.codeUnitAt(start + 3) != 0x28 ||
      raw.codeUnitAt(end - 1) != 0x29) {
    return null;
  }
  var p = start + 4;
  final innerEnd = end - 1;
  while (p < innerEnd && raw.codeUnitAt(p) <= 0x20) {
    p++;
  }
  if (p + 2 >= innerEnd ||
      raw.codeUnitAt(p) != 0x2D ||
      raw.codeUnitAt(p + 1) != 0x2D) {
    return null;
  }
  final nameStart = p;
  while (p < innerEnd) {
    final ch = raw.codeUnitAt(p);
    if (ch == 0x2C || ch <= 0x20) break;
    p++;
  }
  final name = raw.substring(nameStart, p);
  if (name.length <= 2) return null;
  while (p < innerEnd && raw.codeUnitAt(p) <= 0x20) {
    p++;
  }
  if (p >= innerEnd) return CssVarRef(name);
  if (raw.codeUnitAt(p) != 0x2C) return null;
  p++;
  var fbStart = p;
  var fbEnd = innerEnd;
  while (fbStart < fbEnd && raw.codeUnitAt(fbStart) <= 0x20) {
    fbStart++;
  }
  while (fbEnd > fbStart && raw.codeUnitAt(fbEnd - 1) <= 0x20) {
    fbEnd--;
  }
  final fallback = fbStart < fbEnd ? raw.substring(fbStart, fbEnd) : null;
  return CssVarRef(name, fallback: fallback);
}

/// Splits an element's `class="..."` attribute into normalized class tokens.
List<String> parseSvgClassList(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final len = raw.length;
  var p = 0;
  List<String>? out;
  while (p < len) {
    while (p < len && raw.codeUnitAt(p) <= 0x20) {
      p++;
    }
    if (p >= len) break;
    final start = p;
    while (p < len && raw.codeUnitAt(p) > 0x20) {
      p++;
    }
    (out ??= <String>[]).add(raw.substring(start, p));
  }
  return out ?? const [];
}

/// A single CSS declaration (`property: value [!important]`).
final class CssDeclaration {
  const CssDeclaration(this.name, this.value, {this.important = false});

  final String name;
  final String value;
  final bool important;
}

/// Parses an inline `style="..."` attribute preserving `!important` flags.
List<CssDeclaration> parseInlineStyleDeclarations(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  final out = <CssDeclaration>[];
  _parseDeclarationsInto(raw, 0, raw.length, out);
  return out;
}

/// Compiled SVG `<style>` stylesheet with indexed selector buckets for O(1)
/// element matching and exact CSS specificity ordering.
final class SvgStylesheet {
  SvgStylesheet._(
    this._byId,
    this._byClass,
    this._byTag,
    this._universal,
    this._triggeredRules,
    this.keyframes,
    this.disablesAnimationsOnReducedMotion,
    this.isEmpty,
  );

  static final empty = SvgStylesheet._(
    const {},
    const {},
    const {},
    const [],
    const [],
    const {},
    false,
    true,
  );

  final Map<String, List<_IndexedRule>> _byId;
  final Map<String, List<_IndexedRule>> _byClass;
  final Map<String, List<_IndexedRule>> _byTag;
  final List<_IndexedRule> _universal;
  final List<_TriggeredRule> _triggeredRules;

  /// Parsed `@keyframes` rules keyed by animation name.
  final Map<String, CssKeyframesRule> keyframes;

  /// `true` when the stylesheet contains `@media (prefers-reduced-motion: reduce)`
  /// disabling animations (`animation: none` / `animation-name: none`).
  final bool disablesAnimationsOnReducedMotion;

  final bool isEmpty;

  /// Whether any `@keyframes` rules were declared in `<style>`.
  bool get hasKeyframes => keyframes.isNotEmpty;

  /// Parses one or more `<style>` CSS source blocks into a single stylesheet.
  factory SvgStylesheet.parseAll(
    Iterable<String> sources, {
    void Function(String)? onUnsupported,
  }) {
    final byId = <String, List<_IndexedRule>>{};
    final byClass = <String, List<_IndexedRule>>{};
    final byTag = <String, List<_IndexedRule>>{};
    final universal = <_IndexedRule>[];
    final triggeredRules = <_TriggeredRule>[];
    final keyframes = <String, CssKeyframesRule>{};
    final state = _StylesheetParseState();
    var order = 0;

    for (final src in sources) {
      if (src.isEmpty) continue;
      order = _parseStylesheetBlock(
        src,
        order,
        byId,
        byClass,
        byTag,
        universal,
        triggeredRules,
        keyframes,
        state,
        onUnsupported,
      );
    }

    final emptyFlag =
        byId.isEmpty &&
        byClass.isEmpty &&
        byTag.isEmpty &&
        universal.isEmpty &&
        triggeredRules.isEmpty &&
        keyframes.isEmpty &&
        !state.disablesAnimationsOnReducedMotion;
    if (emptyFlag) return empty;
    return SvgStylesheet._(
      byId,
      byClass,
      byTag,
      universal,
      triggeredRules,
      Map<String, CssKeyframesRule>.unmodifiable(keyframes),
      state.disablesAnimationsOnReducedMotion,
      byId.isEmpty && byClass.isEmpty && byTag.isEmpty && universal.isEmpty,
    );
  }

  /// Resolves external-host-triggered animation rules (e.g.
  /// `[data-gesture="play"] .vi-icon-ai .vi-part-star`) matching [node].
  List<CssTriggeredDeclarations> resolveTriggeredAnimations(
    XmlElementNode node,
    List<XmlElementNode> ancestors,
    List<String> nodeClasses,
  ) {
    if (_triggeredRules.isEmpty) return const [];
    List<_TriggeredRule>? matched;
    for (final rule in _triggeredRules) {
      if (!rule.suffix.matches(node, ancestors, nodeClasses)) continue;
      // Skip if the full selector already matched inside the SVG itself.
      if (rule.fullSelector.matches(node, ancestors, nodeClasses)) continue;
      // Guard against false positives on ordinary internal descendant rules.
      final needsRootAnchor =
          rule.hostCombinator == _Combinator.child ||
          rule.hostPart.attrs.isEmpty;
      if (needsRootAnchor) {
        final rootMatches = ancestors.isEmpty
            ? (rule.suffix.parts.length == 1 &&
                  rule.suffix.parts.first.matches(
                    node,
                    nodeClasses,
                    nodeIsRoot: true,
                  ))
            : rule.suffix.parts.first.matches(
                ancestors.first,
                rule.suffix.parts.first.classes.isEmpty
                    ? const []
                    : parseSvgClassList(ancestors.first.attributes['class']),
                nodeIsRoot: true,
              );
        if (!rootMatches) continue;
      }
      (matched ??= <_TriggeredRule>[]).add(rule);
    }
    if (matched == null) return const [];

    if (matched.length > 1) {
      matched.sort((a, b) {
        final sp = a.specificity.compareTo(b.specificity);
        return sp != 0 ? sp : a.order.compareTo(b.order);
      });
    }

    // Group and cascade declarations by distinct host condition.
    final grouped = <CssHostCondition, Map<String, String>>{};
    final ranksByCond = <CssHostCondition, Map<String, _CascadeRank>>{};
    for (final rule in matched) {
      final cond = rule.hostCondition;
      final resolved = grouped[cond] ??= <String, String>{};
      final ranks = ranksByCond[cond] ??= <String, _CascadeRank>{};
      for (final decl in rule.declarations) {
        if (!decl.name.startsWith('animation')) continue;
        final rank = _CascadeRank(
          important: decl.important,
          inline: false,
          specificity: rule.specificity,
          order: rule.order,
        );
        final prev = ranks[decl.name];
        if (prev == null || rank.beatsOrTies(prev)) {
          ranks[decl.name] = rank;
          resolved[decl.name] = decl.value;
        }
      }
    }
    return [
      for (final entry in grouped.entries)
        if (entry.value.isNotEmpty)
          CssTriggeredDeclarations(entry.key, entry.value),
    ];
  }

  /// Evaluates all matching CSS rules for [node] (given its [ancestors] from
  /// root to immediate parent) and merges optional [inlineStyle] declarations
  /// with exact CSS cascade specificity & `!important` precedence.
  Map<String, String> resolveDeclarations(
    XmlElementNode node,
    List<XmlElementNode> ancestors,
    List<String> nodeClasses, {
    String? inlineStyle,
  }) {
    final inlineDecls = inlineStyle == null || inlineStyle.isEmpty
        ? const <CssDeclaration>[]
        : parseInlineStyleDeclarations(inlineStyle);

    if (isEmpty && inlineDecls.isEmpty) return const {};

    List<_IndexedRule>? matched;
    if (!isEmpty) {
      final id = node.id;
      if (id != null && id.isNotEmpty) {
        final bucket = _byId[id];
        if (bucket != null) {
          for (final rule in bucket) {
            if (rule.selector.matches(node, ancestors, nodeClasses)) {
              (matched ??= <_IndexedRule>[]).add(rule);
            }
          }
        }
      }
      if (nodeClasses.isNotEmpty) {
        for (final cls in nodeClasses) {
          final bucket = _byClass[cls];
          if (bucket != null) {
            for (final rule in bucket) {
              if (rule.selector.matches(node, ancestors, nodeClasses)) {
                (matched ??= <_IndexedRule>[]).add(rule);
              }
            }
          }
        }
      }
      final tagBucket = _byTag[node.name];
      if (tagBucket != null) {
        for (final rule in tagBucket) {
          if (rule.selector.matches(node, ancestors, nodeClasses)) {
            (matched ??= <_IndexedRule>[]).add(rule);
          }
        }
      }
      if (_universal.isNotEmpty) {
        for (final rule in _universal) {
          if (rule.selector.matches(node, ancestors, nodeClasses)) {
            (matched ??= <_IndexedRule>[]).add(rule);
          }
        }
      }
    }

    if (matched == null && inlineDecls.isEmpty) return const {};

    final resolved = <String, String>{};
    Map<String, _CascadeRank>? ranks;

    void apply(CssDeclaration decl, _CascadeRank rank) {
      if (ranks == null) {
        if (!resolved.containsKey(decl.name)) {
          resolved[decl.name] = decl.value;
          ranks = {decl.name: rank};
          return;
        }
      }
      final map = ranks ??= <String, _CascadeRank>{};
      final prev = map[decl.name];
      if (prev == null || rank.beatsOrTies(prev)) {
        map[decl.name] = rank;
        resolved[decl.name] = decl.value;
      }
    }

    if (matched != null) {
      if (matched.length > 1) {
        matched.sort((a, b) {
          final sp = a.specificity.compareTo(b.specificity);
          return sp != 0 ? sp : a.order.compareTo(b.order);
        });
      }
      for (final rule in matched) {
        for (final decl in rule.declarations) {
          apply(
            decl,
            _CascadeRank(
              important: decl.important,
              inline: false,
              specificity: rule.specificity,
              order: rule.order,
            ),
          );
        }
      }
    }

    for (var i = 0; i < inlineDecls.length; i++) {
      final decl = inlineDecls[i];
      apply(
        decl,
        _CascadeRank(
          important: decl.important,
          inline: true,
          specificity: 0,
          order: i,
        ),
      );
    }

    return resolved;
  }
}

final class _CascadeRank {
  const _CascadeRank({
    required this.important,
    required this.inline,
    required this.specificity,
    required this.order,
  });

  final bool important;
  final bool inline;
  final int specificity;
  final int order;

  bool beatsOrTies(_CascadeRank other) {
    if (important != other.important) return important;
    if (inline != other.inline) return inline;
    if (specificity != other.specificity) {
      return specificity > other.specificity;
    }
    return order >= other.order;
  }
}

final class _StylesheetParseState {
  bool disablesAnimationsOnReducedMotion = false;
}

final class _TriggeredRule {
  const _TriggeredRule({
    required this.fullSelector,
    required this.hostPart,
    required this.hostCombinator,
    required this.hostCondition,
    required this.suffix,
    required this.declarations,
    required this.specificity,
    required this.order,
  });

  final _ComplexSelector fullSelector;
  final _CompoundSelector hostPart;
  final _Combinator hostCombinator;
  final CssHostCondition hostCondition;
  final _ComplexSelector suffix;
  final List<CssDeclaration> declarations;
  final int specificity;
  final int order;
}

final class _IndexedRule {
  const _IndexedRule(
    this.selector,
    this.declarations,
    this.specificity,
    this.order,
  );

  final _ComplexSelector selector;
  final List<CssDeclaration> declarations;
  final int specificity;
  final int order;
}

enum _Combinator { descendant, child, adjacent, sibling }

final class _AttrMatcher {
  const _AttrMatcher(this.name, this.expectedValue, this.op);

  final String name;
  final String? expectedValue;
  final String op;

  bool matches(XmlElementNode node) {
    final val = node.attributes[name];
    if (val == null) return false;
    final v = expectedValue;
    if (v == null) return true;
    if (op.isEmpty) return val == v;
    if (v.isEmpty) return false;
    return switch (op) {
      '^' => val.startsWith(v),
      r'$' => val.endsWith(v),
      '*' => val.contains(v),
      '~' => parseSvgClassList(val).contains(v),
      _ => false,
    };
  }
}

final class _CompoundSelector {
  const _CompoundSelector({
    this.tag,
    this.id,
    this.classes = const [],
    this.attrs = const [],
    this.isRoot = false,
    this.positions = const [],
    this.excluded = const [],
  });

  final String? tag;
  final String? id;
  final List<String> classes;
  final List<_AttrMatcher> attrs;
  final bool isRoot;
  final List<(int, int)> positions;
  final List<_CompoundSelector> excluded;

  int get specificity {
    final a = id != null ? 1 : 0;
    final b =
        classes.length + attrs.length + positions.length + (isRoot ? 1 : 0);
    final c = tag != null ? 1 : 0;
    return (a << 16) +
        (b << 8) +
        c +
        excluded.fold<int>(0, (n, x) => n + x.specificity);
  }

  bool matches(
    XmlElementNode node,
    List<String> nodeClasses, {
    required bool nodeIsRoot,
    int index = 1,
    int count = 1,
  }) {
    if (isRoot && !nodeIsRoot) return false;
    for (final (a, b) in positions) {
      if (b == -1 && a == 0) {
        if (index != count) return false;
      } else if (a == 0
          ? index != b
          : (index - b) % a != 0 || (index - b) ~/ a < 0) {
        return false;
      }
    }
    for (final x in excluded) {
      if (x.matches(
        node,
        nodeClasses,
        nodeIsRoot: nodeIsRoot,
        index: index,
        count: count,
      )) {
        return false;
      }
    }
    if (tag != null && node.name != tag) return false;
    if (id != null && node.id != id) return false;
    for (final cls in classes) {
      if (!nodeClasses.contains(cls)) return false;
    }
    for (final attr in attrs) {
      if (!attr.matches(node)) return false;
    }
    return true;
  }
}

final class _ComplexSelector {
  _ComplexSelector(this.parts, this.combinators)
    : needsSiblingContext =
          parts.any((p) => p.positions.isNotEmpty || p.excluded.isNotEmpty) ||
          combinators.any(
            (c) => c == _Combinator.adjacent || c == _Combinator.sibling,
          );
  final bool needsSiblingContext;

  /// Left-to-right compound selectors (`parts.last` matches the target node).
  final List<_CompoundSelector> parts;

  /// Combinators between `parts[i]` and `parts[i + 1]`.
  final List<_Combinator> combinators;

  int get specificity {
    var sum = 0;
    for (final p in parts) {
      sum += p.specificity;
    }
    return sum;
  }

  bool matches(
    XmlElementNode node,
    List<XmlElementNode> ancestors,
    List<String> nodeClasses,
  ) {
    if (needsSiblingContext) {
      // Walk the selector backwards, merging paths that reach the same sibling.
      var candidates = <XmlElementNode, int>{node: ancestors.length};
      for (var i = parts.length - 1; i >= 0; i--) {
        final next = <XmlElementNode, int>{};
        for (final entry in candidates.entries) {
          final depth = entry.value;
          final n = entry.key;
          final siblings = depth == 0 ? null : ancestors[depth - 1].children;
          final idx = siblings == null
              ? 0
              : n.siblingIndex ?? siblings.indexOf(n);
          if (!parts[i].matches(
            n,
            identical(n, node)
                ? nodeClasses
                : parseSvgClassList(n.attributes['class']),
            nodeIsRoot: depth == 0,
            index: idx + 1,
            count: siblings?.length ?? 1,
          )) {
            continue;
          }
          if (i == 0) return true;
          switch (combinators[i - 1]) {
            case _Combinator.child:
              if (depth > 0) next[ancestors[depth - 1]] = depth - 1;
            case _Combinator.descendant:
              for (var d = depth - 1; d >= 0; d--) {
                next[ancestors[d]] = d;
              }
            case _Combinator.adjacent:
              if (idx > 0) next[siblings![idx - 1]] = depth;
            case _Combinator.sibling:
              for (var k = idx - 1; k >= 0; k--) {
                if (next.containsKey(siblings![k])) break;
                next[siblings[k]] = depth;
              }
          }
        }
        if (next.isEmpty) return false;
        candidates = next;
      }
      return false;
    }
    if (!parts.last.matches(node, nodeClasses, nodeIsRoot: ancestors.isEmpty)) {
      return false;
    }
    if (parts.length == 1) return true;
    if (parts.length > ancestors.length + 1) return false;
    // Keep the possible ancestor positions for each selector prefix.
    // Backtracking over repeated descendant selectors can otherwise visit
    // exponentially many assignments of the very same elements.
    final possible = List<bool>.filled(ancestors.length, false);
    for (var part = 0; part < parts.length - 1; part++) {
      var previous = false;
      var anyEarlier = false;
      var matched = false;
      for (var i = 0; i < ancestors.length; i++) {
        final eligible =
            part == 0 ||
            (combinators[part - 1] == _Combinator.child
                ? previous
                : anyEarlier);
        previous = possible[i];
        anyEarlier |= previous;
        final anc = ancestors[i];
        final selector = parts[part];
        possible[i] =
            eligible &&
            selector.matches(
              anc,
              selector.classes.isEmpty
                  ? const []
                  : parseSvgClassList(anc.attributes['class']),
              nodeIsRoot: i == 0,
            );
        matched |= possible[i];
      }
      if (!matched) return false;
    }
    return combinators.last != _Combinator.child || possible.last;
  }
}

int _parseStylesheetBlock(
  String src,
  int order,
  Map<String, List<_IndexedRule>> byId,
  Map<String, List<_IndexedRule>> byClass,
  Map<String, List<_IndexedRule>> byTag,
  List<_IndexedRule> universal,
  List<_TriggeredRule> triggeredRules,
  Map<String, CssKeyframesRule> keyframes,
  _StylesheetParseState state,
  void Function(String)? onUnsupported,
) {
  final len = src.length;
  var p = 0;

  void skipWsAndComments() {
    while (p < len) {
      final ch = src.codeUnitAt(p);
      if (ch <= 0x20) {
        p++;
        continue;
      }
      if (ch == 0x2F && p + 1 < len && src.codeUnitAt(p + 1) == 0x2A) {
        final end = src.indexOf('*/', p + 2);
        p = end < 0 ? len : end + 2;
        continue;
      }
      break;
    }
  }

  /// Reads a balanced `{ ... }` block starting at `{`, returning the inner
  /// range `(bodyStart, bodyEnd)` and advancing [p] past the closing `}`.
  (int, int)? readBalancedBlock() {
    if (p >= len || src.codeUnitAt(p) != 0x7B) return null;
    final bodyStart = p + 1;
    var depth = 0;
    while (p < len) {
      final ch = src.codeUnitAt(p++);
      if (ch == 0x2F && p < len && src.codeUnitAt(p) == 0x2A) {
        final end = src.indexOf('*/', p + 1);
        p = end < 0 ? len : end + 2;
      } else if (ch == 0x22 || ch == 0x27) {
        while (p < len && src.codeUnitAt(p) != ch) {
          if (src.codeUnitAt(p) == 0x5C && p + 1 < len) p++;
          p++;
        }
        if (p < len) p++;
      } else if (ch == 0x7B) {
        depth++;
      } else if (ch == 0x7D) {
        if (--depth <= 0) return (bodyStart, p - 1);
      }
    }
    return (bodyStart, len);
  }

  while (p < len) {
    skipWsAndComments();
    if (p >= len) break;

    // Handle @-rules: parse @keyframes and @media (prefers-reduced-motion),
    // skip other @-rules safely.
    if (src.codeUnitAt(p) == 0x40) {
      final atStart = p + 1;
      p++;
      while (p < len && _isCssIdentChar(src.codeUnitAt(p))) {
        p++;
      }
      final atName = src.substring(atStart, p).toLowerCase();
      final preludeStart = p;
      var foundBrace = false;
      while (p < len) {
        final ch = src.codeUnitAt(p);
        if (ch == 0x2F && p + 1 < len && src.codeUnitAt(p + 1) == 0x2A) {
          final end = src.indexOf('*/', p + 2);
          p = end < 0 ? len : end + 2;
          continue;
        }
        if (ch == 0x3B) {
          p++;
          break;
        }
        if (ch == 0x7B) {
          foundBrace = true;
          break;
        }
        p++;
      }
      if (foundBrace) {
        final prelude = src.substring(preludeStart, p).trim();
        final block = readBalancedBlock();
        if (block != null) {
          if (atName == 'keyframes' || atName == '-webkit-keyframes') {
            final kfName = _stripCssQuotes(prelude);
            if (kfName.isNotEmpty) {
              final stops = _parseKeyframesBody(src, block.$1, block.$2);
              if (stops.isNotEmpty) {
                if (atName == 'keyframes' || !keyframes.containsKey(kfName)) {
                  keyframes[kfName] = CssKeyframesRule(kfName, stops);
                }
              }
            }
          } else if (atName == 'media') {
            final normPrelude = prelude.toLowerCase().replaceAll(
              RegExp(r'\s+'),
              ' ',
            );
            if (normPrelude.contains('prefers-reduced-motion') &&
                normPrelude.contains('reduce')) {
              final body = src.substring(block.$1, block.$2).toLowerCase();
              if (RegExp(
                r'\banimation(?:-name)?\s*:\s*none\b',
              ).hasMatch(body)) {
                state.disablesAnimationsOnReducedMotion = true;
              }
            }
          }
        }
      }
      continue;
    }

    final selStart = p;
    var bracePos = -1;
    while (p < len) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x2F && p + 1 < len && src.codeUnitAt(p + 1) == 0x2A) {
        final end = src.indexOf('*/', p + 2);
        p = end < 0 ? len : end + 2;
        continue;
      }
      if (ch == 0x7B) {
        bracePos = p;
        break;
      }
      if (ch == 0x7D) {
        p++;
        break;
      }
      p++;
    }
    if (bracePos < 0) break;

    final declStart = bracePos + 1;
    var declEnd = declStart;
    var depth = 1;
    p = declStart;
    while (p < len && depth > 0) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x2F && p + 1 < len && src.codeUnitAt(p + 1) == 0x2A) {
        final end = src.indexOf('*/', p + 2);
        p = end < 0 ? len : end + 2;
        continue;
      }
      if (ch == 0x22 || ch == 0x27) {
        p++;
        while (p < len && src.codeUnitAt(p) != ch) {
          if (src.codeUnitAt(p) == 0x5C && p + 1 < len) p++;
          p++;
        }
        if (p < len) p++;
        continue;
      }
      if (ch == 0x7B) {
        depth++;
      } else if (ch == 0x7D) {
        depth--;
        if (depth == 0) {
          declEnd = p;
          p++;
          break;
        }
      }
      p++;
    }

    final decls = <CssDeclaration>[];
    _parseDeclarationsInto(src, declStart, declEnd, decls);
    if (decls.isEmpty) continue;

    final hasAnimDecl = decls.any(
      (d) => d.name == 'animation' || d.name == 'animation-name',
    );

    final selectors = _parseSelectorList(
      src,
      selStart,
      bracePos,
      onUnsupported,
    );
    for (final sel in selectors) {
      final ruleOrder = order++;
      final rule = _IndexedRule(sel, decls, sel.specificity, ruleOrder);
      final key = sel.parts.last;
      if (key.id != null) {
        (byId[key.id!] ??= <_IndexedRule>[]).add(rule);
      } else if (key.classes.isNotEmpty) {
        (byClass[key.classes.first] ??= <_IndexedRule>[]).add(rule);
      } else if (key.tag != null) {
        (byTag[key.tag!] ??= <_IndexedRule>[]).add(rule);
      } else {
        universal.add(rule);
      }

      // Register external host-triggered animation rule when prefixed with a
      // non-element ancestor selector (e.g. `[data-gesture="play"] .icon .part`).
      if (hasAnimDecl &&
          sel.parts.length >= 2 &&
          (sel.combinators.first == _Combinator.descendant ||
              sel.combinators.first == _Combinator.child)) {
        final host = sel.parts.first;
        if (host.tag == null &&
            !host.isRoot &&
            (host.attrs.isNotEmpty ||
                host.classes.isNotEmpty ||
                host.id != null)) {
          final suffix = _ComplexSelector(
            sel.parts.sublist(1),
            sel.combinators.sublist(1),
          );
          final cond = CssHostCondition(
            attributes: host.attrs.isEmpty
                ? const {}
                : {for (final a in host.attrs) a.name: a.expectedValue},
            classes: host.classes,
            id: host.id,
          );
          triggeredRules.add(
            _TriggeredRule(
              fullSelector: sel,
              hostPart: host,
              hostCombinator: sel.combinators.first,
              hostCondition: cond,
              suffix: suffix,
              declarations: decls,
              specificity: sel.specificity,
              order: ruleOrder,
            ),
          );
        }
      }
    }
  }
  return order;
}

String _stripCssQuotes(String s) {
  final t = s.trim();
  if (t.length >= 2) {
    final first = t.codeUnitAt(0);
    final last = t.codeUnitAt(t.length - 1);
    if ((first == 0x22 && last == 0x22) || (first == 0x27 && last == 0x27)) {
      return t.substring(1, t.length - 1);
    }
  }
  return t;
}

List<CssKeyframeStop> _parseKeyframesBody(String src, int start, int end) {
  final stops = <CssKeyframeStop>[];
  var p = start;

  void skipWsAndComments() {
    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch <= 0x20) {
        p++;
        continue;
      }
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      break;
    }
  }

  while (p < end) {
    skipWsAndComments();
    if (p >= end) break;

    final selStart = p;
    var bracePos = -1;
    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      if (ch == 0x7B) {
        bracePos = p;
        break;
      }
      if (ch == 0x7D) {
        p++;
        break;
      }
      p++;
    }
    if (bracePos < 0) break;

    final declStart = bracePos + 1;
    var declEnd = declStart;
    var depth = 1;
    p = declStart;
    while (p < end && depth > 0) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      if (ch == 0x7B) {
        depth++;
      } else if (ch == 0x7D) {
        depth--;
        if (depth == 0) {
          declEnd = p;
          p++;
          break;
        }
      }
      p++;
    }

    final rawSel = src.substring(selStart, bracePos);
    final offsets = <double>[];
    for (final part in rawSel.split(',')) {
      final tok = part.trim().toLowerCase();
      if (tok.isEmpty) continue;
      if (tok == 'from') {
        offsets.add(0.0);
      } else if (tok == 'to') {
        offsets.add(1.0);
      } else if (tok.endsWith('%')) {
        final v = double.tryParse(tok.substring(0, tok.length - 1).trim());
        if (v != null && v.isFinite && v >= 0.0 && v <= 100.0) {
          offsets.add(v / 100.0);
        }
      }
    }
    if (offsets.isEmpty) continue;

    final decls = <CssDeclaration>[];
    _parseDeclarationsInto(src, declStart, declEnd, decls);
    if (decls.isNotEmpty) {
      stops.add(CssKeyframeStop(offsets, decls));
    }
  }
  return stops;
}

void _parseDeclarationsInto(
  String src,
  int start,
  int end,
  List<CssDeclaration> out,
) {
  var p = start;
  while (p < end) {
    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch <= 0x20 || ch == 0x3B) {
        p++;
        continue;
      }
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      break;
    }
    if (p >= end) break;

    final nameStart = p;
    var colon = -1;
    var semi = end;
    var parenDepth = 0;
    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      if (ch == 0x22 || ch == 0x27) {
        p++;
        while (p < end && src.codeUnitAt(p) != ch) {
          if (src.codeUnitAt(p) == 0x5C && p + 1 < end) p++;
          p++;
        }
        if (p < end) p++;
        continue;
      }
      if (ch == 0x28) {
        parenDepth++;
      } else if (ch == 0x29 && parenDepth > 0) {
        parenDepth--;
      } else if (ch == 0x3A && colon < 0 && parenDepth == 0) {
        colon = p;
      } else if (ch == 0x3B && parenDepth == 0) {
        semi = p;
        p++;
        break;
      }
      p++;
    }
    if (colon <= nameStart) continue;

    var ke = colon;
    while (ke > nameStart && src.codeUnitAt(ke - 1) <= 0x20) {
      ke--;
    }
    var vs = colon + 1;
    var ve = semi;
    while (vs < ve && src.codeUnitAt(vs) <= 0x20) {
      vs++;
    }
    while (ve > vs && src.codeUnitAt(ve - 1) <= 0x20) {
      ve--;
    }
    if (ke <= nameStart || ve <= vs) continue;

    final rawName = src.substring(nameStart, ke);
    // Preserve exact case for CSS custom properties (--myToken), lowercase standard properties.
    final name = rawName.startsWith('--') ? rawName : rawName.toLowerCase();
    var value = src.substring(vs, ve);
    var important = false;
    if (value.length >= 10) {
      final bang = value.lastIndexOf('!');
      if (bang >= 0 &&
          value.substring(bang + 1).trim().toLowerCase() == 'important') {
        important = true;
        value = value.substring(0, bang).trimRight();
      }
    }
    if (value.isNotEmpty) {
      out.add(CssDeclaration(name, value, important: important));
    }
  }
}

List<_ComplexSelector> _parseSelectorList(
  String src,
  int start,
  int end,
  void Function(String)? onUnsupported,
) {
  final out = <_ComplexSelector>[];
  var p = start;
  var segStart = start;
  var bracketDepth = 0;
  while (p <= end) {
    final atEnd = p == end;
    final ch = atEnd ? 0x2C : src.codeUnitAt(p);
    if (!atEnd && ch == 0x5B) {
      bracketDepth++;
    } else if (!atEnd && ch == 0x5D && bracketDepth > 0) {
      bracketDepth--;
    } else if (ch == 0x2C && bracketDepth == 0) {
      final parsed = _parseComplexSelector(src, segStart, p);
      if (parsed != null) {
        out.add(parsed);
      } else {
        onUnsupported?.call(src.substring(segStart, p).trim());
      }
      segStart = p + 1;
    }
    p++;
  }
  return out;
}

bool _isCssIdentChar(int ch) =>
    (ch >= 0x61 && ch <= 0x7A) ||
    (ch >= 0x41 && ch <= 0x5A) ||
    (ch >= 0x30 && ch <= 0x39) ||
    ch == 0x2D ||
    ch == 0x5F ||
    ch >= 0x80;

_ComplexSelector? _parseComplexSelector(String src, int start, int end) {
  var p = start;
  final parts = <_CompoundSelector>[];
  final combinators = <_Combinator>[];

  void skipWsAndComments() {
    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch <= 0x20) {
        p++;
        continue;
      }
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) {
        final close = src.indexOf('*/', p + 2);
        p = (close < 0 || close + 2 > end) ? end : close + 2;
        continue;
      }
      break;
    }
  }

  String readIdent() {
    final s = p;
    while (p < end && _isCssIdentChar(src.codeUnitAt(p))) {
      p++;
    }
    return src.substring(s, p);
  }

  skipWsAndComments();
  while (p < end) {
    String? tag;
    String? id;
    List<String>? classes;
    List<_AttrMatcher>? attrs;
    var isRoot = false;
    List<(int, int)>? positions;
    List<_CompoundSelector>? excluded;
    var anySimple = false;

    while (p < end) {
      final ch = src.codeUnitAt(p);
      if (ch <= 0x20 || ch == 0x3E || ch == 43 || ch == 126) break;
      if (ch == 0x2F && p + 1 < end && src.codeUnitAt(p + 1) == 0x2A) break;

      if (ch == 0x2A) {
        // Universal '*'
        p++;
        anySimple = true;
      } else if (ch == 0x2E) {
        // Class '.foo'
        p++;
        final cls = readIdent();
        if (cls.isEmpty) return null;
        (classes ??= <String>[]).add(cls);
        anySimple = true;
      } else if (ch == 0x23) {
        // ID '#foo'
        p++;
        final idVal = readIdent();
        if (idVal.isEmpty) return null;
        id = idVal;
        anySimple = true;
      } else if (ch == 0x5B) {
        // Attribute '[name]' or '[name="val"]'
        p++;
        skipWsAndComments();
        final attrName = readIdent();
        if (attrName.isEmpty) return null;
        skipWsAndComments();
        String? expected;
        var op = '';
        if (p + 1 < end && r"^$*~".contains(src[p]) && src[p + 1] == '=') {
          op = src[p++];
        }
        if (p < end && src.codeUnitAt(p) == 0x3D) {
          p++;
          skipWsAndComments();
          if (p < end &&
              (src.codeUnitAt(p) == 0x22 || src.codeUnitAt(p) == 0x27)) {
            final q = src.codeUnitAt(p++);
            final vStart = p;
            while (p < end && src.codeUnitAt(p) != q) {
              p++;
            }
            expected = src.substring(vStart, p);
            if (p < end) p++;
          } else {
            final vStart = p;
            while (p < end &&
                src.codeUnitAt(p) != 0x5D &&
                src.codeUnitAt(p) > 0x20) {
              p++;
            }
            expected = src.substring(vStart, p);
          }
          skipWsAndComments();
        }
        if (p >= end || src.codeUnitAt(p) != 0x5D) return null;
        p++;
        (attrs ??= <_AttrMatcher>[]).add(_AttrMatcher(attrName, expected, op));
        anySimple = true;
      } else if (ch == 0x3A) {
        p++;
        final pseudo = readIdent().toLowerCase();
        if (pseudo == 'root') {
          isRoot = true;
          anySimple = true;
        } else if (pseudo == 'first-child' || pseudo == 'last-child') {
          (positions ??= []).add((0, pseudo == 'first-child' ? 1 : -1));
          anySimple = true;
        } else if ((pseudo == 'nth-child' || pseudo == 'not') &&
            p < end &&
            src[p] == '(') {
          final close = src.indexOf(')', ++p);
          if (close < 0 || close >= end) return null;
          final arg = src.substring(p, close).trim();
          if (pseudo == 'not') {
            if (arg.contains('(')) return null;
            final sub = _parseComplexSelector(arg, 0, arg.length);
            if (sub == null || sub.parts.length != 1) return null;
            (excluded ??= []).add(sub.parts.single);
          } else {
            final pair = _nth(arg);
            if (pair == null) return null;
            (positions ??= []).add(pair);
          }
          p = close + 1;
          anySimple = true;
        } else {
          return null;
        }
      } else if (_isCssIdentChar(ch)) {
        final t = readIdent();
        if (t.isEmpty) return null;
        tag = t;
        anySimple = true;
      } else {
        // Unsupported syntax.
        return null;
      }
    }

    if (!anySimple) return null;
    parts.add(
      _CompoundSelector(
        tag: tag,
        id: id,
        classes: classes ?? const [],
        attrs: attrs ?? const [],
        isRoot: isRoot,
        positions: positions ?? const [],
        excluded: excluded ?? const [],
      ),
    );

    final wsBefore = p;
    skipWsAndComments();
    if (p >= end) break;
    if (src[p] == '+' || src[p] == '~') {
      combinators.add(
        src[p++] == '+' ? _Combinator.adjacent : _Combinator.sibling,
      );
      skipWsAndComments();
    } else if (src.codeUnitAt(p) == 0x3E) {
      p++;
      skipWsAndComments();
      combinators.add(_Combinator.child);
    } else if (p > wsBefore) {
      combinators.add(_Combinator.descendant);
    } else {
      return null;
    }
  }

  if (parts.isEmpty || combinators.length != parts.length - 1) return null;
  return _ComplexSelector(parts, combinators);
}

(int, int)? _nth(String raw) {
  final v = raw.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  if (v == 'odd') return (2, 1);
  if (v == 'even') return (2, 0);
  final i = v.indexOf('n');
  if (i < 0) {
    final n = int.tryParse(v);
    return n == null || n < 0 ? null : (0, n);
  }
  final a = switch (v.substring(0, i)) {
    '' || '+' => 1,
    '-' => -1,
    final x => int.tryParse(x),
  };
  if (i + 1 < v.length && v[i + 1] != '+' && v[i + 1] != '-') return null;
  final b = i + 1 == v.length ? 0 : int.tryParse(v.substring(i + 1));
  if (a == null || b == null || a == 0 && b < 0) return null;
  return (a, b);
}
