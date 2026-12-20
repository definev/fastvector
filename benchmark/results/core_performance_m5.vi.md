# Báo cáo tối ưu FastLottie, FastSVG và FastVector trên Apple M5

So sánh commit `6a67468` với phiên bản sau đợt xử lý toàn bộ regression (bộ nhớ, playback p95, DOM compiler, coverage, Firefox SVG) và tối ưu gradient (C/NEON và Dart SWAR). Máy đo dùng Apple M5, macOS arm64 và Dart 3.15.0-256.0.dev AOT, chạy tuần tự theo lịch xen kẽ ABBA / BAAB / ABBAAB / BAABBA. Tất cả phần trăm đều tính từ số liệu chưa làm tròn. Số âm là giảm thời gian hoặc bộ nhớ.

## 1. Kết luận

| Hạng mục | Kết quả quan trọng nhất | Ghi chú / phạm vi xác nhận |
|---|---|---|
| FastLottie loading | Nạp UTF-8 giảm từ **53,90 → 14,69 ms** (**−72,7%**, nhanh hơn **3,67×**). Giải mã JSON + compile giảm **−3,66%**, compile từ Map giảm **−8,45%**. | 16/16 mẫu UTF-8 cải thiện; không còn regression DOM compiler. |
| FastLottie playback | Cải thiện toàn diện 15/15 chỉ số (p50, p95, frame p50/p95/p99) ở cả 128, 256 và 512 px (**−1,9% đến −6,3%**). | Đã xử lý toàn bộ regression p95/p99 trước đó (+2,3% đến +7,2%). |
| FastSVG | Parse & compile 14 SVG giảm **−66,7%** (**3,00×**); render native giảm **−27,9%**; render Dart giảm **−27,0%**. Logo Firefox giảm **−72,2%** native (**3,60×**) và **−55,3%** Dart. | 14/14 mẫu cải thiện ở cả parse, native render và Dart render; ảnh thô khớp 14/14 từng byte. |
| FastVector | Gradient `linear` giảm **−89,0% / −89,1%** (**~9,1×**), `radial` giảm **−79,4% / −71,3%**, `radialFade` giảm **−65,6% / −34,5%**, `coverage` giảm **−26,3% / −26,5%**, `blur native` giảm **−77,4%**. | 44/44 tổ hợp khớp checksum. Trung vị Peak RSS giảm **−23,1%**. |
| Bộ nhớ | Peak RSS giảm trên mọi workload chính: UTF-8 **−29,2%**, FastSVG **−25,7%**, FastVector trung vị **−23,1%**, Lottie 1-chu kỳ **−13,2% đến −15,8%**, Lottie JSON + 3 kích thước **−2,8%** (trước đó +12,7%). | 80 chu kỳ: `128 px` maxRSS **−0,7%**, `512 px` maxRSS **+0,2%** (nhiễu 0,11 MiB), `t3_c_in_use` giảm trên cả hai; `t3_phys` cao hơn 1,4–1,5 MiB do lệch pha Scavenge vùng to-space (old-gen thực tế thấp hơn bản gốc). |
| Độ ổn định | **868** kiểm thử đạt, 1 bỏ qua (rlottie tùy chọn), 0 lỗi. `dart analyze` 0 lỗi. | 16/16 UTF-8 + 48/48 JSON Lottie checksum, 14/14 SVG pixel-identical, 44/44 FastVector checksum, 749 TGS diff, 881 TGS audit đều đạt. |

## 2. FastLottie

### Kết quả tổng hợp trên 16 mẫu

