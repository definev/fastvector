import 'dart:async';
import 'dart:convert';

import 'package:fastsvg/fastsvg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../gallery/ui.dart';
import '../data/prints.dart';
import '../services/remote_svg_service.dart';

class EditButton extends StatelessWidget {
  const EditButton(this.source, {super.key, this.tokens});
  final String source;
  final Map<String, Color>? tokens;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Edit SVG',
    onPressed: () => push(context, Editor(source: source, tokens: tokens)),
    icon: const Icon(Icons.code_rounded),
  );
}

class Editor extends StatefulWidget {
  const Editor({super.key, this.source, this.tokens, this.repository});
  final String? source;
  final Map<String, Color>? tokens;
  final RemoteSvgRepository? repository;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late final samples = {
    'Flower': flower,
    'Silk': ribbon(),
    'Tiles': textile(1, 1, 0, 1),
    'Sandbox': probe,
  };
  late final code = TextEditingController(text: widget.source ?? flower);
  bool strict = false;
  bool importing = false;
  int background = 0;
  Timer? timer;
  FastSvgCancelToken? _importToken;
  FastSvgScene? scene;
  String? message;
  @override
  void initState() {
    super.initState();
    compile();
  }

  void compile() {
    timer?.cancel();
    try {
      scene = FastSvgDocument.parse(
        code.text,
        options: SvgCompileOptions(
          mode: strict ? SvgDiagnosticMode.strict : SvgDiagnosticMode.tolerant,
        ),
      );
      message = scene!.diagnostics.isEmpty
          ? null
          : scene!.diagnostics.join('\n');
    } catch (e) {
      scene = null;
      message = e.toString();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    _importToken?.cancel();
    code.dispose();
    super.dispose();
  }

  Future<void> importUrl() async {
    var input = '';
    final source = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import SVG'),
        content: TextField(
          onChanged: (v) => input = v,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'https://… or /path/to/file.svg',
          ),
          onSubmitted: Navigator.of(ctx).pop,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, input),
            child: const Text('Load'),
          ),
        ],
      ),
    );
    if (source == null || source.trim().isEmpty || !mounted) return;
    final trimmed = source.trim();
    final previous = code.text;
    _importToken?.cancel();
    final token = _importToken = FastSvgCancelToken();
    setState(() => importing = true);
    try {
      final String loadedSvg;
      final parsedUri = Uri.tryParse(trimmed);
      final isHttp =
          parsedUri != null &&
          (parsedUri.isScheme('http') || parsedUri.isScheme('https'));
      if (isHttp) {
        final data = await widget.repository!.fetchDirectSvgUrl(
          trimmed,
          cancelToken: token,
        );
        loadedSvg = data.icon.rawSvg;
      } else {
        final bytes = await FastSvgDocument.readFileBytes(
          trimmed,
          cancelToken: token,
        );
        loadedSvg = utf8.decode(bytes, allowMalformed: false);
      }
      if (mounted && !token.isCancelled && code.text == previous) {
        setState(() {
          code.text = loadedSvg;
          compile();
        });
      }
    } on FastSvgNetworkCancelledException {
      // Cancelled by dispose or a newer import request.
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted && identical(_importToken, token)) {
        setState(() => importing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: [lilac, paper, midnight][background],
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (scene != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: FastSvg.scene(
                  scene!,
                  renderMode: vector,
                  currentColor: background == 2 ? paper : ink,
                  tokens: widget.tokens,
                ),
              )
            else
              const Center(
                child: Icon(Icons.code_off, color: orange, size: 46),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton.filled(
                tooltip: 'Background',
                onPressed: () =>
                    setState(() => background = (background + 1) % 3),
                icon: const Icon(Icons.contrast_rounded),
              ),
            ),
          ],
        ),
      ),
    );
    final editor = Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.source == null)
                PopupMenuButton<String>(
                  tooltip: 'Presets',
                  onSelected: (v) => setState(() {
                    code.text = samples[v]!;
                    compile();
                  }),
                  itemBuilder: (_) => [
                    for (final name in samples.keys)
                      PopupMenuItem(value: name, child: Text(name)),
                  ],
                  child: const Row(
                    children: [
                      Text('Presets', style: label),
                      Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              if (widget.repository != null)
                IconButton(
                  tooltip: 'Import URL',
                  icon: importing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.link),
                  onPressed: importing ? null : importUrl,
                ),
              const SizedBox(width: 14),
              const Text('Strict', style: label),
              Switch.adaptive(
                value: strict,
                onChanged: (v) => setState(() {
                  strict = v;
                  compile();
                }),
              ),
              IconButton(
                tooltip: 'Copy SVG',
                icon: const Icon(Icons.copy_rounded, size: 20),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code.text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('SVG copied'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: TextField(
            controller: code,
            expands: true,
            maxLines: null,
            minLines: null,
            autocorrect: false,
            enableSuggestions: false,
            smartQuotesType: SmartQuotesType.disabled,
            smartDashesType: SmartDashesType.disabled,
            keyboardType: TextInputType.multiline,
            textAlignVertical: TextAlignVertical.top,
            style: mono.copyWith(fontSize: 14, height: 1.6),
            decoration: InputDecoration(
              filled: true,
              fillColor: context.panel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (_) {
              timer?.cancel();
              timer = Timer(
                const Duration(milliseconds: 240),
                () => setState(compile),
              );
            },
          ),
        ),
        if (message != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 76),
            child: SingleChildScrollView(
              child: SelectableText(
                message!,
                style: mono.copyWith(
                  color: context.dark ? butter : const Color(0xffa33915),
                ),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              '${scene!.width.round()} × ${scene!.height.round()}   ·   ${scene!.geometries.length} paths',
              style: mono,
            ),
          ),
      ],
    );
    final body = LayoutBuilder(
      builder: (context, c) {
        final side = c.maxWidth >= 760;
        if (c.maxHeight < 310) return editor;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Flex(
            direction: side ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(flex: side ? 5 : 4, child: art),
              SizedBox(width: side ? 24 : 0, height: side ? 0 : 8),
              Expanded(flex: side ? 5 : 6, child: editor),
            ],
          ),
        );
      },
    );
    if (widget.source == null) return Frame(body);
    return PageShell('Playground', body);
  }
}
