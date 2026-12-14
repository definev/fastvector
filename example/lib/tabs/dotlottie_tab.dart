import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Plays different animations and color themes from one local v2 bundle.
class DotLottieTab extends StatefulWidget {
  const DotLottieTab({super.key});

  static const asset = 'assets/showcase/cosmos.lottie';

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
  double _scale = 1;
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

  Widget _colorRow(String slot, String label) {
    final selected = _colors[slot];
    return Row(
      children: [
        Expanded(child: Text(label)),
        for (final entry in _palette.entries)
          IconButton(
            tooltip: '$label · ${entry.key}',
            visualDensity: VisualDensity.compact,
            isSelected: selected == entry.value,
            onPressed: () => _updateStyle(() {
              if (selected == entry.value) {
                _colors.remove(slot);
              } else {
                _colors[slot] = entry.value;
              }
            }),
            icon: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: entry.value,
              ),
              child: SizedBox.square(
                dimension: 24,
                child: selected == entry.value
                    ? const Icon(
                        Icons.check,
                        size: 17,
                        color: Color(0xff0b1129),
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }

  void _togglePlayback() {
    if (_playing) {
      _progress.stop();
    } else {
      unawaited(_progress.repeat());
    }
    setState(() => _playing = !_playing);
  }

  @override
  Widget build(BuildContext context) {
    final manifest = _manifest;
    if (manifest == null && _error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final typography = Theme.of(context).textTheme;
    final comp = _composition;
    final stage = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: (MediaQuery.sizeOf(context).height * .34).clamp(180.0, 340.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const RadialGradient(
              radius: .85,
              colors: [Color(0xff202e58), Color(0xff0b1129)],
            ),
          ),
          child: _error != null
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_error',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white),
                      ),
                      TextButton(
                        onPressed: () {
                          if (manifest == null) {
                            setState(() => _error = null);
                            unawaited(_load());
                          } else {
                            unawaited(_select(_animation, _theme));
                          }
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : comp == null
              ? const CircularProgressIndicator()
              : FastLottie(
                  composition: comp,
                  controller: _progress,
                  mode: const FastLottieRenderMode.vector(),
                  semanticLabel: comp.options.animationId,
                ),
        ),
        if (comp != null && _error == null)
          Row(
            children: [
              IconButton.filled(
                tooltip: _playing ? 'Pause' : 'Play',
                onPressed: _togglePlayback,
                icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => Slider(
                    key: const Key('dotlottie-progress'),
                    value: _progress.value,
                    onChanged: (value) {
                      if (_playing) _togglePlayback();
                      _progress.value = value;
                    },
                  ),
                ),
              ),
              Text(
                '${comp.frameRate.round()} fps',
                style: typography.labelMedium,
              ),
            ],
          ),
      ],
    );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('cosmos.lottie', style: typography.titleLarge),
            Text('Compiles: $_compileCount', style: typography.labelMedium),
          ],
        ),
        if (manifest != null) ...[
          const SizedBox(height: 8),
          Text('Animation', style: typography.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              for (final id in manifest.animationIds)
                ChoiceChip(
                  label: Text(id),
                  selected: _animation == id,
                  onSelected: (selected) {
                    if (!selected) return;
                    final theme = manifest.themeIdsFor(id).contains(_theme)
                        ? _theme
                        : manifest.initialThemes[id];
                    unawaited(_select(id, theme));
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Theme', style: typography.titleSmall),
          Wrap(
            spacing: 8,
            children: [
              for (final id in manifest.themeIdsFor(_animation))
                ChoiceChip(
                  label: Text(id),
                  selected: _theme == id,
                  onSelected: (selected) {
                    if (selected) _updateStyle(() => _theme = id);
                  },
                ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Text('Color overrides', style: typography.titleSmall),
              ),
              TextButton(
                onPressed: _colors.isEmpty
                    ? null
                    : () => _updateStyle(_colors.clear),
                child: const Text('Reset colors'),
              ),
            ],
          ),
          _colorRow('body', 'Body'),
          _colorRow('light', 'Light'),
          _colorRow('shade', 'Shade'),
          _colorRow('ice', 'Ice'),
          Row(
            children: [
              Text('Scale ${(_scale * 100).round()}%'),
              Expanded(
                child: Slider(
                  key: const Key('dotlottie-scale'),
                  min: 0.5,
                  max: 1.5,
                  value: _scale,
                  onChanged: (v) => _updateStyle(() => _scale = v),
                ),
              ),
              TextButton(
                onPressed: _scale == 1
                    ? null
                    : () => _updateStyle(() => _scale = 1),
                child: const Text('Reset scale'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Aurora animates Body. Tap a selected color again to restore the theme color.',
            style: typography.bodySmall,
          ),
        ],
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: LayoutBuilder(
            builder: (context, bounds) => bounds.maxWidth >= 700
                ? Row(
                    children: [
                      Expanded(child: stage),
                      const SizedBox(width: 32),
                      Expanded(child: controls),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [stage, const SizedBox(height: 12), controls],
                  ),
          ),
        ),
      ),
    );
  }
}
