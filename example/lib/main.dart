import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'gallery/home.dart';
import 'gallery/ui.dart';
import 'labs/icons.dart';
import 'labs/stickers.dart';
import 'tabs/dotlottie_tab.dart';
import 'widgets/credits_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) unawaited(ensureSimdReady());
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'LottieFiles',
    ], await rootBundle.loadString('assets/illustrations/LICENSE.txt'));
    yield LicenseEntryWithLineBreaks([
      'Meteocons',
    ], await rootBundle.loadString('assets/motion/METEOCONS.txt'));
    yield LicenseEntryWithLineBreaks([
      'Generative Icons',
    ], await rootBundle.loadString('assets/motion/GENERATIVE.txt'));
    yield LicenseEntryWithLineBreaks([
      'Outfit',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  runApp(const FastLottieExampleApp());
}

class FastLottieExampleApp extends StatelessWidget {
  const FastLottieExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FastLottie',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: purple,
        primary: ink,
        surface: paper,
        onSurface: ink,
      ),
      splashFactory: NoSplash.splashFactory,
    ),
    home: const _Gallery(),
  );
}

class _Gallery extends StatefulWidget {
  const _Gallery();
  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int index = 0;
  final favorites = <String>{};
  bool paused = false;
  @override
  void initState() {
    super.initState();
    if (const bool.fromEnvironment('DOTLOTTIE_DEMO')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(openLab(context, 'dotLottie', const DotLottieTab()));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final small = bounds.maxWidth < 720;
      final nav = Options(
        {0: 'Gallery', 1: 'Stickers', 2: 'Icons', 3: 'Labs'},
        index,
        (i) => setState(() => index = i),
      );
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1220),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      small ? 16 : 28,
                      small ? 12 : 22,
                      small ? 10 : 24,
                      small ? 12 : 22,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          flex: 3,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Pressable(
                              onTap: () => setState(() => index = 0),
                              child: const _Wordmark(),
                            ),
                          ),
                        ),
                        if (!small) ...[
                          SizedBox(width: 350, child: nav),
                          const Spacer(flex: 2),
                        ],
                        if (index == 0 || index == 3)
                          IconButton(
                            tooltip: paused
                                ? 'Play previews'
                                : 'Pause previews',
                            onPressed: () => setState(() => paused = !paused),
                            icon: Icon(
                              paused
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                            ),
                          ),
                        IconButton(
                          tooltip: 'Credits',
                          onPressed: () => unawaited(showCreditsSheet(context)),
                          icon: const Icon(Icons.info_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: switch (index) {
                      1 => Stickers(saved: favorites),
                      2 => const IconGallery(),
                      _ => TickerMode(
                        enabled: !paused,
                        child: Home(
                          key: ValueKey(index),
                          labs: index == 3,
                          select: (i) => setState(() => index = i),
                        ),
                      ),
                    },
                  ),
                  if (small)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: nav,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform(
          transform: Matrix4.skewX(-.34),
          alignment: Alignment.center,
          child: Column(
            spacing: 3,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final width in [31.0, 23.0, 11.0])
                Container(
                  width: width,
                  height: 7,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const Text('FastLottie', style: heading),
      ],
    ),
  );
}