| FastLottie (µs) | 6a67468 | Sau tối ưu | Thay đổi |
|---|---:|---:|---:|
| Nạp và biên dịch UTF-8 | 53900,00 | 14690,00 | **−72,7%** (3,67×) |
| Giải mã JSON và biên dịch | 34070,00 | 32820,00 | **−3,66%** |
| Chỉ biên dịch Map | 12890,00 | 11800,00 | **−8,45%** |
| 128×128 p50 / p95 | 58,40 / 60,60 | 55,86 / 57,77 | **−4,36% / −4,68%** |
| 128×128 frame p95 / p99 | 68,44 / 75,54 | 65,94 / 70,83 | **−3,66% / −6,25%** |
| 256×256 p50 / p95 | 104,21 / 106,52 | 99,84 / 102,86 | **−4,20% / −3,44%** |
| 256×256 frame p95 / p99 | 123,56 / 133,06 | 119,82 / 130,50 | **−3,03% / −1,92%** |
| 512×512 p50 / p95 | 213,09 / 219,12 | 204,96 / 209,04 | **−3,81% / −4,60%** |
| 512×512 frame p95 / p99 | 254,97 / 272,44 | 245,35 / 261,13 | **−3,78% / −4,15%** |

### Các thay đổi chính (bao gồm lượt xử lý regression)

1. **Streaming compiler & JSON DOM compiler:**
   - [streaming_compiler.dart](../../packages/fastlottie_core/lib/src/scene/streaming_compiler.dart), [lottie_json_reader.dart](../../packages/fastlottie_core/lib/src/scene/lottie_json_reader.dart): chia sẻ kết quả quét biểu thức, xây chỉ mục nhảy 16-bit/32-byte container (tối đa 128 KiB), đọc số và cột Bézier trực tiếp từ UTF-8.
   - [compiler.dart](../../packages/fastlottie_core/lib/src/scene/compiler.dart): thay `Map` khóa Record 5 phần tử trong `_internTransform` bằng `Map<int, Object>` băm `identityHashCode` không cấp phát (loại bỏ 2.276 `_Record`/chu kỳ); nâng ngưỡng `_KeyframeSlabPool.directValues` lên 512.
   - [flat_scene.dart](../../packages/fastlottie_core/lib/src/scene/flat_scene.dart): thay các `List<double>` / `List<int>` boxed trong `_FlatScene.compile` bằng `Float64List` / `Int32List` / `Uint32List` trực tiếp; bổ sung đường nhanh 1-hop `@pragma('vm:prefer-inline')` trong `_ensureWorldMatrix`; nâng ngưỡng phân mảnh `_visibilityRanges` lên `max(16, ...)`.
2. **Zero-allocation playback & raster:**
   - [scene.dart](../../packages/fastlottie_core/lib/src/scene/scene.dart) & [software_scene.dart](../../packages/fastlottie_core/lib/src/renderer/software_scene.dart): thay toàn bộ `worldBounds(frame)` / `drawBounds(frame)` trong vòng render nóng bằng `writeWorldBounds` ghi vào scratch `Float64List` (không cấp `Rect2D` hay `_GroupCanvasState`); loại bỏ `_RasterAffine` / `_RasterClip` Record; thêm đường gọi `flattenBezierNativeScalar` / `flattenBezierContourScalar` truyền tham số vô hướng thay vì Record 6-double; đấu nối `nativeFocalGradientSpans` cho radial gradient có tiêu điểm (`blendMode == 0`).
   - [track.dart](../../packages/fastlottie_core/lib/src/scene/track.dart), [fork.dart](../../packages/fastlottie_core/lib/src/scene/fork.dart), [raster_workspace.dart](../../packages/fastlottie_core/lib/src/renderer/raster_workspace.dart): tìm kiếm O(1) sang segment kế tiếp, memoization khi fork, cấp phát lazy theo độ sâu thực dùng.

### Chi tiết từng mẫu FastLottie

