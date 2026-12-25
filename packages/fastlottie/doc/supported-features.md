Supported 2D Lottie (`.json`), dotLottie (`.lottie`) and Telegram sticker (`.tgs`) features, After
Effects export guidelines for designers, and how to read
`UnsupportedLottieException` diagnostics.

---

## 1. Supported Feature Matrix

`fastlottie` supports standard Lottie JSON (`.json`), dotLottie v1/v2 bundles and gzip-compressed
Telegram stickers (`.tgs`). By default, the compiler validates the document,
including hidden layers (`hd: true`), and throws `UnsupportedLottieException`
for unsupported features. Opt-in lenient compilation can omit extra metadata
and unsupported optional layer effects and record their locations in
`FastLottieComposition.warnings`. See the [user guide](user-guide.md#4-handling-unsupported-features).

| [Round corners (`rd`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/round-corners.json) | [Repeater (`rp`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/repeater.json) | [Trim paths (`tm`)](https://github.com/definev/fastvector/blob/main/doc/assets/operators/trim.json) |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-round-corners.gif" width="124" alt="Corner radius from 0 to 48 px" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-repeater.gif" width="124" alt="Rotating group of 12 static copies" /> | <img src="https://raw.githubusercontent.com/definev/fastvector/main/doc/assets/fl-mod-trim.gif" width="124" alt="Arc from 22% to 88% of a circle" /> |

The square changes its corner radius. The wheel rotates as one layer with 12 fixed copies. The arc animates the end of a path from 22% to 88%. Select a heading to inspect the JSON.

| Category | Supported Features & Constraints |
| :--- | :--- |
| **Layers** | Shape (`ty: 4`), Null (`ty: 3`), Solid (`ty: 1`), Image (`ty: 2`: base64 data URI & dotLottie ZIP PNG/JPEG/BMP/GIF/WebP), Precomp (`ty: 0`); parenting, hidden flag (`hd`), `ip`/`op` ranges, Auto-Orient along path (`ao: 1`); 17 layer blend modes (`bm: 0..16`); normal and inverted alpha/luma track mattes from the preceding layer or any arbitrary target layer via `tp` (`tt: 1..4`); layer masks (`Add`, `Subtract`, `Intersect`, `Difference`, `None`, `inv`, opacity, and expansion `x`). |
| **Precomps** | Child timeline start offset (`st`) and non-zero stretch (`sr`), plus static or animated time remapping (`tm` in seconds, overriding offset/stretch). |
| **Shapes & Modifiers** | Cubic Bézier paths (`sh`), rectangles (`rc`) + corner radius, ellipses (`el`), stars & regular polygons (`sr`), reverse path direction (`d: 3` on `rc`/`el`/`sr`); nested groups (`gr`) & group transforms (`tr`); simultaneous (`m: 1`) and individual (`m: 2`) Trim Paths; Merge Paths (`mm: 1..5`: Merge, Add, Subtract, Intersect, Exclude); static or animated Offset Path (`op`: amount, Miter/Round/Bevel joins, miter limit). |
| **Round Corners** | `rd` with static or animated radius on sharp Bézier, rectangle and star/polygon corners. Open endpoints and curved vertices are preserved. Place before trim and merge. Stacked rounding and changing path closure are unsupported. |
| **Repeater** | `rp` after artwork and paints, before an optional final group transform. Static or animated count (0–256, rounded up), integer or fractional offset, static or animated anchor, position, rotation, scale, start/end opacity and both stacking orders. |
| **Dynamic properties** | Ordered style rules by path, property slot, constant solid RGB or all matching nodes. Color, opacity, stroke width, position, rotation, scale and gradient stop colors. |
| **Color slots** | Solid fill and stroke color `sid`, including precomps, static or keyframed defaults, dotLottie v2 `Color` rules with shared RGB easing and opaque app overrides. |
| **Paints** | Solid fills & strokes (`fl`, `st` with opacity, fill rule, cap, join, miter limit); linear & radial gradients (`gf`, `gs`) with animated color/opacity stops and radial focal point (`h`/`a`); animated stroke dashes, gaps, and offset. |
| **Layer Styles & Effects** | Gaussian Blur (`ef.ty: 29` `ADBE Gaussian Blur 2`: static or animated blurriness and H/V dimensions); Drop Shadow (`ef.ty: 25` `ADBE Drop Shadow` with Shadow Only and layer style `sy.ty: 1`: static or animated color, opacity, angle/direction, distance, and softness); sharp-edged Inner Shadow (`sy.ty: 2`: static params, Multiply, no blur/choke/noise); `ADBE Fill` (`ef.ty: 21`, optional animated color/opacity; cannot be combined with Inner Shadow on the same layer); `ADBE Set Matte3` (`ef.ty: 28` referencing a shape layer by `ind` on a normal shape layer without a track matte; chaining not supported). |
| **Transforms & Keyframes** | 2D transforms (`ks`: anchor, spatial Bézier position, split X/Y position, rotation, uniform/non-uniform scale, opacity, animated skew/axis); static, hold, linear, and cubic Bézier keyframes (including per-component point easing). |
| **Path Morphing** | Animated paths (`v`/`i`/`o` interpolation) with matching vertex counts across keyframes; open/closed state may change at keyframes. |
| **Compiled Expressions** | `ADBE Layer Control`; expressions referencing `scale`, `rotation`, or `opacity` via `content(...)` within the same layer; Bézier path references via `thisComp.layer(...).content(...).path` within the same composition. Missing, duplicate, or cyclic targets are rejected at compile time. |
| **Layout & Timing** | Source FPS, raster FPS cap (`maximumFrameRate`), vector subframes (`useFrameRate: false`), reverse scrubbing/playback, non-zero composition `ip`, named timeline `markers` (`markers`, `marker(name)`, `markerProgressRange(name)`), and `BoxFit` modes (`contain`, `cover`, `fill`, `fitWidth`, `fitHeight`, `none`, `scaleDown`). |

*(Note: Parent opacity is not inherited by child layers through parenting; opacity
is applied per paint/layer as authored. Shape/group-level blend modes are not
applied separately from layer blend modes.)*

---

## 2. After Effects / Designer Export Checklist

Share these rules with motion designers exporting `.json`, `.lottie` or `.tgs` files for
`fastlottie`:

| Pitfall | Why It Fails | Recommended Fix in After Effects |
| :--- | :--- | :--- |
| **Text / Font layers** | Text & dynamic font glyphs (`ty: 5`) are out of scope. | Right-click text layers -> **Create -> Create Shapes from Text**, then delete the original text layer. |
| **Unbundled external images** | Image layers (`ty: 2`) support embedded base64 data URIs and images bundled inside `.lottie` ZIP archives, but external file/URL paths (`u`/`p`) are not fetched automatically. | Embed raster assets as base64 data URIs or pack them in a `.lottie` archive (`images/` or `i/`). |
| **Hidden / guide layers** | `fastlottie` validates hidden layers (`hd: true`) too. | Delete muted, guide, or reference layers before exporting rather than hiding them with the eye icon. |
| **3D layers / Cameras** | 3D transforms (`ddd: 1`) and cameras are out of scope. | Keep 3D switch off on every layer and precomp. |
| **Chained Track Mattes** | A matte source layer cannot itself have a track matte (`tt != 0`). | Flatten matte sources or precompose before applying a second matte. |
| **Unsupported effects/styles** | Effects outside Gaussian Blur, Drop Shadow, Fill, Set Matte, Layer Control, and sharp Inner Shadow fail in strict mode. | Bake unsupported effects or enable lenient compilation to ignore optional effects with warnings. |
| **Arbitrary JS expressions** | General runtime expression engines are not included. | Select expression properties -> **Animation -> Keyframe Assistant -> Convert Expression to Keyframes**. |
| **Changing vertex count in morphs** | Path morph keyframes must keep the same number of vertices. | Re-key or match vertex counts across path morph keyframes. |
| **dotLottie themes and state machines** | Only opaque RGB color rules for solid fills and strokes are supported. Theme expressions, other rule types and state machine playback are unsupported. | Use color slots and select a standalone animation with `FastLottieOptions(animationId: ...)`. |

---

## 3. Diagnosing `UnsupportedLottieException`

Strict compilation reports unsupported features at compile time. Catch
`UnsupportedLottieException` around loaders (or inspect `error` inside
`errorBuilder`) to log the exact JSON path and reason:

```dart
try {
  final composition = await FastLottieComposition.loadAsset('assets/anim.json');
  return FastLottie(composition: composition);
} on UnsupportedLottieException catch (error) {
  debugPrint('Unsupported Lottie feature at ${error.jsonPath}: ${error.message}');
  return fallbackWidget;
}
```

### Common `jsonPath` Clues

- **`$.layers[2].ty` (`Layer type 5`)** — Layer index `2` is a text layer (`5`).
- **`$.layers[1].ddd` (`Unsupported nonzero ddd`)** — Layer index `1` has 3D enabled.
- **`$.layers[3].tp` (`Missing matte source ...` / `Chained matte`)** — Track matte target `tp` on layer `3` does not exist or references another matted layer.
- **`$.layers[0].ef` (`Fill with Inner Shadow` or `Unsupported field`)** — Effect stack on layer `0` combines incompatible effects or uses an unsupported AE effect.
- **`$.assets` / `$.comps`** — Issue inside a precomp or asset entry rather than the root layer array.
