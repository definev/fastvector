import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:material_ui/material_ui.dart';

import '../data/symbols.dart';
import '../gallery/ui.dart';
import '../services/remote_svg_service.dart';
import 'editor.dart';

final localIcons = {
  for (final item in semanticIcons)
    item.name: (FastSvgDocument.parse(item.svg), item.svg),
};

class IconWall extends StatefulWidget {
  const IconWall(this.repository, {super.key});
  final RemoteSvgRepository repository;
  @override
  State<IconWall> createState() => _IconWallState();
}

class _IconWallState extends State<IconWall> {
  int pack = 0;
  RemoteIconCatalog? catalog;
  bool failed = false, dense = false;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> load(int index) async {
    setState(() {
      catalog = null;
      pack = index;
      failed = false;
      search.clear();
    });
    if (index == 0) return;
    try {
      final result = await widget.repository.loadCatalog(
        famousIconPacks[index - 1],
      );
      if (mounted && pack == index) setState(() => catalog = result);
    } catch (_) {
      if (mounted && pack == index) setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final names = pack == 0
        ? localIcons.keys
              .where((s) => s.toLowerCase().contains(search.text.toLowerCase()))
              .toList()
        : catalog?.filter(search.text) ?? <String>[];
    return Frame(
      Column(
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              PopupMenuButton<int>(
                tooltip: 'Icon sets',
                onSelected: load,
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 0, child: Text('Studio')),
                  for (var i = 0; i < famousIconPacks.length; i++)
                    PopupMenuItem(
                      value: i + 1,
                      child: Text(famousIconPacks[i].name),
                    ),
                ],
                child: Row(
                  children: [
                    Text(
                      pack == 0 ? 'Studio' : famousIconPacks[pack - 1].name,
                      style: label,
                    ),
                    const Icon(Icons.keyboard_arrow_down),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search ${names.length}',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: context.panel,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: dense ? 'Large icons' : 'Dense grid',
                icon: Icon(
                  dense ? Icons.grid_view_rounded : Icons.grid_on_rounded,
                ),
                onPressed: () => setState(() => dense = !dense),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(
            child: failed
                ? Center(
                    child: Choices(
                      const ['Retry', 'Use Studio'],
                      0,
                      (v) => load(v == 0 ? pack : 0),
                    ),
                  )
                : pack != 0 && catalog == null
                ? const Center(child: CircularProgressIndicator())
                : names.isEmpty
                ? const Center(child: Text('No icons'))
                : GridView.builder(
                    key: ValueKey((pack, search.text, dense)),
                    padding: const EdgeInsets.only(bottom: 16),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: dense ? 66 : 154,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: names.length,
                    itemBuilder: (context, i) {
                      final name = names[i];
                      final remote = pack == 0
                          ? null
                          : widget.repository.getOrCompile(catalog!, name);
                      final icon = remote == null
                          ? localIcons[name]
                          : (remote.scene, remote.rawSvg);
                      if (icon == null) {
                        return const Icon(Icons.broken_image_outlined);
                      }
                      final size = dense ? 27.0 : 50.0;
                      return ArtButton(
                        name: name,
                        onTap: () => push(context, IconStudio(name, icon.$2)),
                        child: Container(
                          decoration: BoxDecoration(
                            color: context.panel,
                            borderRadius: BorderRadius.circular(
                              dense ? 12 : 20,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: FastSvg.scene(
                                  icon.$1,
                                  width: size,
                                  height: size,
                                  renderMode: vector,
                                  currentColor: pack == 0
                                      ? [
                                          orange,
                                          colors[4],
                                          colors[5],
                                          context.foreground,
                                        ][i % 4]
                                      : context.foreground,
                                ),
                              ),
                              if (!dense)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    6,
                                    10,
                                    6,
                                    0,
                                  ),
                                  child: Text(
                                    name,
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class IconStudio extends StatefulWidget {
  const IconStudio(this.name, this.xml, {super.key});
  final String name, xml;
  @override
  State<IconStudio> createState() => _IconStudioState();
}

class _IconStudioState extends State<IconStudio> {
  late int mode = widget.xml.contains('data-role') ? 3 : 0;
  int role = 0;
  bool rtl = false;
  double weight = 1;
  final paints = [colors[4], colors[5], colors[1]];
  @override
  Widget build(BuildContext context) {
    final values = paints.map((e) => Color32(e.toARGB32())).toList();
    final palette = switch (mode) {
      1 => FastSvgPalette.monochrome(values.first),
      2 => FastSvgPalette.hierarchical(values.first),
      3 => FastSvgPalette.palette(
        primary: values[0],
        secondary: values[1],
        tertiary: values[2],
      ),
      _ => null,
    };
    return PageShell(
      widget.name,
      Studio(
        Padding(
          padding: const EdgeInsets.all(40),
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: FastSvg.string(
              widget.xml,
              currentColor: paints.first,
              renderMode: vector,
              matchTextDirection: true,
              palette: palette,
              strokeWidthScale: weight,
              tint: mode == 4 ? paints.first : null,
            ),
          ),
        ),
        [
          Choices(
            const ['Original', 'Mono', 'Hierarchy', 'Palette', 'Tint'],
            mode,
            (v) => setState(() {
              mode = v;
              role = 0;
            }),
          ),
          if (mode == 3)
            Choices(
              const ['Primary', 'Secondary', 'Tertiary'],
              role,
              (v) => setState(() => role = v),
            ),
          Swatches(paints[role], (v) => setState(() => paints[role] = v)),
          if (widget.xml.contains('stroke='))
            Dial(
              'Stroke',
              weight,
              .25,
              2.5,
              (v) => setState(() => weight = v),
              suffix: '×',
            ),
        ],
        background: const Color(0xffe6e5ee),
      ),
      actions: [
        IconButton(
          tooltip: rtl ? 'Switch to LTR' : 'Switch to RTL',
          icon: Icon(
            rtl
                ? Icons.format_textdirection_r_to_l_rounded
                : Icons.format_textdirection_l_to_r_rounded,
          ),
          onPressed: () => setState(() => rtl = !rtl),
        ),
        EditButton(widget.xml),
      ],
    );
  }
}