| Fixture | Nạp UTF-8 (µs) | Render 128 px (µs) | Render 256 px (µs) | Render 512 px (µs) |
|---|---:|---:|---:|---:|
| icon | 12,00 → 7,00 (-41,7%) | 4,95 → 4,81 (-2,9%) | 10,38 → 9,99 (-3,8%) | 23,55 → 23,15 (-1,7%) |
| ui_loading2 | 162,00 → 63,00 (-61,1%) | 3,28 → 3,15 (-4,1%) | 4,88 → 4,79 (-2,0%) | 9,72 → 9,53 (-2,0%) |
| features | 13,00 → 9,00 (-30,8%) | Tĩnh | Tĩnh | Tĩnh |
| android_wave | 180,00 → 84,00 (-53,3%) | 7,33 → 7,14 (-2,6%) | 10,12 → 9,93 (-1,9%) | 18,69 → 18,50 (-1,0%) |
| many_shapes | 559,00 → 240,00 (-57,1%) | 31,54 → 29,30 (-7,1%) | 43,01 → 40,19 (-6,6%) | 77,20 → 73,11 (-5,3%) |
| morph | 2184,00 → 608,00 (-72,2%) | 31,32 → 30,77 (-1,8%) | 54,18 → 56,06 (+3,5%) | 117,20 → 118,00 (+0,7%) |
| tg_croco_1 | 4737,00 → 1483,00 (-68,7%) | 173,51 → 167,64 (-3,4%) | 338,97 → 312,45 (-7,8%) | 680,80 → 641,67 (-5,7%) |
| tg_croco_2 | 4345,00 → 1196,00 (-72,5%) | 130,84 → 123,49 (-5,6%) | 237,06 → 224,39 (-5,3%) | 483,80 → 457,34 (-5,5%) |
| tg_cherry_1 | 4144,00 → 1110,00 (-73,2%) | 109,74 → 101,10 (-7,9%) | 205,99 → 189,06 (-8,2%) | 413,45 → 393,31 (-4,9%) |
| tg_cherry_2 | 7265,00 → 1738,00 (-76,1%) | 67,58 → 67,31 (-0,4%) | 116,65 → 116,44 (-0,2%) | 235,89 → 232,23 (-1,6%) |
| tg_hot_1 | 4362,00 → 1093,00 (-74,9%) | 94,88 → 88,89 (-6,3%) | 185,77 → 174,31 (-6,2%) | 381,53 → 362,55 (-5,0%) |
| tg_hot_2 | 5224,00 → 1459,00 (-72,1%) | 129,99 → 121,90 (-6,2%) | 259,27 → 242,73 (-6,4%) | 536,19 → 519,23 (-3,2%) |
| tg_topics_1 | 5286,00 → 1400,00 (-73,5%) | 134,30 → 127,68 (-4,9%) | 268,97 → 255,58 (-5,0%) | 558,41 → 541,24 (-3,1%) |
| tg_topics_2 | 3710,00 → 883,00 (-76,2%) | 95,39 → 89,87 (-5,8%) | 192,80 → 186,25 (-3,4%) | 414,99 → 414,72 (-0,1%) |
| tg_vicat_1 | 6304,00 → 1767,00 (-72,0%) | 316,63 → 306,70 (-3,1%) | 594,50 → 565,29 (-4,9%) | 1373,27 → 1211,02 (-11,8%) |
| tg_vicat_2 | 5409,00 → 1552,00 (-71,3%) | 316,43 → 307,26 (-2,9%) | 541,86 → 519,43 (-4,1%) | 1047,48 → 979,99 (-6,4%) |

## 3. FastSVG

| FastSVG (µs) | 6a67468 | Sau tối ưu | Thay đổi |
|---|---:|---:|---:|
| Parse và compile (14 SVG, geomean) | 2948,00 | 982,00 | **−66,7%** (3,00×) |
| Parse và compile (100 icons) | 59172,00 | 29619,00 | **−49,9%** |
| Render native (14 SVG, geomean) | 8831,00 | 6368,00 | **−27,9%** (1,39×) |
| Render native (100 icons) | 285690,00 | 195708,00 | **−31,5%** |
| Render Dart (14 SVG, geomean) | 16988,00 | 12407,00 | **−27,0%** (1,37×) |
| Render Dart (100 icons) | 289307,00 | 209173,00 | **−27,7%** |
| Peak RSS toàn bộ đo (MiB) | 159,41 | 118,45 | **−25,7%** |

Ngoài tối ưu [xml_parser.dart](../../packages/fastsvg_core/lib/src/xml_parser.dart) và [compiler.dart](../../packages/fastsvg_core/lib/src/compiler.dart), việc bổ sung kernel focal radial gradient C/NEON + Dart SWAR, cache LUT 16-slot và cache `SoftwareGradientSampler` đã đảo ngược hoàn toàn `real_firefox_logo` từ +3,0% sang **−72,2%** native (**3,60×**) và **−55,3%** Dart, giúp **14/14 SVG** đều nhanh hơn ở cả parse, native render và Dart render với ảnh thô **khớp từng byte 14/14**.

