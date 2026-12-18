# Audit đề xuất kiến trúc FastSVG

17/12/2026 · Đối chiếu FastVector tại `bce2ec4`. Các số dòng dưới đây trỏ
tới bản kế hoạch đính kèm 368 dòng, SHA-256
`1f8ffd9571354de2aa1a8a540ae4c3138f6d7e08299127d00ec01b102209218f`.
Đây là bản phản biện riêng, chưa thay đổi [kế hoạch trong repo](fastsvg.md).

**Khuyến nghị duyệt PR 08 và prototype PR 09–10. Chưa chốt v1.0 trong sáu tháng.**
Giữ ranh giới Dart/Flutter, scene bất biến, instance riêng, chỉ mục tham chiếu
ngược, handle biên dịch trước và chẩn đoán strict/tolerant. Rủi ro lớn nhất là
đóng cứng API và cam kết hiệu năng trước khi kiểm chứng cách giải style, cache
và tài nguyên phụ thuộc nền tảng.

## Các điểm cần sửa trước khi cố định kiến trúc

### 1. Thiếu bước bố trí theo viewport và trạng thái của từng lần dùng

**Dòng 96–108, 119–131, 147–149, 272–278.** Đồ thị hiện đi từ scene tới
instance rồi thẳng tới backend. Cần định nghĩa bước tính giá trị cụ thể theo
viewport, đơn vị font, CSS đã phân giải và transform. Ví dụ `<svg width="100%"
height="100%"><rect width="50%" height="100%"/></svg>` không có viewBox.
Một scene vẽ lần lượt vào khung rộng 100 và 300 phải cho rect rộng 50 và 150.
Một biến CSS dùng cho cả stroke-width và font-size có thể đổi bounds và bố trí.

