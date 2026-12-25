import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const FastLottieExampleApp());

class FastLottieExampleApp extends StatelessWidget {
  const FastLottieExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Default off-UI shared raster pipeline (supports .json, .tgs, .lottie).
            FastLottie.asset(
              'assets/tgs/emoji_u1f680.tgs',
              width: 128,
              height: 128,
            ),
            const SizedBox(width: 24),
            // Live semantic slot & targeted path styling without recompiling.
            FastLottie.asset(
              'assets/icons/compass.json',
              width: 96,
              height: 96,
              style: FastLottieStyle(
                values: [
                  LottieTarget.slot('surface').rgb(0xECFDF5),
                  LottieTarget.slot('fill').rgb(0xA7F3D0),
                  LottieTarget.slot('stroke').rgb(0x065F46),
                  LottieTarget.slot('accent').rgb(0xF59E0B),
                  LottieTarget.path([
                    'Compass',
                    'Outline',
                    '**',
                  ]).strokeWidth(12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