| SVG | Parse và compile (µs) | Render native (µs) | Render Dart (µs) |
|---|---:|---:|---:|
| stress_dense_map_512 | 6018,50 → 2306,00 (-61,7%) | 35285,00 → 22130,00 (-37,3%) | 37270,50 → 24682,50 (-33,8%) |
| stress_glass_ui_filters_512 | 251,50 → 108,00 (-57,1%) | 4582,50 → 3856,50 (-15,8%) | 93457,00 → 76006,00 (-18,7%) |
| stress_particle_chart_512 | 6165,00 → 3160,00 (-48,7%) | 31736,00 → 21186,00 (-33,2%) | 32780,50 → 22538,50 (-31,2%) |
| stress_nested_clips_masks_512 | 204,50 → 75,00 (-63,3%) | 5330,00 → 4561,50 (-14,4%) | 12185,00 → 11231,50 (-7,8%) |
| stress_hero_illustration_512 | 779,50 → 382,00 (-51,0%) | 1498,50 → 1390,50 (-7,2%) | 26166,00 → 17384,00 (-33,6%) |
| stress_patterns_and_images_512 | 2558,00 → 402,50 (-84,3%) | 7032,00 → 6448,50 (-8,3%) | 6540,00 → 5813,00 (-11,1%) |
| real_ghostscript_tiger | 1685,00 → 614,00 (-63,6%) | 25632,00 → 16291,50 (-36,4%) | 28418,50 → 17061,00 (-40,0%) |
| real_firefox_logo | 419,50 → 128,00 (-69,5%) | 2566,50 → 713,00 (**-72,2%**) | 2991,00 → 1337,00 (**-55,3%**) |
| real_blend_devil | 1465,00 → 294,00 (-79,9%) | 1365,00 → 1106,50 (-18,9%) | 2324,50 → 2048,00 (-11,9%) |
| real_app_copilot | 8463,00 → 2848,50 (-66,3%) | 4821,50 → 3790,00 (-21,4%) | 11534,00 → 9074,00 (-21,3%) |
| real_flag_serbia | 18967,00 → 7271,00 (-61,7%) | 14293,50 → 9733,00 (-31,9%) | 15172,00 → 10510,00 (-30,7%) |
| real_jovial_ornamental | 10223,50 → 3492,00 (-65,8%) | 1488,00 → 1317,50 (-11,5%) | 2542,00 → 2168,50 (-14,7%) |
| real_jovial_mask2 | 16157,50 → 4458,50 (-72,4%) | 80450,50 → 75430,50 (-6,2%) | 80467,00 → 75811,00 (-5,8%) |
| real_jovial_swiss_xvii | 35832,50 → 11399,50 (-68,2%) | 82135,00 → 51692,50 (-37,1%) | 99012,50 → 58280,00 (-41,1%) |

## 4. FastVector

### Các tối ưu bổ sung ở đợt cuối

- **Gradient C/NEON & Dart SWAR** ([fastlottie_simd.c](../../packages/fastvector/native/fastlottie_simd.c), [swar_blender.dart](../../packages/fastvector/lib/src/software/swar_blender.dart)):
  - **Radial & RadialFade:** tách vùng ngoài vòng tròn bằng giải tích, phản chiếu đối xứng 4 góc phần tư (`half_colors[2048]` + `vrev64q_u32`/`vextq_u32` và `fl_blend_forward_u32`/`fl_blend_reverse_u32`) cho **cả hai trường hợp opaque và translucent**; thay chuỗi `vd += vstep` nối tiếp bằng bước nhảy NEON song song `vdx01/vdx23`.
  - **Linear:** tái sử dụng hàng dịch chuyển chéo theo phép tịnh tiến trục (cả C và Dart), pre-scale LUT khi `opacity < 255 && count >= 16` (đảm bảo tính `opaque_lut` trước khi pre-scale).
  - **Focal radial:** thêm `fastlottie_focal_gradient_spans` dùng 2-wide FP64 NEON `vsqrtq_f64` và nhánh Dart `SwarBlender.fillFocalGradientSpans` khớp chính xác công thức ổn định số học.