- Scene giữ biểu thức chưa thể rút gọn và liên kết tài nguyên. Instance giữ override. Bản dùng để vẽ giữ kích thước, ma trận, ba loại bounds (geometry, stroke, effects) và dữ liệu hit-test cùng revision. Xem [SVG 2 về hệ tọa độ](https://www.w3.org/TR/SVG2/coords.html).
- Dùng khóa phân biệt scene, đường dẫn instance qua các use lồng nhau, node nguồn và thuộc tính. Nếu hai use cùng tham chiếu một gradient, chỉnh stop ở định nghĩa phải cập nhật cả hai. Chỉnh riêng một use chỉ đổi nhánh đó. Theo dõi cả tác động gián tiếp qua href, clip, mask, pattern và nhóm cha đã cache.
- Cache picture/raster phải nhận diện tài nguyên thực tế đã resolve, kể cả font, ảnh và tùy chọn compile khi có ảnh hưởng. Hai controller có revision 1 nhưng khác màu không được dùng nhầm ảnh. Mỗi kết quả worker cần khóa và thế hệ yêu cầu để bỏ kết quả cũ sau khi đổi theme.
- Chỉ cam kết không dựng lại path gốc với thay đổi thuần màu sau warm-up. Thay transform có thể làm đổi nét không scale, dash, độ mịn khi flatten và hit-test. Chi phí duyệt cạnh, tính style, ghi lại picture và raster cần đo riêng.

**Test chặn** gồm hai kích thước, hai controller và hai use lồng nhau. Đổi một stop cục bộ rồi toàn cục, reset, trả kết quả worker sai thứ tự. Sau mỗi thao tác so với một lần vẽ mới từ đầu và kiểm tra node nhận hit.

### 2. Thứ tự CSS, theme và reset đang mâu thuẫn

**Dòng 120–122, 165–197, 260–268.** Mục 4 có `!important`, mục 5 bỏ mất.
Mục 5.1 đặt màu ở gốc, mục 5.5 lại xếp theme trên inline style. Hãy tách
giá trị mặc định ở gốc, [cascade của tài liệu](https://www.w3.org/TR/SVG2/styling.html)
và override bắt buộc của ứng dụng.

- Với theme xanh và `<g color="red"><path fill="currentColor" …/></g>`, path vẫn đỏ. Nếu muốn ép màu toàn ảnh đã có tint. Xác định rõ khi nào ứng dụng được ép giá trị thắng cả `!important`.
- Biến CSS cần scope theo phần tử, chu trình, chuỗi fallback, kiểu giá trị sau thay thế và giới hạn lượng token mở rộng. Một bảng tên biến toàn scene chỉ giúp tra cứu. Xem [CSS Variables](https://www.w3.org/TR/css-variables-1/).
- Đề xuất `resetNode` gỡ override cục bộ để lộ rule chung còn hiệu lực, `reset` gỡ mọi override instance. Test rule theo class, ID và use cùng trỏ một node, kể cả khi đổi thứ tự ghi. Nếu giữ nghĩa reset về tài liệu gốc, cần quy định cơ chế loại trừ rule chung.
- `MetadataLevel.none` cần công bố tính năng còn dùng được. Từ chối sớm selector, palette hay hit theo ID đã bị strip. Ghi rõ `byColor` so với màu nguồn hay giá trị hiện tại. Tối ưu không được làm mất node vô danh mà selector theo tag hoặc hit-test vẫn có thể chọn.

### 3. Hai phép tối ưu có thể làm sai pixel

**G2, G4 và dòng 306.** Có thể thêm transform gradient ngay khi có test.
Tách nó khỏi thay đổi ngưỡng SIMD và việc bổ sung `fr` vốn thuộc P2.

| Phép thử cục bộ trên Dart VM | Kết quả | Hành động |
|---|---|---|
| Ghép hai rect x=[0,6) và [3,9), cao 1, vào một path evenOdd để clip | Alpha 9 pixel là `255 255 255 0 0 0 255 255 255` ở cả hai cấu hình preferNative. Hợp hai clip con phải phủ cả 9 pixel. | Cùng fill-rule chưa đủ để nối path. Clip riêng từng con theo rule của nó, hợp silhouette rồi giao clip cha. Test thêm nonzero ngược chiều và clip con lồng. |
| Gradient đen → trắng dài 8.192 px, stops [0, 0.50045, 0.50045, 1], màu đen, đen, trắng, trắng | Pixel trắng đầu tiên ở x=4096 với cả hai cấu hình preferNative. Tính theo tâm pixel là 4100, librsvg 2.61.4 cho 4099. | Giữ tọa độ stop thật để giải đoạn gián đoạn. Dùng phép thử giải tích và ghi sai số riêng từng renderer. |

[CSS Masking quy định hợp silhouette](https://www.w3.org/TR/css-masking-1/#ClipPathElement).
Thử [combine hiện có](../packages/fastvector/lib/src/geometry/vector_path.dart#L19)
trước khi thêm API, lưu ý flatten, giới hạn hình học và sai số theo zoom.
Phép thử trên mô phỏng cách nối sai, chưa chứng minh lỗi trong hàm combine.

[Ngưỡng 255/1023](../packages/fastvector/lib/src/software/gradient_lut.dart#L60)
có chủ đích hạn chế sai khác giữa hai ô bảng tra cứu khi tính tăng dần.
Gradient 5 stop cách đều 0,25 vẫn đủ điều kiện về khoảng cách. Gradient
blue-ribbon thực sự rớt điều kiện đó. [Nhánh scalar](../packages/fastvector/lib/src/software/gradient_lut.dart#L141)
vẫn làm tròn vị trí vào 1.024 ô. Bật preferNative trong phép thử này vẫn đi
nhánh scalar, nên kết quả chưa đo SIMD. Tách test [stop trùng](https://www.w3.org/TR/SVG2/pservers.html#StopElement),
stop sát nhau và gradient trơn nhiều stop. Không gỡ ngưỡng trước khi có đối chiếu.

### 4. Filter cần hợp đồng thực thi theo backend

**G5–G8, dòng 152–155, 326–328.** [ImageFilter.shader](https://api.flutter.dev/flutter/dart-ui/ImageFilter/ImageFilter.shader.html)
chỉ hỗ trợ trên Impeller. Engine cấp input đầu tiên. Với hai nhánh `in`
và `in2`, phải chỉ rõ cách tạo, giữ và bind ảnh thứ hai hoặc cách vẽ bằng layer.
[FlutterPixelBridge.toImage](../packages/fastvector_flutter/lib/src/pixel_bridge.dart#L10)
trả Future và sao chép BGRA. Cần chuẩn bị ảnh trước paint, báo trạng thái pending,
sau đó repaint đúng revision. Tránh chờ Future trong paint hoặc dùng ảnh cũ cho theme mới.

- Tách ngữ nghĩa SVG filter trong core khỏi primitive xử lý bề mặt ở FastVector. Với logo, thử đặt offset-shadow ở đích rồi dùng SourceAlpha làm nguồn với `dstOut`. Kết quả là offset-shadow × (1 − SourceAlpha). Tiếp theo dùng flood với `srcIn`. [Hai mode đã có](../packages/fastvector/lib/src/software/vector_pixels.dart#L30). Vẫn cần nguồn alpha đúng, crop, offset, blur và thứ tự layer. Logo chưa buộc phải thêm toàn bộ Porter-Duff.
- [feComposite arithmetic](https://www.w3.org/TR/filter-effects-1/#feCompositeElement) cần bốn hệ số, hai ảnh và quy tắc clamp. Với k4 khác 0, ngay cả vùng hai ảnh trong suốt cũng có thể có kết quả. Không thể chỉ thêm một enum hay chỉ duyệt pixel đã phủ. Nếu thêm mode, kiểm tra [ánh xạ dựa vào index](../packages/fastvector/lib/src/software/vector_pixels.dart#L45) và bảng tương ứng ở Flutter.
- Với mask, [CSS Masking](https://www.w3.org/TR/css-masking-1/#MaskValues) yêu cầu tính độ sáng và nhân alpha. Test đỏ 50% để bắt nhân alpha hai lần. Với linearRGB cần chuyển không gian màu đúng thứ tự. Một ma trận tuyến tính trên sRGB không đủ. Logo chỉ dùng mask trắng và filter sRGB, chưa kiểm chứng các trường hợp đó.
- Lập kế hoạch ngược từ vùng đầu ra cần vẽ để lấy đủ vùng đầu vào cho blur/offset. Kiểm tra biên filter và primitive subregion. Tách diagnostics lúc compile khỏi lỗi thiếu capability hoặc vượt ngân sách lúc render để cùng scene dùng được trên nhiều backend.

### 5. Atlas không bảo đảm batch và có thể vượt ngân sách

**Dòng 147–150, 197, 324, 348–349.** [drawAtlas](https://api.flutter.dev/flutter/dart-ui/Canvas/drawAtlas.html)
nhận một ảnh và danh sách sprite cùng một lệnh vẽ. Widget độc lập trong ListView
không tự hợp nhất thành một lần gọi. Muốn batch chủ động cần painter chung
giữ đúng thứ tự, transform, clip và compositing. Đo tách riêng widget dùng chung
ảnh và painter chung. Không suy ra số lần bind GPU từ số trang atlas.

| Giả định BGRA8, mỗi icon 128 px vật lý, viền 1 px mỗi phía | Trang 1.024² | Trang 2.048² |
|---|---:|---:|
| Dung lượng một trang đầy | 4 MiB | 16 MiB |
| Số ô 130×130 trên một trang | 49 | 225 |
| 1.000 icon khác nhau cùng cư trú | 21 trang, 84 MiB | 5 trang, 80 MiB |

Đây là bài toán biên, khác 1.000 mục dùng lại 32 asset. Chưa tính trang cũ
khi đổi theme, bản CPU, upload đang chờ hay mipmap. Dùng ngân sách ước tính
theo byte, cấp phát theo vùng nhìn thấy, giới hạn yêu cầu đang chạy và định
nghĩa cách thay trang, thu hồi, bỏ cache khi thiếu chỗ. Một trang 2.048² cũ
và một trang mới đã chiếm 32 MiB. Chỉ làm atlas sau khi đo vượt picture và
raster từng ảnh trên cùng tập dữ liệu.

### 6. Định dạng binary chưa đủ để cam kết OTA

**Dòng 110–115, 133–141.** Header và hash nằm trong cùng file giúp nhận diện
format, chưa xác thực nguồn. Tách loader asset tin cậy khỏi OTA. Nếu cần OTA,
xác thực manifest từ nguồn tin cậy, kiểm tra digest, phiên bản và chống quay
về phiên bản cũ theo mô hình phân phối phù hợp, tham khảo [TUF](https://theupdateframework.github.io/specification/latest/).

Bộ giải mã phải kiểm tra chiều dài, offset, số lượng, chỉ số, opcode, chu trình,
giá trị hữu hạn, feature bắt buộc và ngân sách như XML trước khi truyền sang
native. Quy định byte order, quyền sở hữu buffer và cách xử lý view lệch.
Căn 4 byte đủ cho Float32 khi base cũng thẳng hàng. Nếu cho phép Float64,
[độ lệch thực phải chia hết cho 8](https://api.dart.dev/dart-typed_data/Float64List/Float64List.view.html).
Đặt giới hạn chung xuyên ảnh lồng, CSS substitution, giải nén, decode ảnh,
số phép xử lý filter và tổng byte scratch. 16 triệu pixel BGRA8 đã xấp xỉ
61 MiB. Cùng số pixel ở RGBA Float32 là 244 MiB. Tolerant vẫn phải dừng an
toàn khi vượt giới hạn. Để binary nội bộ thử nghiệm đến khi ổn định metadata
và phiên bản. Tách yêu cầu xuất SVG tối ưu ở dòng 14 thành dự án có tiêu chí
round-trip riêng nếu vẫn muốn hỗ trợ.

## Điều chỉnh các kết luận kỹ thuật còn lại

| Vị trí | Kết quả đối chiếu và đề nghị |
|---|---|
| G1, G11 | Trong thử nghiệm Dart VM, `DartVectorPath()..addRect(...)` được capture bởi `Isolate.run(() => path.flatten().vertexCount)` và trả 4. [Isolate cùng mã](https://api.dart.dev/dart-isolate/SendPort/send.html) cho phép gửi nhiều object có closure nếu đồ thị capture hợp lệ, có thể kéo theo dữ liệu thừa. Web Worker cần wire format riêng. [TransferableTypedData](https://api.dart.dev/dart-isolate/TransferableTypedData-class.html) có chi phí tạo tuyến tính. So heap, thời gian gửi, replay và độ chính xác Float32/64 trước khi thay implementation dùng chung. |
| G3 | [dashPolyPath](../packages/fastvector/lib/src/geometry/path_geometry.dart#L303) đã dùng offset % cycle. Trên rect 10×10 kín với dash [4,4], offset −2 và 6 cho cùng dãy đỉnh. Cần test thêm mối nối qua điểm đóng, dash tròn dài 0 và cap vuông xoay theo tiếp tuyến. [StrokeScratch mặc định](../packages/fastvector/lib/src/software/software_backend.dart#L33) thực sự chưa bật native ở đường này. [Workspace](../packages/fastvector/lib/src/software/software_workspace.dart#L22) tắt native stroke trên web. Đo native với path ngắn và dài, đối chiếu output trước khi bật mặc định. |
| G10, dòng 363–364 | Đọc outline TTF/OTF chỉ giải quyết hình dạng glyph. [Shaping](https://harfbuzz.github.io/what-is-harfbuzz.html) còn phải chọn và đặt glyph theo script, font, cụm ký tự. Tách font resolver, bidi, shaping, outline và layout SVG. Thử provider có sẵn, khóa font và kiểm tra dấu tổ hợp, ligature, Arabic, RTL trước khi cam kết parity. |
| G12 | [NativeTileEngine đã được export](../packages/fastvector/lib/fastvector.dart#L18). [pushPolyXform](../packages/fastvector/lib/src/platform/simd_io.dart#L2502) có đăng ký geometry tĩnh theo geomId. [Bản Wasm](../packages/fastvector/lib/src/platform/simd_wasm.dart#L1212) trả null khi tạo tile engine. Phần thiếu là adapter, kiểm tra tập lệnh đủ điều kiện và đo lợi ích của tile cache cho SVG tĩnh so với raster một lần. |
| Dòng 203–223 | [logo.svg](logo.svg#L80) không có ID `ribbon-pass` hoặc class `highlight`. Dash nằm tại use thứ hai tham chiếu ribbon-stroke, cùng nguồn path còn được dùng cho mask. Đặt ID cho use trong fixture riêng và chỉnh đúng use đó. `Color32.lerp` và `Affine2D.rotation` là API đề xuất. Đặt asset loader ở Flutter để core nhận bytes. Closure bắt biến t, giá trị transform và shader/LUT mới cần đo cấp phát thật. |
| Dòng 239–256, 284 | [Secure static mode](https://www.w3.org/TR/SVG2/conform.html#secure-static-mode) loại tương tác trong tài liệu. Ứng dụng có thể tự truy vấn hình học từ bên ngoài. Nếu mô phỏng [pointer-events](https://www.w3.org/TR/SVG2/interact.html#PointerEventsProperty), xét từ phần tử trên cùng, đảo cả BoxFit/viewport/CTM, xét fill, stroke, dash, visibility và clip. Mask alpha 0 vẫn có thể nhận hit, bóng filter không mở rộng vùng hit. Chốt hành vi cho ma trận suy biến và định danh use lồng nhau. |
| Dòng 51–67, 155 | Gắn nguồn và phiên bản cho từng khẳng định, bỏ xếp hạng tuyệt đối chưa đo. [resvg-test-suite](https://github.com/linebender/resvg-test-suite) là tập đối chiếu hữu ích. Cần tra đặc tả khi renderer bất đồng. [72.049 pixel](../benchmark/fastsvg/README.md#bộ-lọc-của-logo) là chênh lệch giữa hai biến thể trong librsvg. Phép thử .vec chỉ xác nhận hai file binary giống nhau. [Compiler đã hỗ trợ một số primitive](https://pub.dev/packages/vector_graphics_compiler/changelog#136). |

## Thay tiêu chí phát hành bằng các phép đo có thể lặp lại

**Dòng 288–290, 316–351.** Với [phân bổ hiện tại](ROADMAP.md#L59) một người
dành 3 × 20% + 3 × 40% = **1,8 tháng công trực tiếp cho FastSVG** trong
sáu tháng. Riêng tháng 5 và 6 có tổng 0,8 tháng công cho FastSVG.
FastVector có quỹ riêng và chia sẻ với FastLottie. Chưa có dữ liệu năng suất
để cam kết cả P1, P2, atlas, compiler binary và v1.0 trong khoảng này.

| Cần đo | Quy tắc đề xuất |
|---|---|
| Hình ảnh | Khóa commit corpus, font, viewport, DPR, không gian màu và danh sách ca bắt buộc. Đếm số ca đạt theo nhóm và backend, công bố toàn bộ mẫu số kể cả lỗi. Chốt ≥99% hay >99% cho icon. Tách ca bắt buộc khỏi mục tiêu tổng thể. |
| Logo | Tất cả chi tiết bắt buộc phải hiện đúng. Kiểm tra riêng mask, biên clip, vị trí bóng, profile alpha blur và màu. Dùng ngưỡng theo vùng đã hiệu chuẩn thay yêu cầu trùng từng byte giữa backend. [Một path của logo](../benchmark/fastsvg/README.md#một-path-hai-đích-vẽ) đã có 2.012 pixel khác alpha ở 760×720. Dùng khớp byte khi so hai đường có cùng phép toán và backend xác định. |
| 120 Hz | Một chu kỳ là 8,33 ms. 4 ms có thể là ngân sách riêng cho UI hoặc raster. Ghi cả hai, thời gian frame thực và tỉ lệ trễ hạn. 0,1 ms × 1.000 = 100 ms ở biên ngân sách nối tiếp. Muốn 4 ms cho 1.000 lần riêng lẻ thì trung bình chỉ còn 4 µs mỗi lần. [ListView.builder](https://api.flutter.dev/flutter/widgets/ListView/ListView.builder.html) tạo con theo nhu cầu. Đo riêng cuộn 1.000 mục, đổi theme 32 scene chia sẻ và 1.000 icon đồng thời trên canvas. |
| Parse và binary | So cùng điểm đầu bytes trong RAM và điểm cuối sẵn sàng vẽ, rồi đo riêng đến ảnh đầu hiển thị. Tách cold/warm, IO, isolate, upload và cache. So XML với XML, binary với binary ở cùng khả năng override. Hệ số 3× và 5–10× là mục tiêu nghiên cứu. |
| Bộ nhớ | So heap retained của hai cách lưu scene trong cùng Dart VM trước. So ứng dụng bằng peak và steady state gồm heap, native, GPU, worker và upload. SVGKit không có Dart heap để làm mẫu so trực tiếp. Đo cả sau khi cuộn hết, đổi theme và dispose. |

## Trả lời bốn quyết định ở mục 9

1. **PackedVectorPath** — đồng ý thử nghiệm cấu trúc đóng gói sau khi có baseline. Giữ builder mutable và snapshot immutable tách biệt. Thử với path lặp, addPath có transform, reset, fill-rule khác nhau và zoom lớn. Chỉ thay DartVectorPath sau khi đo cả FastLottie.
2. **Text** — chọn interface pluggable. Dùng provider shaping đã kiểm chứng cho đường cần glyph và một adapter Paragraph cho trường hợp đơn giản. Cho phép outline lúc build. Đo kích thước, độ đúng, ngôn ngữ và khả năng chạy web trước khi chọn implementation mặc định.
3. **Tài liệu** — giữ audit riêng. Khi hợp nhất, đưa vào roadmap các quyết định đã chốt, thay file URL cá nhân bằng link tương đối, giữ tuyên bố hiệu năng chưa đo ở phần giả thuyết.
4. **Bước đầu** — PR 08 chốt fixture và so ảnh trước. PR 09 đọc XML/path có giới hạn. PR 10 chứng minh một symbol, hai use, gradient trên bbox 4:1, clip và currentColor ở ba size. Sau warm-up đổi màu 1.000 lần, không parse lại, không dựng lại path gốc, nhánh còn lại đúng và không dùng nhầm cache. Thử riêng filter của logo để kiểm tra rủi ro P1. Chỉ cân nhắc atlas, định dạng binary ổn định và byte scanner khi profiler chỉ ra lợi ích.

**Mốc sáu tháng đề xuất** là bản thử nghiệm P0 có widget, API headless, tùy biến theo instance, kiểm tra ảnh và kết quả đo đầu tiên trên thiết bị. Nếu ưu tiên bản đồ, đưa hit-test hình học vào thử nghiệm sớm và lùi palette/atlas. Nếu ưu tiên illustration, dùng quỹ đó cho chuỗi filter logo và mask màu. Chưa có benchmark FastSVG trên thiết bị để xếp hạng tốc độ.
