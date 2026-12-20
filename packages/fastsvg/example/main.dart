import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const FastSvgExampleApp());

const _sceneSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 160 100">
  <style>
    .sky { fill: var(--sky, #FFF4DE); }
    .sun { fill: var(--sun, #E67622); }
    .hill { fill: var(--hill, #2D7A5E); }
  </style>
  <rect id="sky" class="sky" width="160" height="100" rx="14" />
  <circle id="sun" class="sun" cx="122" cy="34" r="18" />
  <path id="hill-back" class="hill" opacity="0.55" d="M0 78 Q42 46 88 74 T160 66 V100 H0 Z" />
  <path id="hill-front" class="hill" d="M0 84 Q56 54 114 82 T160 76 V100 H0 Z" />
</svg>
''';

class FastSvgExampleApp extends StatefulWidget {
  const FastSvgExampleApp({super.key});

  @override
  State<FastSvgExampleApp> createState() => _FastSvgExampleAppState();
}

class _FastSvgExampleAppState extends State<FastSvgExampleApp> {
  final _controller = FastSvgController();
  var _night = false;

  void _toggleDayNight() {
    _night = !_night;
    _controller.setTokens(
      _night
          ? const {
              '--sky': Color(0xFF151E32),
              '--sun': Color(0xFFFDE68A),
              '--hill': Color(0xFF1E3A5F),
            }
          : const {
              '--sky': Color(0xFFFFF4DE),
              '--sun': Color(0xFFE67622),
              '--hill': Color(0xFF2D7A5E),
            },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: FastSvg.string(
          _sceneSvg,
          width: 240,
          height: 150,
          controller: _controller,
          semanticsLabel: 'Interactive sunset scene',
          onTapNode: (hit) {
            if (hit.nodeId == 'sun') _toggleDayNight();
          },
        ),
      ),
    );
  }
}
