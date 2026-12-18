# FastSVG Gallery

Run `flutter run` from this directory. The local collection works offline.

![FastSVG gallery](preview.png)

| Try | Implementation |
| --- | --- |
| Play the sunset, change the sky, hide the tower | [CSS variables, controller batches and transforms](lib/demos/landscape.dart) |
| Paint individual petals or a class of shapes | [Vector hit testing, overrides and undo](lib/demos/experiments.dart) |
| Twist the ribbon, mask a tile or change the stroke | [Filters, patterns, gradients, blends and markers](lib/data/prints.dart) |
| Drag the divider, double-tap to zoom and pan | [Raster and vector rendering of one scene](lib/demos/archive.dart) |
| Switch from nested SVG to a pixelated stamp | [Memory input and a local PNG resolver](lib/demos/postcard.dart) |
| Recolor a symbol or change stroke weight | [Semantic roles, currentColor, palettes and tint](lib/demos/icons.dart) |
| Play the icon wave and change renderers | [Scene reuse and a scoped raster cache](lib/demos/wave.dart) |
| Paste XML, try Strict or inspect a sample | [Live compilation and diagnostics](lib/demos/editor.dart) |

**Icons** starts with 24 local symbols. Selecting another pack fetches its Iconify catalog from jsDelivr. **Playground** can import a URL on request. The editor keeps external image references disabled. Copy exports source XML without Flutter runtime overrides.

Run `flutter analyze` and `flutter test` to check the example. Network tests use an injected HTTP client.

The [Outfit font](assets/fonts/OFL.txt) is distributed under the SIL Open Font License.
