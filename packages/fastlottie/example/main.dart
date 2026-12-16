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
            // Live color & stroke styling without recompiling the source.
            FastLottie.asset(
              'assets/ui/settings.json',
              width: 64,
              height: 64,
              style: FastLottieStyle(
                values: [
                  LottieTarget.originalRgb(0x000000).rgb(0x0364F7),
                  const LottieTarget.all().strokeWidth(2.4),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
