import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/reef.dart';
import '../gallery/ui.dart';

/// Plays different animations and color themes from one local v2 bundle.
class DotLottieTab extends StatefulWidget {
  const DotLottieTab({super.key});

  static const asset = 'assets/showcase/reef.lottie';

  @override
  State<DotLottieTab> createState() => _DotLottieTabState();
}

class _DotLottieTabState extends State<DotLottieTab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(vsync: this);
  late Uint8List _bytes;
  DotLottieManifest? _manifest;
  FastLottieComposition? _composition;
  late String _animation;
  String? _theme;
  Object? _error;
  late bool _playing;
  bool _started = false;
  int _request = 0;
  int _compileCount = 0;
  final _animations = <String, Future<FastLottieComposition>>{};
  final _colors = <String, Color>{};
  double _scale = 1, _drag = 0;
  FastLottieStyle get _style => FastLottieStyle(
    themeId: _theme,
    values: [
      for (final entry in _colors.entries)
        LottieTarget.slot(entry.key).color(entry.value),
      if (_scale != 1) LottieTarget.path(['*']).scaleBy(_scale),
    ],
  );

  static const _palette = {
    'Pink': Color(0xffff5395),
    'Amber': Color(0xffffc247),
    'Mint': Color(0xff49ebaf),
    'Blue': Color(0xff529aff),
    'Violet': Color(0xffad86ff),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _playing = !MediaQuery.disableAnimationsOf(context);
    unawaited(_load());
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await rootBundle.load(DotLottieTab.asset);
      if (!mounted) return;
      _bytes = Uint8List.sublistView(data);
      final manifest = DotLottieManifest.fromBytes(_bytes);
      _manifest = manifest;
      final id = manifest.defaultAnimationId ?? manifest.animationIds.first;
      await _select(id, manifest.initialThemes[id]);
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _select(String id, String? theme) async {
    final request = ++_request;
    final reset = _composition?.options.animationId != id;
    setState(() {
      _animation = id;
      _theme = theme;
      _error = null;
    });
    try {
      final next = await _animations.putIfAbsent(id, () {
        _compileCount++;
        return FastLottieComposition.fromBytesAsync(
          _bytes,
          options: FastLottieOptions(
            animationId: id,
            indexProperties: true,
            style: FastLottieStyle(themeId: theme),
          ),
          prepareForVector: true,
        );
      });
      // Rapid taps can finish compiling out of order.
      if (!mounted || request != _request) return;
      _progress.stop();
      _progress.duration = next.duration;
      if (reset) _progress.value = 0;
      if (_playing) unawaited(_progress.repeat());
      setState(() {
        _composition = next.withStyle(_style);
      });
    } catch (error) {
      unawaited(_animations.remove(id));
      if (mounted && request == _request) setState(() => _error = error);
    }
  }

  void _updateStyle(VoidCallback change) {
    setState(() {
      change();
      final comp = _composition;
      if (comp == null || comp.options.animationId != _animation) return;
      _composition = comp.withStyle(_style);
    });
  }

  String _slot = 'body';
  static const _slots = ['body', 'light', 'shade', 'accent'];
  // Match the slot order and initial colors of the theme files in reef.lottie.
  static const _swatches = {
    'Coral': [0xffff674e, 0xffffb271, 0xffa7354d, 0xfffff1c4],
    'Lagoon': [0xff2eddbe, 0xffaaffdb, 0xff196faf, 0xffe4ffff],
    'Aurora': [0xffae8aff, 0xffffabef, 0xff6130ac, 0xffffeaef],
  };

  void _choose(String id) {
    if (id == _animation) return;
    final manifest = _manifest!;
    final theme = manifest.themeIdsFor(id).contains(_theme)
        ? _theme
        : manifest.initialThemes[id];
    unawaited(_select(id, theme));
  }

  void _move(int delta) {
    final ids = _manifest!.animationIds;
    _choose(ids[(ids.indexOf(_animation) + delta) % ids.length]);
  }

  void _togglePlayback() {
    if (_playing) {
      _progress.stop();
    } else {
      unawaited(_progress.repeat());
    }
    setState(() => _playing = !_playing);
  }

  Widget _themeButton(String id) {
    final selected = _theme == id;
    return Expanded(
      child: TextButton(
        onPressed: () => _updateStyle(() => _theme = id),
        style: TextButton.styleFrom(
          foregroundColor: selected ? Colors.white : ink,
          backgroundColor: selected ? ink : paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
        ),
        child: Column(
          spacing: 5,
          children: [
            FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  for (final c in _swatches[id]!)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(c),
                      ),
                      child: const SizedBox.square(dimension: 14),
                    ),
                ],
              ),
            ),
            Text(id, style: label),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manifest = _manifest;
    final comp = _composition;
    if (_error != null) {
      return failed(context, _error!, () {
        if (manifest == null) {
          setState(() => _error = null);
          unawaited(_load());
        } else {
          unawaited(_select(_animation, _theme));
        }
      });
    }
    if (comp == null || manifest == null) return loading(context);
    final current = comp.options.animationId == _animation;
    final slotName = _slot[0].toUpperCase() + _slot.substring(1);
    return Studio(
      stage: GestureDetector(
        key: const Key('reef-player'),
        behavior: HitTestBehavior.opaque,
        onTap: _togglePlayback,
        onHorizontalDragStart: (_) => _drag = 0,
        onHorizontalDragUpdate: (event) => _drag += event.delta.dx,
        onHorizontalDragEnd: (event) {
          final v = event.primaryVelocity ?? 0;
          if (_drag.abs() > 34 || v.abs() > 350) {
            _move((_drag.abs() > 34 ? _drag : v) < 0 ? 1 : -1);
          }
        },
        child: CustomPaint(
          painter: Reef(_theme),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FractionallySizedBox(
                widthFactor: .72,
                heightFactor: .72,
                child: FastLottie(
                  composition: comp,
                  repaintBoundary: true,
                  controller: _progress,
                  mode: vector,
                  semanticLabel: comp.options.animationId,
                ),
              ),
              if (!current)
                const Align(
                  alignment: Alignment.bottomCenter,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              for (final direction in [-1, 1])
                Align(
                  alignment: Alignment(.97 * direction, 0),
                  child: IconButton(
                    tooltip: direction < 0 ? 'Previous' : 'Next',
                    onPressed: () => _move(direction),
                    color: Colors.white,
                    iconSize: 30,
                    icon: Icon(
                      direction < 0
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bar: Timeline(
        _progress,
        _togglePlayback,
        sliderKey: const Key('dotlottie-progress'),
        trailing: Tooltip(
          message: 'Compiles: $_compileCount',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              const Icon(Icons.layers_outlined, size: 17, color: muted),
              Text(
                '$_compileCount / ${manifest.animationIds.length}',
                style: note,
              ),
            ],
          ),
        ),
      ),
      controls: [
        Options(
          {for (final id in manifest.animationIds) id: id},
          _animation,
          _choose,
        ),
        Row(
          spacing: 6,
          children: [
            for (final id in manifest.themeIdsFor(_animation)) _themeButton(id),
          ],
        ),
        Row(
          children: [
            for (final (i, id) in _slots.indexed)
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: ink,
                    backgroundColor: _slot == id
                        ? const Color(0xffefedf7)
                        : null,
                  ),
                  onPressed: () => setState(() => _slot = id),
                  child: FittedBox(
                    child: Row(
                      spacing: 4,
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: _colors[id] ?? Color(_swatches[_theme]![i]),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.black12),
                          ),
                        ),
                        Text(
                          id[0].toUpperCase() + id.substring(1),
                          style: label,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        Row(
          children: [
            for (final entry in _palette.entries)
              Expanded(
                child: IconButton(
                  tooltip: '$slotName · ${entry.key}',
                  onPressed: () => _updateStyle(() {
                    if (_colors[_slot] == entry.value) {
                      _colors.remove(_slot);
                    } else {
                      _colors[_slot] = entry.value;
                    }
                  }),
                  icon: CircleAvatar(
                    radius: 15,
                    backgroundColor: entry.value,
                    child: _colors[_slot] == entry.value
                        ? const Icon(Icons.check_rounded, size: 18, color: ink)
                        : null,
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Reset colors',
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: _colors.isEmpty
                  ? null
                  : () => _updateStyle(_colors.clear),
            ),
          ],
        ),
        Row(
          children: [
            const Icon(Icons.zoom_out_rounded),
            Expanded(
              child: Slider(
                key: const Key('dotlottie-scale'),
                min: .5,
                max: 1.5,
                value: _scale,
                onChanged: (v) => _updateStyle(() => _scale = v),
              ),
            ),
            TextButton(
              onPressed: () => _updateStyle(() => _scale = 1),
              child: Text('${(_scale * 100).round()}%'),
            ),
          ],
        ),
      ],
    );
  }
}