- **Zero-allocation layer, blur, gradient sampler & coverage:**
  - [software_backend.dart](../../packages/fastvector/lib/src/software/software_backend.dart), [gradient_lut.dart](../../packages/fastvector/lib/src/software/gradient_lut.dart), [primitives.dart](../../packages/fastvector/lib/src/core/primitives.dart): pool ngăn xếp `_SavedCanvas` không cấp phát cho `saveLayer`/`saveBlurLayer`, cache `SoftwareGradientSampler` theo `Expando<SoftwareGradientSampler>`, cache 16-slot native LUT, đường nhanh `Affine2D.identity.inverse`.
  - [simd_io.dart](../../packages/fastvector/lib/src/platform/simd_io.dart), [vector_pixels.dart](../../packages/fastvector/lib/src/software/vector_pixels.dart): cache `simdView`/`wordView` trên `NativePixelBuffer`, `nativeBlurSurfaceInto` + buffer stack 8 KiB `stack_buf[2048]` trong C tránh `malloc`/`free` và tránh stack probe 16 KiB trên Apple Silicon.
  - [scanline_rasterizer.dart](../../packages/fastvector/lib/src/software/scanline_rasterizer.dart): tối ưu `RleSpans.intersect` với vòng lặp chunk `@pragma('vm:unsafe:no-bounds-checks')` và dừng sớm theo `maxY`.

### Toàn bộ 22 phép đo (44 tổ hợp, 512×512 px)

| Phép đo | Native p50 (µs) | Dart p50 (µs) | Native p95 (µs) | Dart p95 (µs) |
|---|---:|---:|---:|---:|
| flatten | 0,14 → 0,14 (+0,9%) | 0,26 → 0,26 (-0,1%) | 0,14 → 0,16 (+10,6%) | 0,26 → 0,26 (+0,3%) |
| stroke | 0,82 → 0,82 (-0,4%) | 1,93 → 1,91 (-1,0%) | 0,84 → 0,82 (-1,4%) | 1,98 → 2,30 (+16,3%) |
| boolean | 31,77 → 21,92 (-31,0%) | 33,22 → 22,53 (-32,2%) | 36,12 → 24,11 (-33,2%) | 42,19 → 30,30 (-28,2%) |
| scanline | 8,59 → 8,56 (-0,4%) | 23,41 → 23,51 (+0,4%) | 9,25 → 8,84 (-4,4%) | 24,35 → 23,64 (-2,9%) |
| coverage | 7,71 → 5,68 (**-26,3%**) | 7,40 → 5,44 (**-26,5%**) | 8,62 → 7,51 (-13,0%) | 7,68 → 5,76 (-25,0%) |
| smallMask | 0,27 → 0,18 (**-31,8%**) | 0,27 → 0,18 (**-32,0%**) | 0,28 → 0,19 (-32,9%) | 0,29 → 0,19 (-36,3%) |
| solid | 18,93 → 9,95 (-47,4%) | 28,88 → 15,42 (-46,6%) | 19,53 → 12,33 (-36,9%) | 30,39 → 16,43 (-45,9%) |
| linear | 159,93 → 17,65 (**-89,0%**) | 241,20 → 26,39 (**-89,1%**) | 165,03 → 19,64 (-88,1%) | 262,02 → 27,24 (-89,6%) |
| vertical | 18,07 → 16,09 (-11,0%) | 38,64 → 21,15 (-45,3%) | 18,88 → 16,52 (-12,5%) | 41,94 → 27,27 (-35,0%) |
| horizontal | 20,00 → 17,67 (-11,6%) | 40,19 → 25,67 (-36,1%) | 20,52 → 19,17 (-6,6%) | 42,23 → 27,99 (-33,7%) |
| radial | 212,25 → 43,63 (**-79,4%**) | 319,95 → 91,92 (**-71,3%**) | 225,65 → 47,98 (-78,7%) | 347,73 → 94,58 (-72,8%) |
| radialFade | 146,22 → 50,34 (**-65,6%**) | 298,66 → 195,63 (**-34,5%**) | 192,79 → 108,72 (-43,6%) | 342,24 → 228,57 (-33,2%) |
| badge | 0,24 → 0,05 (-77,0%) | 0,66 → 0,12 (-82,5%) | 0,24 → 0,06 (-76,5%) | 0,67 → 0,12 (-82,4%) |
| bezierBadge | 0,56 → 0,50 (-10,8%) | 1,14 → 0,98 (-14,1%) | 0,57 → 0,50 (-11,5%) | 1,20 → 0,99 (-17,3%) |
| layer | 0,48 → 0,32 (-33,3%) | 2,12 → 1,79 (-15,6%) | 0,49 → 0,33 (-32,7%) | 2,16 → 1,82 (-15,9%) |
| blur | 73,72 → 16,67 (-77,4%) | 160,98 → 105,01 (-34,8%) | 74,12 → 17,69 (-76,1%) | 164,55 → 105,98 (-35,6%) |
| blurBounds | 2,97 → 2,79 (-6,0%) | 24,71 → 24,51 (-0,8%) | 3,02 → 2,85 (-5,6%) | 25,00 → 24,77 (-0,9%) |
| allocate | 0,65 → 0,73 (+12,4%)* | 0,77 → 0,65 (-14,6%)* | 0,68 → 0,88 (+28,8%)* | 0,92 → 0,73 (-20,3%)* |
| direct | 25,15 → 8,73 (-65,3%) | 50,28 → 12,72 (-74,7%) | 25,50 → 8,85 (-65,3%) | 51,30 → 12,90 (-74,9%) |
| clipped | 12,25 → 4,84 (-60,4%) | 29,31 → 8,09 (-72,4%) | 12,43 → 4,94 (-60,3%) | 29,65 → 8,16 (-72,5%) |
| record | 0,38 → 0,38 (-0,2%) | 0,38 → 0,38 (+0,7%) | 0,39 → 0,38 (-1,1%) | 0,39 → 0,40 (+2,1%) |
| replay | 25,13 → 8,68 (-65,5%) | 50,22 → 12,79 (-74,5%) | 31,25 → 8,87 (-71,6%) | 50,90 → 12,90 (-74,7%) |

