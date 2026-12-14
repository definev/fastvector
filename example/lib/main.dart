import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'tabs/dotlottie_tab.dart';
import 'tabs/playback_scope_tab.dart';
import 'tabs/render_tiers_tab.dart';
import 'tabs/sticker_grid_tab.dart';
import 'widgets/credits_sheet.dart';

void main() {
  runApp(const FastLottieExampleApp());
}

/// Interactive showcase and pipeline workbench for `package:fastlottie`.
class FastLottieExampleApp extends StatelessWidget {
  const FastLottieExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FastLottie Showcase',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1D6CE0),
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      home: const _ShowcaseHome(),
    );
  }
}

class _ShowcaseHome extends StatefulWidget {
  const _ShowcaseHome();

  @override
  State<_ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<_ShowcaseHome> {
  int _tabIndex = const bool.fromEnvironment('DOTLOTTIE_DEMO') ? 3 : 0;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 520;
    return Scaffold(
      appBar: AppBar(
        title: const Text('FastLottie Workbench'),
        actions: [
          TextButton.icon(
            onPressed: () => unawaited(showCreditsSheet(context)),
            icon: const Icon(Icons.attribution_outlined, size: 18),
            label: const Text('Credits'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: switch (_tabIndex) {
        0 => const StickerGridTab(),
        1 => const RenderTiersTab(),
        2 => const PlaybackScopeTab(),
        _ => const DotLottieTab(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view),
            label: compact ? 'Grid' : 'Sticker & UI Grid',
          ),
          NavigationDestination(
            icon: const Icon(Icons.layers_outlined),
            selectedIcon: const Icon(Icons.layers),
            label: compact ? 'Tiers' : 'Render Tiers',
          ),
          NavigationDestination(
            icon: const Icon(Icons.visibility_outlined),
            selectedIcon: const Icon(Icons.visibility),
            label: compact ? 'Scope' : 'Playback Scope',
          ),
          const NavigationDestination(
            icon: Icon(Icons.animation_outlined),
            selectedIcon: Icon(Icons.animation),
            label: 'dotLottie',
          ),
        ],
      ),
    );
  }
}
