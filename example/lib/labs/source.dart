import 'dart:async';
import 'dart:convert';

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import 'presets.dart';

class SourceLab extends StatefulWidget {
  const SourceLab({super.key});
  @override
  State<SourceLab> createState() => _SourceLabState();
}

class _SourceLabState extends State<SourceLab> {
  final editor = TextEditingController(), url = TextEditingController();
  FastLottieCancelToken? token;
  FastLottieComposition? comp;
  Object? error;
  bool busy = false, remote = false, simd = true;
  FastLottieCompliance compliance = FastLottieCompliance.strict;
  String original = '', preset = 'Bell', bell = '';
  void select(String name) {
    preset = name;
    original = name == 'Bell'
        ? bell
        : const JsonEncoder.withIndent('  ').convert(sourcePreset(name));
    editor.text = original;
    unawaited(run());
  }

  @override
  void initState() {
    super.initState();
    unawaited(seed());
  }

  Future<void> seed() async {
    try {
      final data = await rootBundle.loadString('assets/ui/notification.json');
      if (!mounted) return;
      bell = const JsonEncoder.withIndent('  ').convert(jsonDecode(data));
      original = bell;
      if (editor.text.isEmpty) editor.text = bell;
      if (!remote) await run();
    } catch (e) {
      if (mounted) setState(() => error = e);
    }
  }

  @override
  void dispose() {
    token?.cancel();
    editor.dispose();
    url.dispose();
    super.dispose();
  }

  void refresh() {
    if (!remote) {
      unawaited(run());
    } else {
      token?.cancel();
      setState(() {
        busy = false;
        comp = null;
        error = null;
      });
    }
  }

  Future<void> run() async {
    token?.cancel();
    final current = token = FastLottieCancelToken();
    setState(() {
      busy = true;
      error = null;
      comp = null;
    });
    try {
      final options = FastLottieOptions(compliance: compliance, useSimd: simd);
      final FastLottieComposition next;
      if (remote) {
        final uri = Uri.tryParse(url.text.trim());
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          throw const FormatException('Enter an HTTPS URL');
        }
        next = await FastLottieComposition.loadNetwork(
          uri,
          options: options,
          cancelToken: current,
        );
      } else {
        next = await FastLottieComposition.fromBytesAsync(
          utf8.encode(editor.text),
          options: options,
        );
      }
      if (!current.isCancelled) comp = next;
    } catch (e) {
      if (!current.isCancelled) error = e;
    } finally {
      if (!current.isCancelled) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = comp;
    return Studio(
      stage: ColoredBox(
        color: lilac,
        child: busy
            ? loading(context)
            : result != null
            ? FractionallySizedBox(
                widthFactor: .65,
                heightFactor: .65,
                child: FastLottie(composition: result, mode: vector),
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SelectableText(
                    error?.toString() ?? 'JSON · TGS · dotLottie',
                    style: label,
                  ),
                ),
              ),
      ),
      controls: [
        Options(const {false: 'JSON', true: 'URL'}, remote, (v) {
          setState(() => remote = v);
          refresh();
        }),
        if (remote)
          TextField(
            controller: url,
            onSubmitted: (_) => unawaited(run()),
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(hintText: 'https://…'),
          )
        else ...[
          DropdownButton<String>(
            value: preset,
            isExpanded: true,
            items: [
              for (final name in [
                'Bell',
                'Expression',
                'Time remap',
                'Fill effect',
                'Inner shadow',
              ])
                DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: bell.isEmpty
                ? null
                : (name) {
                    if (name != null) select(name);
                  },
          ),
          TextField(
            controller: editor,
            minLines: 5,
            maxLines: 7,
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(fontSize: 12),
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: original.isEmpty
                    ? null
                    : () {
                        editor.text = editor.text.replaceFirst(
                          '{',
                          '{\n  "extra": true,',
                        );
                        unawaited(run());
                      },
                child: const Text('Extra field'),
              ),
              TextButton(
                onPressed: original.isEmpty
                    ? null
                    : () {
                        editor.text = original;
                        unawaited(run());
                      },
                child: const Text('Reset'),
              ),
            ],
          ),
        ],
        Options(
          const {
            FastLottieCompliance.strict: 'Strict',
            FastLottieCompliance.lenient: 'Lenient',
          },
          compliance,
          (v) {
            setState(() => compliance = v);
            refresh();
          },
        ),
        if (isSimdSupported)
          Options(const {true: 'SIMD', false: 'Scalar'}, simd, (v) {
            setState(() => simd = v);
            refresh();
          }),
        FilledButton(
          onPressed: busy
              ? () => setState(() {
                  token?.cancel();
                  busy = false;
                })
              : run,
          child: Text(
            busy
                ? 'Cancel'
                : error != null
                ? 'Retry'
                : 'Run',
          ),
        ),
        if (result != null) ...[
          Text(
            '${result.width.round()} × ${result.height.round()} · ${result.frameCount} frames · ${result.frameRate} fps',
            style: note,
          ),
          for (final warning in result.warnings)
            SelectableText('$warning', style: note),
        ],
      ],
    );
  }
}