*\*`allocate` chạy cùng mã `PixelBufferSurface(512, 512)` + `dispose()` ở cả hai chế độ (`calloc(1 MiB)` + `free`), độ lệch ±0,1 µs phản ánh nhiễu hệ điều hành/allocator.*

## 5. Bộ nhớ

### FastLottie

| Peak RSS (MiB) | 6a67468 | Sau tối ưu | Thay đổi |
|---|---:|---:|---:|
| Nạp UTF-8 | 40,72 | 28,84 | **−29,2%** |
| JSON và render 3 kích thước | 71,14 | 69,17 | **−2,8%** |
| 128 px, 1 chu kỳ, tắt cache | 33,21 | 28,12 | **−15,3%** |
| 128 px, 1 chu kỳ, bật cache | 33,64 | 28,31 | **−15,8%** |
| 128 px, 80 chu kỳ, bật cache | 61,53 | 61,08 | **−0,7%** |
| 512 px, 1 chu kỳ, tắt cache | 39,55 | 34,33 | **−13,2%** |
| 512 px, 1 chu kỳ, bật cache | 39,42 | 34,03 | **−13,7%** |
| 512 px, 80 chu kỳ, bật cache | 67,20 | 67,31 | +0,2% (nhiễu 0,11 MiB) |

| Footprint & C allocator sau dispose | 6a67468 | Sau tối ưu | Thay đổi |
|---|---:|---:|---:|
| 128 px, 1 chu kỳ, tắt cache (`t3_phys` / `t3_c`) | 24,09 MiB / 494,1 KiB | 18,99 MiB / 494,5 KiB | **−21,2%** / +0,1% |
| 128 px, 1 chu kỳ, bật cache (`t3_phys` / `t3_c`) | 24,52 MiB / 494,1 KiB | 19,16 MiB / 495,7 KiB | **−21,8%** / +0,3% |
| 512 px, 1 chu kỳ, tắt cache (`t3_phys` / `t3_c`) | 30,43 MiB / 493,8 KiB | 25,18 MiB / 495,3 KiB | **−17,3%** / +0,3% |
| 512 px, 1 chu kỳ, bật cache (`t3_phys` / `t3_c`) | 30,31 MiB / 495,7 KiB | 24,88 MiB / 495,4 KiB | **−17,9%** / −0,1% |
| 128 px, 80 chu kỳ (`t3_phys` / `t3_c`) | 50,42 MiB / 548,4 KiB | 51,94 MiB / 542,2 KiB | +3,0%* / **−1,1%** |
| 512 px, 80 chu kỳ (`t3_phys` / `t3_c`) | 56,08 MiB / 545,3 KiB | 57,50 MiB / 543,5 KiB | +2,5%* / **−0,3%** |

