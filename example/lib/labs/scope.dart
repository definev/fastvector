import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/sample_catalog.dart';

class ScopeLab extends StatefulWidget {
  const ScopeLab({super.key});
  @override
  State<ScopeLab> createState() => _ScopeLabState();
}

class _ScopeLabState extends State<ScopeLab> {
  final pager = PageController(viewportFraction: .58);
  final cache = FastLottieRasterCache();
  int current = 0, mode = 0;
  final items = [
    sampleAnimations.firstWhere((s) => s.id == 'dog'),
    ...sampleAnimations.where((s) => s.isTgs).skip(18).take(35),
  ];
  @override
  void dispose() {
    pager.dispose();
    cache.dispose();
    super.dispose();
  }

  FastLottiePlayback policy(int i) {
    final distance = (i - current).abs();
    if (mode == 2 || distance > 1) return FastLottiePlayback.hidden;
    if (distance == 1 || mode == 1) return FastLottiePlayback.prewarm;
    return FastLottiePlayback.active;
  }

  void move(int delta) {
    if (MediaQuery.disableAnimationsOf(context)) {
      pager.jumpToPage(current + delta);
      return;
    }
    unawaited(
      pager.animateToPage(
        current + delta,
        duration: const Duration(milliseconds: 280),
        curve: ease,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Studio(
    stage: ColoredBox(
      color: const Color(0xffebe9e6),
      child: PageView.builder(
        controller: pager,
        itemCount: items.length,
        onPageChanged: (v) => setState(() => current = v),
        itemBuilder: (context, i) => AnimatedScale(
          duration: quick,
          scale: i == current ? 1 : .82,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: [lilac, peach, mint, yellow][i % 4],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                FractionallySizedBox(
                  widthFactor: .82,
                  heightFactor: .74,
                  child: FastLottiePlaybackScope(
                    playback: policy(i),
                    child: FastLottie.asset(
                      items[i].assetPath,
                      mode: FastLottieRenderMode.raster(cache: cache),
                      semanticLabel: items[i].title,
                      errorBuilder: failed,
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(0, .9),
                  child: Text(policy(i).name, style: label),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    bar: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Previous',
          onPressed: current == 0 ? null : () => move(-1),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Text('${current + 1} / ${items.length}', style: label),
        IconButton(
          tooltip: 'Next',
          onPressed: current == items.length - 1 ? null : () => move(1),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
    controls: [
      Options(
        const {0: 'Auto', 1: 'Prewarm', 2: 'Hide all'},
        mode,
        (v) => setState(() => mode = v),
      ),
      Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (var i = 0; i < items.length; i++)
            Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: switch (policy(i)) {
                  FastLottiePlayback.active => purple,
                  FastLottiePlayback.prewarm => yellow,
                  FastLottiePlayback.hidden => line,
                },
              ),
            ),
        ],
      ),
      for (final state in FastLottiePlayback.values)
        Row(
          children: [
            Text(state.name, style: note),
            const Spacer(),
            Text(
              '${List.generate(items.length, policy).where((p) => p == state).length}',
              style: label,
            ),
          ],
        ),
    ],
  );
}
