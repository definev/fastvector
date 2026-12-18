# FastSVG · Kế hoạch Kiến trúc & Phát triển cho Dart và Flutter

Đề xuất cập nhật ngày 17/12/2026, dựa trên điều tra trực tiếp mã nguồn FastVector 0.1.0 (`bce2ec4`).
Xem [roadmap chung](ROADMAP.md#4-fastsvg) và [khảo sát corpus ban đầu](../benchmark/fastsvg/README.md).

**Quyết định kiến trúc cốt lõi** là xây một compiler SVG bằng Dart thuần (`fastsvg_core`), biên dịch một lần sang `FastSvgScene` bất biến dạng Struct-of-Arrays (SoA) để nhiều widget và tác vụ xuất ảnh dùng chung trong cùng isolate/worker, chạy đồng nhất trên cả CPU SIMD (`fastvector`) và Flutter GPU (`fastvector_flutter` — Impeller/Skia).

**Chiến lược phân pha (3 Phase):**
- **Phase 1 (Core Rendering P0):** Nâng cấp hạ tầng `fastvector` đang thiếu, dựng conformance runner, parser và trình render SVG tĩnh P0 với hiệu năng/bộ nhớ tối ưu (tùy biến tối giản: `currentColor` và `tint`). Giữ sẵn **3 điểm chờ chi phí gần bằng 0** trong `FastSvgScene` để không phải viết lại ở Phase 3.
- **Phase 2 (Effects, Atlas, Binary & Documents P1–P2):** Hoàn thiện mask BT.709, Hybrid Filter DAG (`ui.ImageFilter` / `FragmentProgram` GLSL + bounded CPU fallback), Shared Icon Texture Atlas, định dạng nhị phân phiên bản hóa `.fsvg` v1 (`fastsvg_cli`), `<image>`, `<marker>`, `<text>` và `<pattern>`.
- **Phase 3 (Runtime Styling & Interactivity):** Full CSS `<style>` engine + CSS Custom Properties (`var(--token)`), SF-Symbols-inspired Palette/Hierarchical modes, `FastSvgController` với Compiled Handles 120fps, `FastSvgStyle` isolate-safe, và Interactive Hit-Testing chính xác theo đường cong.

### Ba tình huống kiểm chứng thiết kế

1. **Danh sách 1.000 icon** dùng lặp lại vài chục asset ở kích thước/DPR ổn định — cuộn mượt 120Hz (p95 < 4 ms), dùng chung scene bất biến, không nhân bản path theo widget.
2. **Illustration phức tạp** có `defs`/`use`, gradient nhiều stop có `gradientTransform`, mask và filter nhiều nhánh — [doc/logo.svg](logo.svg) là bài kiểm tra biểu tượng bắt buộc đạt 100% độ chính xác pixel.
3. **Đồng nhất Dart & Flutter:** Cùng nguồn SVG chạy trên Dart CLI/Server (xuất premultiplied BGRA8888 / PNG qua C11 NEON/SSE2 hoặc Wasm SIMD128) và Flutter Mobile/Desktop/Web. Không âm thầm bỏ qua hiệu ứng — mọi tính năng thiếu đều phát chẩn đoán rõ ràng.

---

## 1. Phạm vi “Đầy đủ” (SVG 2 Secure Static Mode)

Lấy [SVG 2 secure static mode](https://www.w3.org/TR/SVG2/conform.html#secure-static-mode) làm chuẩn mục tiêu cho đồ họa tĩnh. Công bố ma trận tương thích theo **từng thuộc tính, tổ hợp và backend** kèm fixture, sai số và phiên bản. `<script>`, DOM trình duyệt, HTML trong `<foreignObject>`, tải tài nguyên ngoài tự động và SMIL nằm ngoài phạm vi thiết kế.

| Mốc | Phạm vi cam kết kiểm thử | Ca biên bắt buộc phải vượt qua |
|---|---|---|
| **Phase 1 · P0 (Icon & Hình học/Paint/Cấu trúc)** | Toàn bộ lệnh `path` (`M/L/H/V/C/S/Q/T/A/Z`), hình cơ bản (`rect` kể cả `rx ≠ ry`, `circle`, `ellipse`, `line`, `polygon`, `polyline`), `transform`, nested `<svg>`, đơn vị (`px`, `%`, `em`, `pt`, `mm`...), `viewBox`, `preserveAspectRatio`, `display`/`visibility`, presentation attributes, inline `style`, kế thừa, `currentColor`, fill/stroke & opacity riêng, fill/clip rule, cap/join/miter, dasharray/dashoffset, group opacity, linear/radial gradient (`gradientTransform`, `spreadMethod`, `userSpaceOnUse`/`objectBoundingBox`), `defs`/`g`/`symbol`/`use`/`clipPath` (hợp nhiều con), `href`/`xlink:href`. | Arc xoay & suy biến, số mũ khoa học, `rx ≠ ry`, chỉ có `viewBox`, `meet`/`slice`/`none`, hai `<use>` khác màu, forward reference, `clipPath` nhiều con, gradient trên bbox 4:1, stop trùng, `dasharray="0 4"` nét chấm tròn/vuông, opacity trên vùng chồng. |
| **Phase 2 · P1 (Illustration & Effects)** | `<mask>` (luminance BT.709 & alpha, `maskUnits`/`maskContentUnits`), `<image>` (data URI PNG/JPEG/WebP + resolver + nested SVG), `<filter>` DAG (`SourceGraphic`/`SourceAlpha`/`FillPaint`/`StrokePaint`, `feGaussianBlur`, `feDropShadow`, `feOffset`, `feFlood`, `feComposite` gồm `over`/`in`/`out`/`atop`/`xor`/`arithmetic`, `feMerge`, `feColorMatrix`, `feBlend`, `feMorphology`, `feComponentTransfer`, filter regions, `linearRGB`/`sRGB`), `mix-blend-mode`/`isolation`, `<marker>`, `vector-effect="non-scaling-stroke"`, `paint-order`, `<style>` cơ bản. | [logo.svg](logo.svg) nguyên bản (100% pixel parity), mask màu bán trong suốt, bóng cắt theo filter region, marker xoay `orient="auto-start-reverse"`, ảnh nhúng giữ tỷ lệ. |
| **Phase 2 · P2 (Tài liệu & SVG 2)** | `<text>`, `<tspan>`, `<textPath>`, mảng `x/y/dx/dy/rotate`, `text-anchor`, `dominant-baseline`, tiếng Việt dấu tổ hợp, ligature & BiDi/RTL, `<pattern>`, `radialGradient` `fr`, `pathLength` nâng cao, filters còn lại (`feTurbulence`, `feDisplacementMap`, `feConvolveMatrix`, `feTile`, lighting). | Ba sơ đồ trong [doc/assets](assets), tiếng Việt & RTL, fallback font, pattern có `patternTransform`, filter nhiều nhánh. |
| **Phase 3 · Styling & Interactivity** | Full CSS `<style>` selectors + specificity + combinators + **CSS Custom Properties (`var(--token, fallback)`)**, SF-Symbols-style Palette/Hierarchical modes, `FastSvgController` + Compiled Handles + Reverse Dependency Graph, `FastSvgStyle` isolate-safe, **Interactive Hit-Testing** chính xác theo hình học đường cong. | Đổi theme Dark/Light trên 1.000 icon ở 120fps (< 4 ms p95) với 0 parse lại và 0 dựng lại `ui.Path`; sửa độc lập từng instance `<use>`; hit-test chính xác trên bản đồ/sơ đồ cong. |

Khảo sát 459 file XML đọc được trong [khảo sát ban đầu](../benchmark/fastsvg/README.md) cho thấy 107 file có `<clipPath>`, 86 có `<use>`, 52 có inline `style`, 29 có `gradientTransform` và 42 có `<text>`. Vì vậy `gradientTransform` và inline `style` được đặt ngay trong Phase 1 (P0).

---

## 2. Bài học Kiến trúc từ các Hệ sinh thái Renderer

| Hệ sinh thái / Engine | Cơ chế đã khảo sát | Bài học áp dụng vào FastSVG |
|---|---|---|
| **Android · `VectorDrawable` & Jetpack Compose `ImageVector`** | `VectorDrawable` biên dịch XML thành cây path/group, cache 1 bitmap (dễ thrash khi đổi kích thước), runtime chủ yếu monochromatic tint. `ImageVector` sinh code Kotlin thuần (zero-parse, bám `MaterialTheme`). | Tách compile khỏi vẽ; cache raster đa kích thước/atlas tránh thrashing; hỗ trợ tùy chọn build-time `.fsvg` và micro-icon codegen. |
| **Android · `AndroidSVG` + `Coil`** | Runtime Java XML parser; `RenderOptions.css(...)` cho phép tiêm CSS khi vẽ; thiếu SVG filters. | Phase 3 tách override khỏi nguồn, nhưng biên dịch selector 1 lần thành handle thay vì parse CSS mỗi frame. |
| **iOS · `SVGKit`, `SwiftDraw`, `CoreSVG` & Apple SF Symbols** | `SVGKit` giữ DOM + cây `CALayer` (nặng bộ nhớ); `CoreSVG` là private SPI rủi ro; **SF Symbols** có cơ chế `.monochrome`, `.hierarchical`, `.palette`, `.multicolor` xuất sắc. | Chỉ cô lập offscreen layer khi thực sự cần compositing; tuyệt đối không dùng private SPI; mang mô hình **Hierarchical/Palette** lên Phase 3. |
| **Flutter · `flutter_svg` + `vector_graphics` (`.vec`)** | Biên dịch sang `.vec` tối ưu clip/opacity/group, nhưng **`.vec` không đảm bảo tương thích phiên bản**, `ColorMapper` chạy lúc parse, và **compiler 1.3.9 vẫn âm thầm nuốt `feFlood`/`feComposite`** trên [logo.svg](logo.svg) (72.049 pixel khác biệt trong `librsvg`). | `.fsvg` v1 có header version + magic + checksum; **không bao giờ âm thầm bỏ hiệu ứng** (diagnostics cả ở release); không dùng `.vec` làm scene gốc. |
| **Flutter · `jovial_svg` (`.si`)** | Nhị phân `.si` nhanh hơn XML 5–20×; tách chế độ compact (nhỏ gọn) và DAG (sửa được node); thiếu CSS đầy đủ & filters. | Tách cờ metadata (`none` cho icon tĩnh hoàn toàn vs `idsAndVars`/`all` cho Phase 3). |
| **Web · Blink (`RenderingNG`), WebKit (`LBSE`), Gecko (`WebRender`)** | Hợp nhất pipeline CSS+SVG, `LayoutSVGResourceContainer` theo dõi **cạnh ngược (reverse edges)** từ tài nguyên tới node, filter DAG chạy GPU shaders, HarfBuzz text shaping. | Dùng Reverse Dependency Graph cho invalidation $O(k)$ ở Phase 3; áp dụng filter subregions và Secure Static Mode. |
| **Headless · `usvg`/`resvg`, `ThorVG`, `LunaSVG`, `Vello`** | `usvg` chuẩn hóa tài liệu trước khi `resvg` raster (`1.600+` visual tests là chuẩn vàng SVG tĩnh); `ThorVG` gọn nhẹ dùng chung Lottie+SVG; `Vello` dùng GPU compute. | Pipeline 2 pha chuẩn hóa kiểu `usvg`; lấy `resvg-test-suite` làm chuẩn kiểm chứng; trên Flutter tận dụng **Impeller + `FragmentProgram`** thay vì viết GPU backend riêng. |

---

## 3. Kiểm kê Khoảng trống Mã nguồn `FastVector` & Kế hoạch Nâng cấp

Điều tra trực tiếp mã nguồn `packages/fastvector` và `packages/fastvector_flutter` chỉ ra **12 khoảng trống cụ thể**:

| # | Mốc | File hiện tại | Vấn đề thực tế trong mã nguồn | Giải pháp triển khai |
|---|---|---|---|---|
| **G1** | **Phase 1 (P0)** | [vector_path.dart](../packages/fastvector/lib/src/geometry/vector_path.dart) | `DartVectorPath` lưu lệnh bằng `List<void Function(VectorPath, Affine2D)>` — mỗi đoạn cấp phát 1 closure Dart; không gửi trực tiếp qua Isolate/binary; thiếu `quadraticTo`, SVG endpoint `arcToSvg`, tight curve extrema `getBounds()`, `contains(Offset2D)`, và `VectorPathMetric.getTangentForOffset()`. | Refactor nội bộ `DartVectorPath` sang **Packed SoA TypedData** (`Uint8List verbs` + `Float64List coords`), giữ API sạch, bổ sung đầy đủ `quadraticTo`, `arcToSvg`, analytic `getBounds()`, `contains()`, và `getTangentForOffset()`. |
| **G2** | **Phase 1 (P0)** | [paint.dart](../packages/fastvector/lib/src/core/paint.dart), [flutter_canvas.dart](../packages/fastvector_flutter/lib/src/flutter_canvas.dart), [gradient_lut.dart](../packages/fastvector/lib/src/software/gradient_lut.dart) | `VectorGradient` thiếu `Affine2D? transform` (`gradientTransform` + `objectBoundingBox`) và `double focalRadius` (`fr`); `flutter_canvas.dart` chưa truyền `matrix4`/`focalRadius`. Đặc biệt, `gradient_lut.dart` chặn `supportsSpans` khi khoảng cách stop `< 255/1023`, khiến **ngay cả `logo.svg`** (5 stop, khoảng cuối `0.14`) rớt khỏi SIMD fast-path! | Thêm `transform` và `focalRadius` vào `VectorGradient`; nối `matrix4`/`focalRadius` vào `ui.Gradient.linear`/`radial`; nhân `gradientTransform.inverse` vào ma trận inverse trên CPU; sửa ngưỡng `supportsSpans` để gradient nhiều stop chạy được trên SIMD. |
| **G3** | **Phase 1 (P0)** | [path_geometry.dart](../packages/fastvector/lib/src/geometry/path_geometry.dart), [software_backend.dart](../packages/fastvector/lib/src/software/software_backend.dart) | `dashPolyPath` bỏ qua đoạn dài `0` nên `[0, 4]` với round/square cap mất chấm; thiếu nhân đôi dash lẻ & `pathLength`; `SoftwareVectorBackend` khởi tạo `StrokeScratch()` mặc định `nativeStroke = false` (chưa bật `fl_expand_stroke`); thiếu `drawRRect` với `rx ≠ ry` và `non-scaling-stroke`. | Bổ sung tùy chọn giữ zero-length dot contour trong `dashPolyPath` (tận dụng code vẽ dot sẵn có ở `expandStroke`); bật `StrokeScratch(workspace.nativeStroke)`; thêm hỗ trợ `rx ≠ ry` và `non-scaling-stroke`. |
| **G4** | **Phase 1 (P0)** | [vector_canvas.dart](../packages/fastvector/lib/src/backend/vector_canvas.dart), [software_backend.dart](../packages/fastvector/lib/src/software/software_backend.dart) | `clipPath` liên tiếp chỉ tính giao (intersection); SVG `<clipPath>` nhiều con cần **hợp (union)** các con (với `clip-rule` riêng) rồi mới giao clip cha. | Hỗ trợ hợp path/coverage cho `<clipPath>` nhiều con (fast-path khi chỉ có 1 con hoặc cùng `fillRule`). |
| **G5** | **Phase 1→2** | [vector_canvas.dart](../packages/fastvector/lib/src/backend/vector_canvas.dart), [compositing.dart](../packages/fastvector/lib/src/software/compositing.dart) | `MatteMode2D.luma` dùng BT.601 (`0.299/0.587/0.114` cho Lottie), lệch với SVG/CSS Masking BT.709 (`0.2126/0.7152/0.0722`). | Giữ `luma` cho FastLottie; thêm `MatteMode2D.svgLuminance` và `invertedSvgLuminance` (BT.709) trên cả CPU và Flutter. |
| **G6** | **Phase 1→2** | [paint.dart](../packages/fastvector/lib/src/core/paint.dart), [vector_pixels.dart](../packages/fastvector/lib/src/software/vector_pixels.dart) | `BlendMode2D` thiếu các toán tử Porter-Duff của `<feComposite>`: `clear`, `src`, `dst`, `dstOver`, **`srcOut`** (dùng ngay trong `logo.svg`!), `srcATop`, `dstATop`, và `arithmetic`. | Bổ sung đầy đủ Porter-Duff vào `BlendMode2D`, `flutter_canvas.dart` và `blendVectorPixel`. |
| **G7** | **Phase 2 (P1)** | [vector_pixels.dart](../packages/fastvector/lib/src/software/vector_pixels.dart) | Thiếu đồ thị Filter DAG (`in/in2/result`, filter regions, `linearRGB`); `blurSurface` là vòng lặp thuần Dart `Float64` chưa SIMD. | Bổ sung SIMD Gaussian blur C/Wasm, capability Filter DAG trên `VectorCanvas`, biên dịch filter phổ biến sang `ui.ImageFilter` + `ui.FragmentProgram` (GLSL trên Impeller/Skia), fallback bounded CPU cho filter phức tạp. |
| **G8** | **Phase 4A (Hoàn thành)** | [vector_canvas.dart](../packages/fastvector/lib/src/backend/vector_canvas.dart), [fastvector_image.c](../packages/fastvector/native/fastvector_image.c) | Thiếu `drawImageRect`, `VectorImage`, decoder và offscreen tile rendering cho `<image>` / `<pattern>`. | Đã triển khai `VectorImage`/`PixelVectorImage` (premultiplied BGRA8888 + lazy mipmaps), C11 SIMD `fastvector_image_spans_v2` + `stb_image`, `FlutterVectorImage`/`FlutterVectorImageCache` (bounded LRU + pin/unpin + deferred post-frame dispose), và `renderOffscreenImage` trên cả CPU & Flutter. |
| **G9** | **Phase 4A (Hoàn thành)** | [paint.dart](../packages/fastvector/lib/src/core/paint.dart) | `VectorPaint.shader` khóa cứng `VectorGradient?`, chưa hỗ trợ `<pattern>`. | Đã mở rộng thành `sealed class VectorShader` gồm `VectorGradient` và `VectorImageShader` (`clamp`/`repeat`/`mirror`/`decal` + `FilterQuality2D` + `Affine2D`). |
| **G10** | **Phase 2 (P2)** | Toàn bộ `fastvector` | Chưa có hạ tầng Text / Font / Shaping. | Pluggable `VectorTextShaper` (Flutter `ui.Paragraph` fast-path + pure-Dart TTF/OTF outline cho `<textPath>`/stroke/headless + build-time `textToOutline` giữ semantics). |
| **G11** | **Phase 1** | [recording_canvas.dart](../packages/fastvector/lib/src/backend/recording_canvas.dart) | `VectorCommandRecorder` lưu closure và dựng lại `ui.Path` khi replay khác factory. | `FastSvgScene` không dùng recorder làm scene gốc; cache `ui.Path` theo `DartVectorPath` + `FillRule2D` (`Expando`). |
| **G12** | **Phase 2** | [fastlottie_tile.c](../packages/fastvector/native/fastlottie_tile.c) | `NativeTileEngine` đã có static geometry registration + batching nhưng chưa nối cho SVG rasterizer. | Khai thác trực tiếp `SoftwareVectorWorkspace` / `NativeTileEngine` cho Worker Pool & Shared Icon Texture Atlas. |

---

## 4. Kiến trúc `FastSVG` & 3 Điểm chờ cho Phase 3

```mermaid
flowchart LR
    IN["SVG UTF-8 / .fsvg"] --> P1["1. Parser & Security Sandbox"]
    P1 --> P2["2. Defs/Use Indexer & Style Resolve"]
    P2 --> P3["3. SoA Scene Compiler"]
    P3 --> SC["Immutable FastSvgScene (Indexed Tables)"]
    SC --> DC["DrawContext (Phase 1: currentColor/tint · Phase 3: Overrides)"]
    DC --> B1["Flutter GPU (Vector / ImageShader / FragmentShader)"]
    DC --> B2["Worker Pool -> Raster Surface / Shared Icon Atlas"]
    DC --> B3["Dart Headless CPU (BGRA8888 / PNG)"]
```

### Bảo mật đầu vào không tin cậy (Secure Static Mode)
Từ chối mặc định DTD, entity tùy biến (chống XXE / Billion Laughs), `<script>`, event handler và tự động truy cập file/mạng từ bên trong SVG. Áp ngân sách tài nguyên có thể cấu hình (preset mặc định cho icon: 2 MiB nguồn, độ sâu 64, 50.000 node sau bung `<use>`, 200.000 segment, 16M pixel trung gian đồng thời). Hỗ trợ 2 chế độ chẩn đoán: `strict` (fail CI) và `tolerant` (vẽ phần hợp lệ + trả danh sách `SvgDiagnostic`).

### 3 điểm chờ chi phí gần bằng 0 giữ sẵn từ Phase 1
Để Phase 3 gắn đầy đủ **Runtime Styling** (CSS `<style>` + `var(--token)`, SF-Symbols Palette/Hierarchical, `FastSvgController` + Compiled Handles + Reverse Dependency Graph, `FastSvgStyle` isolate-safe, Interactive Hit-Testing) mà không phải viết lại lõi:
1. **Tách `FastSvgScene` bất biến khỏi `DrawContext`:** Đánh dấu paint `PaintSource.currentColor` thay vì nướng cứng màu tại lúc compile.
2. **Bảng chỉ mục phẳng (SoA integer indices):** `PackedVectorPath`, `Gradients`, `Clips`, `Nodes` tham chiếu nhau qua chỉ số nguyên (`geomId`, `gradientId`, `nodeId`) — vừa tối ưu chia sẻ `<use>`/cache `ui.Path`/`.fsvg`, vừa là handle trực tiếp cho Phase 3.
3. **Seam metadata tùy chọn (`MetadataLevel.none | idsOnly | full`):** Cho phép bỏ sạch metadata cho icon tĩnh 100%, hoặc giữ ánh xạ `id`/`class`/CSS var khi cần tùy biến.

### Chiến lược Hiển thị trên Flutter (`FastSvgRenderMode`)
- **`raster` *(mặc định)*:** Raster bằng `fastvector` CPU C11 SIMD (NEON/SSE2/Wasm) sang `ui.Image` trong LRU cache giới hạn VRAM theo kích thước vật lý × DPR. Loại bỏ hoàn toàn chi phí tessellation/pipeline GPU trên mỗi khung hình cho lưới icon dày đặc, filter/mask nặng và cuộn 120Hz.
- **`vector`:** Vẽ trực tiếp qua `FlutterVectorCanvas`, cache `ui.Path` theo geometry identity (`Expando`) và cache texture/tile `<image>`/`<pattern>` qua `FlutterVectorImageCache`. Tốt nhất cho zoom mượt, tương tác hit-test động hoặc hoạt ảnh đổi style liên tục. *(Đã loại bỏ `picture` mode vì trùng lặp giá trị giữa `raster` và `vector`.)*
- **Shared Icon Atlas & Build-time `.fsvg` v1 (`fastsvg_cli`, Phase 2B):** Đóng gói nhiều icon vào Shared Shelf Texture Atlas (`Canvas.drawAtlas`) và biên dịch trước `.fsvg` v1 căn chỉnh 4-byte nạp zero-copy `TypedData`.

---

## 5. Lộ trình Triển khai & Tiêu chí Kiểm chứng

| Giai đoạn | Hạng mục giao được | Điều kiện qua mốc (Acceptance Gates) |
|---|---|---|
| **Phase 1A · FastVector P0** *(Hoàn thành)* | `DartVectorPath` packed SoA (`getBounds`, `contains`, `quadraticTo`, `arcToSvg`, `getTangentForOffset`); `VectorGradient` (`transform`, `focalRadius`, sửa SIMD `supportsSpans`); SVG dasher dots + bật native stroke; `MatteMode2D.svgLuminance` (BT.709); đầy đủ Porter-Duff `BlendMode2D`. | **Đạt:** 86/86 `fastvector`, 23/23 `fastvector_flutter`, 130/130 `fastlottie_core` (0 hồi quy). |
| **Phase 1B · Corpus, Parser & Static Scene P0** *(Hoàn thành · PR 08–10)* | Runner so pixel + golden PNG (`rsvg-convert 2.61.4`); streaming XML/path parser không phụ thuộc ngoài + security sandbox + diagnostics; `FastSvgScene` bất biến (SoA + `DrawContext` `currentColor`/`tint`) vẽ trên cả CPU và Flutter; `packages/fastsvg_core` và `packages/fastsvg`. | **Đạt:** 20/20 mẫu P0 qua golden diff (`mean 0.03–0.45/255`), 20/20 khớp CPU↔Flutter, 0 lần dựng lại `ui.Path` qua 1.000 lần vẽ đổi `currentColor` và 3 kích thước. |
| **Phase 2A · Effects, P1 & Tối ưu SIMD/Flutter** *(Hoàn thành)* | `<mask>` (BT.709 `svgLuminance` & `alpha`), đồng bộ **Filter DAG** (cô lập `SourceGraphic`), `mix-blend-mode`/`isolation`, `<marker>`, `non-scaling-stroke`, `paint-order`, `shape-rendering`; ARM64 NEON 4-pixel exact Gaussian blur + native `nativeBlendRectAlpha` + nested layer pool; harness stress & real-world (387 SVG thực tế). | **Đạt:** **26/26 mẫu P0+P1 vượt golden diff (`rsvg-convert`) và khớp CPU↔Flutter** ([logo.svg](logo.svg) `mean = 0.07/255`, CPU **2.94 ms** / nhanh hơn `rsvg-convert` **16.38×** theo [fastsvg_opt1.json](../benchmark/results/fastsvg_opt1.json)); lưới 100 icon Flutter cached-picture replay (`fastsvg_cached_pic`) **`1.44 ms`** (vượt `flutter_svg_cached_pic` `1.47 ms` theo [fastsvg_realworld_opt2.json](../benchmark/results/fastsvg_realworld_opt2.json)); **266/266** cờ `country_flags` `mean < 1.0`. |
| **Phase 3 · CSS `<style>`, Runtime Styling & Hit-Testing** *(Hoàn thành)* | CSS `<style>` cascade (`.class`, `#id`, `tag`, `>`, descendant, `[attr]`, `:root`, `!important`, CDATA), `var(--token, fallback)` đổi O(1) lúc vẽ (fill/stroke/stop/flood), `FastSvgNodeOverride` theo `#id`/`.class`, `FastSvgPalette` (monochrome/hierarchical/palette kiểu SF Symbols), `FastSvgController` (repaint không rebuild widget), vector `hitTest`/`hitTestAll` + `onTapNode`. | **Đạt:** `stylesheet.svg` thực tế (65 KB, 44 CSS class) `mean = 0.305/255` (`0` diagnostic); 19/19 `fastsvg_core` + 4/4 `fastsvg` (0 rebuild parent widget & 0 rebuild `ui.Path` khi đổi token/override; hit-test đúng `evenOdd`, `clipPath`, stroke, `visible`). |
| **Phase 4A · Hạ tầng Ảnh, `<image>` & `<pattern>`** *(Hoàn thành)* | `VectorImage`/`PixelVectorImage` + mipmaps, `sealed class VectorShader` (`VectorGradient` + `VectorImageShader`), native C11 `fastvector_image_spans_v2` + `stb_image` (PNG/JPEG/GIF/BMP, ARM NEON RGBA→BGRA swizzle), `FlutterVectorImageCache` (bounded LRU + pin/unpin + deferred dispose), `renderOffscreenImage` seamless pattern tile; `<image>` (data URI raster + đệ quy `data:image/svg+xml`, `preserveAspectRatio`, `image-rendering`, `FastSvgImageResolver`, ngân sách `SvgLimits`); `<pattern>` (`patternUnits`, `patternContentUnits`, `viewBox`, `patternTransform`, `href` kế thừa + phát hiện chu trình, Figma Image Fill fast-path zero-copy, fill & stroke). | **Đạt:** **29/29 mẫu P0+P1+P2 vượt golden diff (`rsvg-convert 2.61.4`) và 29/29 khớp CPU↔Flutter** (`26_image`: `0.09`, `27_pattern`: `0.59`, `28_figma_fill`: `0.45`); `stress_patterns_and_images_512.svg` đạt `mean = 0.50/255` (CPU native **3.63 ms**, nhanh hơn `rsvg-convert` **12.1×** và Dart thuần **1.75×**). |
| **Phase 2B · `.fsvg` v1 & Shared Icon Atlas** *(Tạm hoãn)* | `.fsvg` v1 binary codec + CLI pre-compile (giữ nguyên token & `#id` cho runtime styling), Shared Icon Texture Atlas (`Canvas.drawAtlas`). | Decode `.fsvg` nhanh **5–10×** XML; cuộn 1.000 icon **p95 < 4 ms**; giảm 60–80% dung lượng asset. |
| **Phase 4B · `<text>`, `<tspan>` & `<textPath>`** *(Tạm hoãn)* | Pluggable `VectorTextShaper` (Flutter `ui.Paragraph` fast-path + pure-Dart TTF/OTF outline cho `<textPath>`/stroke/headless), tiếng Việt dấu tổ hợp, BiDi/RTL. | Vẽ đúng các sơ đồ trong [doc/assets](assets) đồng nhất giữa CPU và Flutter. |

---

## 6. Ma trận Tương thích Tính năng & Benchmark `<image>` / `<pattern>`

Đối chiếu trực tiếp với **`flutter_svg 2.6.0`** (`vector_graphics_compiler 1.3.9`) và chuẩn tham chiếu **`rsvg-convert 2.61.4`** (macOS arm64, Dart 3.15 AOT):

### 6.1 Ma trận Tương thích Tính năng

| Nhóm tính năng | Chi tiết | FastSVG (CPU SIMD + Flutter GPU) | `flutter_svg 2.6.0` | `rsvg-convert 2.61.4` |
|---|---|---|---|---|
| **Hình học & Path (P0)** | Toàn bộ `path` (`M/L/H/V/C/S/Q/T/A/Z`), `rect` (`rx ≠ ry`), `circle`, `ellipse`, `line`, `polygon`, `polyline`, `transform`, nested `<svg>`, `viewBox`, `preserveAspectRatio`, đơn vị vật lý/`%` | ✅ Trong phạm vi đã kiểm thử (`20/20` P0 golden) | ✅ Đầy đủ | ✅ Chuẩn tham chiếu |
| **Paint & Gradient (P0)** | Fill/stroke & opacity, fill/clip rule, cap/join/miter, `dasharray`/`dashoffset` (gồm chấm `0 N`), `linearGradient`/`radialGradient` (`gradientTransform`, `spreadMethod`, `userSpaceOnUse`/`objectBoundingBox`), `defs`/`g`/`symbol`/`use`, `clipPath` hợp nhiều con | ✅ Trong phạm vi đã kiểm thử | ✅ Đầy đủ | ✅ Chuẩn tham chiếu |
| **Mask, Blend & Marker (P1)** | `<mask>` (luminance BT.709 & alpha), `mix-blend-mode`/`isolation`, `<marker>` (`orient="auto-start-reverse"`), `vector-effect="non-scaling-stroke"`, `paint-order`, `shape-rendering` | ✅ Trong phạm vi đã kiểm thử (`6/6` P1 golden) | ⚠️ Chỉ `<mask>`/`blend-mode`; thiếu `<marker>`, `non-scaling-stroke`, `paint-order` | ✅ Chuẩn tham chiếu |
| **Filter DAG (P1)** | `feGaussianBlur`, `feDropShadow`, `feOffset`, `feFlood`, `feComposite` (over, in, out, atop, xor, lighter), `feMerge`, `feColorMatrix`, `feBlend`, `SourceGraphic`, `SourceAlpha`, filter region | ⚠️ Chưa có arithmetic, `feMorphology`, `feComponentTransfer`, `FillPaint`, `StrokePaint` và chuyển đổi `linearRGB` | ⚠️ Chỉ `feGaussianBlur`/`feOffset`/`feMerge` (nuốt `feFlood`/`feComposite` trên `logo.svg`) | ✅ Chuẩn tham chiếu |
| **`<image>` (P2)** | Data URI PNG/JPEG/GIF/BMP (+ WebP trên Flutter), **đệ quy `data:image/svg+xml`**, `preserveAspectRatio` (`meet`/`slice`/`none`), `image-rendering` (`pixelated`/auto), `FastSvgImageResolver` + `allowExternalImageRefs` (mặc định chặn), ngân sách `SvgLimits` | ✅ Trong phạm vi đã kiểm thử (`26_image`: `mean = 0.09`, CPU↔Flutter khớp) | ⚠️ PNG/JPEG/WebP/GIF/BMP; không hỗ trợ `data:image/svg+xml` lồng nhau | ✅ Chuẩn tham chiếu |
| **`<pattern>` (P2)** | `patternUnits`, `patternContentUnits`, `viewBox`, `preserveAspectRatio`, `patternTransform` (xoay/nghiêng seamless tile), `href` kế thừa + phát hiện chu trình, **Figma Image Fill fast-path zero-copy**, hỗ trợ cả `fill` & `stroke`, ảnh lồng trong pattern | ✅ Trong phạm vi đã kiểm thử (`27_pattern`: `0.59`, `28_figma`: `0.45`, CPU↔Flutter khớp) | ⚠️ Cơ bản (`mean = 26.95`, lệch 53.9% pixel trên `stress_patterns_and_images_512`) | ✅ Chuẩn tham chiếu |
| **CSS `<style>` & Runtime Styling (Phase 3)** | `<style>` selectors + specificity + combinators + `!important`, `var(--token, fallback)` đổi O(1) không re-parse, `FastSvgNodeOverride` (`#id`/`.class`), `FastSvgPalette` (SF-Symbols), `FastSvgController` 120fps, vector `hitTest`/`onTapNode` | ⚠️ Hỗ trợ tập con CSS tĩnh, xem chi tiết bên dưới | ❌ Không có `<style>` block, `var(--token)`, controller hay hit-test; đổi `currentColor` phải re-parse | ⚠️ CSS tĩnh (không có runtime controller/hit-test) |
| **Tài liệu `<text>` (P2)** | `<text>`, `<tspan>`, `<textPath>`, BiDi/RTL, font fallback | Tạm hoãn, bản hiện tại chỉ vẽ SVG không có text | ✅ Cơ bản (`<text>`/`<tspan>`) | ✅ Đầy đủ (Pango/HarfBuzz) |
| **Bảo mật & Nền tảng** | Secure Static Mode (chặn XXE/DTD/script/network), `SvgLimits` (bytes/nodes/segments/image pixels), `strict`/`tolerant` diagnostics, chạy **Dart Headless CLI/Server** (C11 SIMD / Wasm / Pure Dart) + Flutter (`raster` / `vector`) | ✅ Trong phạm vi đã kiểm thử (Dart & Flutter) | ⚠️ Chỉ Flutter; một số tính năng thiếu bị bỏ qua âm thầm; có `.vec` build-time & `.network`/`.file` widget | ✅ CLI/C-library |

#### Phạm vi SVG tĩnh sau Sprint 1 và 2

| Nhóm | Hỗ trợ | Giới hạn |
|---|---|---|
| CSS | Selector thuộc tính `^=`, `$=`, `*=`, `~=`, anh em `+`, `~`, `:first-child`, `:last-child`, `:nth-child(An+B)`, `:not()` | `:not()` nhận một selector đơn hoặc ghép như `rect.hidden`. Chưa xử lý `@media`. |
| Hình học | CSS cho `x`, `y`, `width`, `height`, `cx`, `cy`, `r`, `rx`, `ry`. Đơn vị `vw`, `vh`, `vmin`, `vmax` và `rem` | Tính theo viewport SVG gốc và cỡ chữ gốc khi biên dịch. Chưa có `calc()`. |
| Biến đổi | `transform-origin` với tọa độ, %, từ khóa và `transform-box` với `view-box`, `fill-box`, `stroke-box` | Hộp theo nội dung áp dụng cho shape, nhóm và ảnh đã biết kích thước. `stroke-box` ước lượng bằng nửa độ rộng nét mỗi phía. |
| Nét đứt | `pathLength` dương hiệu chỉnh `stroke-dasharray` và `stroke-dashoffset` cho cả vẽ và hit test | Chiều dài đường cong được xấp xỉ. Khoảng cách theo % vẫn tính theo viewport. |
| Marker | `orient` nhận thêm `grad`, `turn`. `context-fill` và `context-stroke` dùng màu của hình gắn marker, kể cả khi override lúc chạy | Đã kiểm thử màu đặc. Chưa kiểm chứng hệ tọa độ của gradient và pattern trong marker. |
| Điều kiện | `<switch>` lấy nhánh đầu tiên thỏa điều kiện. Truyền `SvgCompileOptions(systemLanguage: 'vi-VN')` để khớp `vi` hoặc `vi-VN` | Mặc định bỏ qua nhánh yêu cầu ngôn ngữ. Không công bố bộ `requiredFeatures` hay `requiredExtensions`. |
| Tương tác | `pointer-events="none"` có kế thừa, phần tử con có thể bật lại bằng `auto`. Hit test ảnh theo khung sau transform và clip | Không xét alpha từng pixel. Cần kích thước khai báo hoặc kích thước nội tại đã biết. `FastSvgHitResult.node` có kiểu `SvgNode`, cần kiểm tra `is SvgShapeNode` trước khi đọc thuộc tính riêng của shape. |
| Trợ năng | Flutter ghép `<title>` và `<desc>` trực tiếp dưới SVG gốc thành nhãn mặc định | `semanticsLabel` ghi đè và `excludeFromSemantics` tắt nhãn. Không vẽ chữ. |
| Chẩn đoán | Cảnh báo selector chưa hỗ trợ, giá trị sai của marker, transform, `pathLength`, một số giá trị `pointer-events`, `stroke-linejoin` và đầu vào filter | `strict` từ chối khi có diagnostic. Chưa phát hiện mọi thuộc tính SVG bị bỏ qua. |

[Kiểm thử core](../packages/fastsvg_core/test/static_compatibility_test.dart) và [kiểm thử Flutter](../packages/fastsvg/test/fastsvg_flutter_parity_test.dart) bổ sung cho 29 mẫu golden. Kết quả golden dùng ngưỡng sai số. Các cột so sánh thư viện khác giữ số liệu khảo sát trước Sprint 1 và 2.

### 6.2 Kết quả Benchmark `<image>` & `<pattern>` (Apple Silicon macOS arm64, Dart 3.15 AOT)

Đo bằng [bench_aot.dart](../benchmark/fastsvg/bench_aot.dart), [bench_realworld_aot.dart](../benchmark/fastsvg/bench_realworld_aot.dart) và đối chiếu trực tiếp `rsvg-convert 2.61.4` + `flutter_svg` + `jovial_svg`:

| Fixture / Stress case | Kích thước | Nguồn | Parse+Compile p50 | CPU SIMD Render p50 | Pure Dart Render p50 | Speedup SIMD | `rsvg-convert` p50 | Sai số pixel vs `rsvg-convert` (`mean / 255`) |
|---|---|---:|---:|---:|---:|---:|---:|---|
| `26_image_embed_and_aspect_p2` | 128×128 | PNG data URI + clip + nested SVG | **189 µs** | **77 µs** | 98 µs | 1.27× | — | **`0.09`** (PASS) |
| `27_pattern_vector_and_transform_p2` | 128×128 | Vector pattern + `href` + `rotate(30)` + stroke | **27 µs** | **119 µs** | 186 µs | 1.56× | — | **`0.59`** (PASS) |
| `28_pattern_figma_image_fill_p2` | 128×128 | Figma `objectBoundingBox` image fill + tiled img | **166 µs** | **73 µs** | 145 µs | **1.99×** | — | **`0.45`** (PASS) |
| `stress_patterns_and_images_512` | 512×512 | 85.2 KB (6 pattern, 5 Figma fill, 4 clip img, 4 SVG badge) | **2.57 ms** | **3.63 ms** | 6.35 ms | **1.75×** | 44.02 ms (**12.1×** chậm hơn) | **`0.50`** (`0` diagnostics) · `flutter_svg`: `26.95` (53.9% px lệch) · `jovial_svg`: `99.62` (92.4% px lệch) |

- **29/29** mẫu chuẩn (`20` P0 + `6` P1 + `3` P2) vượt golden pixel-diff với `rsvg-convert 2.61.4` và **29/29** khớp hoàn toàn CPU↔Flutter GPU (`fastsvg_flutter_parity_test.dart`).
- `stress_patterns_and_images_512.svg` đã được tích hợp vào cả 3 harness: AOT ([bench_realworld_aot.dart](../benchmark/fastsvg/bench_realworld_aot.dart)), Real-world + Flutter GPU ([run_realworld_harness.py](../benchmark/fastsvg/run_realworld_harness.py)), và On-screen stress app S4/S6/S7 ([prepare_onscreen_corpus.py](../benchmark/fastsvg/prepare_onscreen_corpus.py) — `stress: 6`).

### 6.3 Kết quả On-Screen AOT Release trên Thiết bị Thật (`S4`, `S6`, `S7`)

Chạy trực tiếp bản `--release` AOT bằng [run_macos_onscreen_bench.py](../benchmark/fastsvg/run_macos_onscreen_bench.py) và [run_android_onscreen_bench.py](../benchmark/fastsvg/run_android_onscreen_bench.py) (`fastsvg 0.1.0` vs `flutter_svg 2.6.0` / `.vec` vs `jovial_svg 1.1.29`; báo cáo đầy đủ tại [macOS Round 2](../benchmark/results/fastsvg_onscreen_macos_20261218_011132.md), [Android Round 2](../benchmark/results/fastsvg_onscreen_android_20261218_011255.md), và đối chiếu đối thủ [macOS](../benchmark/results/fastsvg_onscreen_macos_20261218_002507.md) / [Android](../benchmark/results/fastsvg_onscreen_android_20261218_002751.md)):

#### macOS — Apple M5 *(macOS 27.2.1, 120 Hz, budget `8.33 ms`, Impeller/Metal)*

| Kịch bản | `FastSVG (raster)` *(default)* | `FastSVG (vector)` *(Round 2)* | `flutter_svg (SVG)` | `flutter_svg (.vec)` | `jovial_svg (SI)` |
|---|---|---|---|---|---|
| **S4** *(6 stress SVGs)* | **120.9 FPS** · Tot **`0.70/0.96 ms`** · **`0.0%` jank** · CPU **`14.3%`** | **120.6 FPS** · Raster **`0.65/2.77 ms`** · Tot **`1.08/3.38 ms`** · **`0.3%` jank** · CPU **`23.8%`** | `116.6 FPS` · Raster `2.90/7.42 ms` · Tot `3.15/7.97 ms` · `4.4%` jank · CPU `55.3%` | `120.6 FPS` · Raster `2.88/7.28 ms` · Tot `3.20/7.61 ms` · `3.5%` jank · CPU `55.4%` | `119.8 FPS` · Tot `3.31/13.78 ms` · `10.4%` jank · CPU `53.2%` |
| **S7** *(`<pattern>` & `<image>`)* | **120.9 FPS** · Tot **`0.70/0.93 ms`** · **`0.0%` jank** · CPU **`11.4%`** | **120.9 FPS** · UI **`0.06/0.28 ms`** · Tot `2.90/4.19 ms` · `0.3%` jank | `120.9 FPS` · Tot `2.74/4.00 ms` · CPU `37.2%` *(thiếu 53.9% px)* | `120.9 FPS` · Tot `2.63/4.02 ms` · CPU `37.2%` *(thiếu 53.9% px)* | `121.0 FPS` · Tot `1.31/4.71 ms` · CPU `32.2%` *(thiếu 92.4% px)* |
| **S6** *(70 cold SVGs TTFF)* | `213.25 ms` · RSS `217.7 MB` | **`82.47 ms`** · RSS `210.1 MB` | `99.41 ms` · RSS `235.4 MB` | **`25.74 ms`** *(precompiled)* · `207.8 MB` | `158.07 ms` · RSS `239.3 MB` |

#### Android — Google Pixel 7a *(Android 17, arm64-v8a, 90 Hz, budget `11.11 ms`, Impeller/Vulkan)*

| Kịch bản | `FastSVG (raster)` *(default)* | `FastSVG (vector)` *(Round 2)* | `flutter_svg (SVG)` | `flutter_svg (.vec)` | `jovial_svg (SI)` |
|---|---|---|---|---|---|
| **S4** *(6 stress SVGs)* | **91.0 FPS** · Tot **`3.06/4.59 ms`** · **`0.2%` jank** · CPU **`62.9%`** · PSS **`301.7 MB`** | **88.8 FPS** · UI **`0.77/2.02 ms`** · Raster **`1.75/6.71 ms`** · Tot **`4.08/10.73 ms`** · **`4.3%` jank** · CPU **`86.8%`** · PSS **`315.3 MB`** | `64.4 FPS` · Raster `8.40/34.35 ms` · Tot `12.20/64.66 ms` · `24.8%` jank · PSS `580.9 MB` | `61.3 FPS` · Raster `8.78/38.51 ms` · Tot `13.04/69.74 ms` · `67.9%` jank · PSS `545.0 MB` | `55.6 FPS` · Tot `18.67/93.03 ms` · `85.9%` jank · PSS `594.1 MB` |
| **S7** *(`<pattern>` & `<image>`)* | **91.0 FPS** · Tot **`1.55/4.33 ms`** · **`0.0%` jank** · CPU **`42.2%`** · PSS **`208.2 MB`** | **91.0 FPS** · UI **`0.31/1.15 ms`** · Raster **`0.68/2.52 ms`** · Tot **`1.76/5.25 ms`** · **`0.0%` jank** · CPU **`48.4%`** · PSS **`213.6 MB`** | `91.0 FPS` · Raster `1.87/2.69 ms` · Tot `4.12/5.92 ms` · CPU `63.9%` *(thiếu 53.9% px)* | `91.0 FPS` · Raster `1.83/2.56 ms` · Tot `3.86/5.44 ms` · CPU `61.8%` *(thiếu 53.9% px)* | `86.5 FPS` · Tot `8.42/24.32 ms` · `21.4%` jank · PSS `666.8 MB` *(thiếu 92.4% px)* |
| **S6** *(70 cold SVGs TTFF)* | `642.50 ms` · PSS **`259.8 MB`** | **`230.14 ms`** · PSS **`302.5 MB`** | `331.13 ms` · PSS `377.6 MB` | `213.84 ms` *(precompiled)* · `345.1 MB` | `498.43 ms` · PSS `352.4 MB` |

- **Kiểm chứng ảnh chụp màn hình thật trên Pixel 7a (`S7`):** Cả `FastSVG (raster)` và `FastSVG (vector)` vẽ đầy đủ 100% chi tiết (blueprint dot-grid, sọc chéo 45°, hình thoi xoay 30°, toàn bộ Figma Image Fill card/avatar, dải tiled image-in-pattern + viền pattern stroke, `preserveAspectRatio="meet"` và 4 badge `data:image/svg+xml`), trong khi `flutter_svg` bỏ qua `patternTransform`, làm mất toàn bộ Figma Image Fill / tiled pattern / pattern stroke / `data:image/svg+xml` và kéo méo ảnh `meet`, còn `jovial_svg` bỏ toàn bộ `<pattern>` và `data:image/svg+xml`.