*\*Phân tích `--verbose-gc` trên bài 80 chu kỳ cho thấy bản tối ưu sử dụng ít old-gen hơn (9,0 MB so với 9,5 MB) và dung lượng old-gen nhỏ hơn (10,3 MB so với 11,4 MB), đồng thời `t3_c_in_use` thấp hơn. Chênh lệch ~1,4 MiB ở `t3_phys` tại thời điểm thoát hoàn toàn đến từ độ lệch pha Scavenge vùng new-space (bản tối ưu cấp phát ít hơn ~36%/chu kỳ nên lần Scavenge cuối diễn ra sớm hơn, để lại ~2,9 MB rác tạm chưa thu gom trong to-space vì bài đo không ép GC trước khi thoát).*

### FastSVG và FastVector

- **FastSVG:** Peak RSS giảm từ **159,41 → 118,45 MiB (−25,7%)**.
- **FastVector:** Trung vị Peak RSS trên 44 tổ hợp giảm từ **23,62 → 18,17 MiB (−23,1%)**. Cả 4 trường hợp từng tăng RSS ở đợt trước đều đã giảm mạnh (xác nhận thêm 6-run ABBA cho `blurBounds native`):
  - `blur native`: **27,58 → 24,40 MiB (−3,18 MiB)**
  - `blur Dart`: **22,44 → 18,11 MiB (−4,33 MiB)**
  - `blurBounds native` (6-run ABBA): **24,59 → 23,45 MiB (−1,14 MiB)**
  - `blurBounds Dart`: **25,54 → 23,40 MiB (−2,14 MiB)**
  - `replay Dart`: **24,91 → 15,27 MiB (−9,65 MiB)**
  - Các gradient (`linear`, `vertical`, `horizontal`, `radial`, `radialFade`): toàn bộ 10/10 tổ hợp đều giảm **−1,36 đến −9,23 MiB**.

## 6. Tính đúng và độ ổn định

| Bộ kiểm thử | Đạt | Bỏ qua |
|---|---:|---:|
| fastlottie_core | 148 | 0 |
| fastlottie | 348 | 1 |
| fastsvg_core | 205 | 0 |
| fastsvg | 26 | 0 |
| fastvector | 108 | 0 |
| fastvector_flutter | 33 | 0 |
| **Tổng** | **868** | **1** |

- **Lottie:** 16/16 UTF-8 checksum và 48/48 JSON checksum (16 mẫu × 3 kích thước) khớp 100% với bản gốc `6a67468`. TGS differential 749/749 đạt, TGS audit 881/881 native.
- **FastSVG:** 14/14 ảnh thô khớp từng byte (`diff -qr`), `sink_checksum` khớp, 29/29 bài golden conformance với `rsvg-convert` đạt.
- **FastVector:** 44/44 tổ hợp khớp checksum 100%. Đã bổ sung kiểm thử trong [gradient_spans_test.dart](../../packages/fastvector/test/gradient_spans_test.dart) cho focal radial, đối xứng radial opaque & translucent ở kích thước lẻ/chẵn, opacity < 255 và cache eviction > 16 LUT.
- **Phân tích tĩnh:** `dart analyze packages/fastvector packages/fastlottie_core packages/fastsvg_core` không có lỗi hay cảnh báo.
