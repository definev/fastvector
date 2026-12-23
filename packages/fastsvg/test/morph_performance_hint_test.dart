import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('dev.fastvector.fastsvg/hints');
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method != 'stop';
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  testWidgets('one session per group, suspend, resume and detach', (
    tester,
  ) async {
    Widget group(bool enabled) => FastSvgMorphPerformanceHint(
      enabled: enabled,
      child: const ColoredBox(color: Color(0xff223344)),
    );
    await tester.pumpWidget(group(false));
    expect(calls, isEmpty);
    await tester.pumpWidget(group(true));
    expect(calls.first.method, 'start');
    expect(calls.first.arguments, 3200000);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(calls.last.method, 'stop');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(calls.where((c) => c.method != 'paint').map((c) => c.method), [
      'start',
      'stop',
      'start',
      'stop',
    ]);
  });

  testWidgets('repainting siblings report one duration per frame', (
    tester,
  ) async {
    Widget grid(Color color) => Column(
      textDirection: TextDirection.ltr,
      children: [
        for (var i = 0; i < 2; i++)
          FastSvgMorphPerformanceHint(
            child: SizedBox.square(
              dimension: 32,
              child: ColoredBox(color: color),
            ),
          ),
      ],
    );
    await tester.pumpWidget(grid(const Color(0xff223344)));
    calls.clear();
    await tester.pumpWidget(grid(const Color(0xff334455)));
    expect(calls.single.method, 'paint');
    expect(calls.single.arguments, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('siblings share a session and disabled hosts still render', (
    tester,
  ) async {
    const group = FastSvgMorphPerformanceHint(
      child: SizedBox.square(dimension: 10),
    );
    await tester.pumpWidget(
      const Column(textDirection: TextDirection.ltr, children: [group, group]),
    );
    expect(calls.where((c) => c.method == 'start'), hasLength(1));
    await tester.pumpWidget(const SizedBox());
    expect(calls.last.method, 'stop');
    messenger.setMockMethodCallHandler(channel, null);
    await tester.pumpWidget(group);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
