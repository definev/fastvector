# Roadmap 6 tháng cho FastLottie và FastSVG

**Mục tiêu** là giảm thời gian hiển thị lần đầu, chi phí mỗi frame và bộ nhớ khi vẽ Lottie và SVG trên Dart và Flutter, đồng thời giữ đúng hình ảnh.

| Sản phẩm | Ưu tiên | Tình huống dùng để đánh giá |
| --- | --- | --- |
| FastLottie | Chỉ tính và vẽ lại phần thay đổi giữa các frame | Cuộn qua 500 sticker đã tải, tối đa 30 sticker cùng hiển thị |
| FastSVG | Tính trước phần bất biến của SVG tĩnh | Hiển thị 1.000 icon, trong đó nhiều widget dùng chung asset |
| FastVector | Giảm chi phí hình học, raster và compositing cho cả hai sản phẩm | Chạy cùng phép vẽ trên CPU và Flutter Canvas, so ảnh và đo từng bước |

FastLottie và FastVector đã có trong [workspace](../README.md#development). FastSVG đang ở giai đoạn đề xuất. Các mốc bên dưới là kế hoạch cho một người phát triển tập trung, tính từ khi bắt đầu triển khai. Các chỉ tiêu hiệu năng cần được kiểm chứng trên thiết bị mục tiêu.

## 1. Phạm vi và kiến trúc

Mỗi đề xuất thay đổi FastVector cần chỉ ra tình huống cụ thể trong FastLottie hoặc FastSVG được hưởng lợi và cách kiểm chứng. Giữ compiler và cách lưu scene riêng cho từng định dạng.

```mermaid
flowchart TD
    L["Lottie JSON / TGS"] --> LC["Lottie compiler"]
    LC --> LS["Animation scene"]
    LS --> E["Đánh giá frame"]
    S["SVG XML"] --> SC["SVG compiler"]
    SC --> SS["Static scene"]
    SS --> P["Tính trước geometry và paint"]
    E --> W["FastVector software workspace"]
    E --> V["VectorCanvas"]
    P --> V
    V --> W
    V --> F["Flutter Canvas"]
    W --> C["CPU rasterizer · Dart / C SIMD / Wasm"]
```

FastLottie tiếp tục dùng trực tiếp `SoftwareVectorWorkspace` cho đường render chuyên biệt. Với SVG, bắt đầu bằng [VectorCanvas](../packages/fastvector/lib/src/backend/vector_canvas.dart) và [VectorCommandRecorder](../packages/fastvector/lib/src/backend/recording_canvas.dart) để thử nghiệm trên cả hai backend. Xem [kiến trúc hiện tại](architecture.md) để đối chiếu.

| Module | Trách nhiệm |
| --- | --- |
| `fastlottie_core` | Đọc JSON/TGS, biên dịch scene, nội suy keyframe, xác định phần thay đổi, quản lý cache theo frame và vòng lặp |
| `fastlottie` | Widget, playback, lịch hiển thị, chia sẻ texture và xử lý vòng đời trong Flutter |
| `fastsvg_core` dự kiến | Đọc XML, giải quyết style và tham chiếu, biên dịch scene tĩnh, vẽ không cần Flutter |
| `fastsvg` dự kiến | Tải asset, tích hợp widget, chọn chế độ vẽ và quản lý cache hiển thị |
| `fastvector` | Geometry, rasterizer, paint, compositing, thực thi lệnh theo lô, quản lý buffer và kernel Dart/C/Wasm |
| `fastvector_flutter` | Chuyển lệnh sang Flutter Canvas, chuyển đổi pixel và nạp Wasm |

Chỉ thêm hai package SVG sau khi prototype vẽ được cùng một asset trên CPU và Flutter Canvas bằng các interface công khai.

**Hoãn trong sáu tháng này** — Backend GPU riêng, scene graph tổng quát, định dạng binary công khai dùng chung, C API, JavaScript SDK, embedded runtime, editor, Figma plugin, biểu đồ, whiteboard, physics và state machine. Dùng ThorVG làm đối chiếu cho các tác vụ cụ thể.

## 2. Lịch triển khai

| Tháng | FastLottie | FastVector | FastSVG |
| --- | --- | --- | --- |
| 1 | Mở rộng bộ mẫu và kiểm tra ảnh | Đo từng phép vẽ, so sánh backend, khảo sát gradient | Chọn bộ icon và illustration, xác định ảnh chuẩn |
| 2 | Tối ưu compiler và phân loại layer | Đo geometry, giảm sao chép và số lần gọi FFI | Thử nghiệm XML và SVG path parser |
| 3 | Tối ưu đánh giá frame và vùng thay đổi | Giảm bộ nhớ layer và chi phí compositing | Biên dịch scene tĩnh, vẽ trên hai backend |
| 4 | Đo cache, playback và bộ nhớ khi cuộn | Xử lý điểm nghẽn từ SVG thực tế | Hoàn thành nhóm tính năng P0 |
| 5 | Kiểm tra tương thích trên ứng dụng thực tế | Kiểm tra Dart, native và Wasm | Tích hợp Flutter và đo các chế độ hiển thị |
| 6 | Kiểm tra hồi quy trên thiết bị mục tiêu | Chốt bộ benchmark và kiểm tra ảnh | Thử biên dịch asset lúc build, so với đọc SVG lúc chạy |

Ba tháng đầu dự kiến dành 50% thời gian cho FastLottie, 30% cho FastVector và 20% cho FastSVG. Ba tháng sau lần lượt là 35%, 25% và 40%. Trong tổng thời gian này, dành khoảng 25% cho benchmark, kiểm tra độ chính xác và profiling.

### 10 PR đầu tiên

Thứ tự dưới đây là đề xuất. Nếu đo đạc cho thấy một tối ưu đã có hoặc ít tác dụng, ưu tiên điểm nghẽn tiếp theo có bằng chứng.

- [x] **01 · FastVector** — Tạo [benchmark CPU độc lập](../benchmark/fastvector/README.md) cho các phép vẽ, lưu [cấu hình và số đo ban đầu](../benchmark/results/fastvector_baseline.json).
- [x] **02 · FastVector** — So ảnh chuẩn khi vẽ trực tiếp và khi phát lại lệnh trên CPU, Flutter và web.
- [x] **03 · FastVector** — Tăng tốc gradient tuyến tính và hướng tâm theo từng đoạn pixel, kiểm tra opacity, transform, stride và đường dự phòng.
- [x] **04 · FastVector** — [Cấp phát layer theo vùng vẽ và dùng lại bộ nhớ tạm](../benchmark/fastvector/README.md#bộ-nhớ-layer-từ-pr-04). Kiểm tra clip lồng nhau và phần blur lan ra ngoài biên.
- [ ] **05 · FastLottie** — Mở rộng bộ mẫu tương thích và lưu ảnh tham chiếu cho các lỗi đã xác nhận.
- [ ] **06 · FastLottie** — Xác định khi biên dịch thuộc tính nào bất biến, thuộc tính nào thay đổi theo frame.
- [ ] **07 · FastLottie** — Đánh giá frame theo nhóm layer, so với đường render đầy đủ khi phát, tua và lặp.
- [x] **08 · FastSVG** — Chọn bộ SVG đại diện ([29 mẫu + manifest + golden PNG](../benchmark/fastsvg/manifest.json)), tạo ảnh chuẩn (`rsvg-convert`) và runner so pixel ([diff_runner.py](../benchmark/fastsvg/diff_runner.py)).
- [x] **09 · FastSVG** — Đọc XML không phụ thuộc ngoài và toàn bộ lệnh path (`packages/fastsvg_core`), kiểm tra cú pháp lỗi, chặn DTD/script/external IO, giới hạn tài nguyên và tham chiếu vòng.
- [x] **10 · FastSVG** — Biên dịch một lần ra `FastSvgScene` bất biến, dùng lại scene vẽ 20/20 mẫu P0 đạt chuẩn trên cả Dart CPU và Flutter (`packages/fastsvg`) với 0 lần dựng lại `ui.Path` sau lần vẽ đầu.

## 3. FastLottie

### Độ chính xác hình ảnh

Đối chiếu [các phép toán đang hỗ trợ](supported-ops.md) với ba nhóm mẫu. Mục tiêu là ít nhất 300 mẫu kiểm tra đơn lẻ trên toàn bộ tập tính năng, 1.000 asset thực tế được phép sử dụng và 50 mẫu kiểm tra giới hạn bộ nhớ hoặc độ phức tạp.

Ưu tiên gradient có alpha, stroke cap/join/miter, trim và merge paths, repeater, composition lồng nhau, mask, matte, blend mode, nội suy chuyển động, time remapping, morph, blur và shadow. Ghi nhận nhu cầu text và image layer từ các asset thực tế.

Khi các renderer tham chiếu cho kết quả khác nhau, duyệt ảnh và ghi lại lý do chọn kết quả mong đợi. Mỗi lỗi đã sửa cần có mẫu tái hiện.

### Compiler và đánh giá frame

Kiểm tra các tối ưu đã có trong [cách bố trí dữ liệu](data-layout.md) trước khi bổ sung. Đo chi phí gộp transform tĩnh, loại layer không ảnh hưởng đầu ra, dùng chung geometry và bảng easing, tính trước bounds và khoảng thời gian hiển thị.

| Loại layer | Cơ hội tái sử dụng |
| --- | --- |
| Tĩnh | Giữ kết quả của cả nhánh khi nội dung và các phụ thuộc đều bất biến |
| Chỉ đổi transform | Dùng lại geometry gốc, cập nhật vị trí và bounds |
| Chỉ đổi paint | Dùng lại coverage khi hình học, clip, mask và kiểu stroke cho phép |
| Đổi geometry | Tính lại path bị ảnh hưởng và cập nhật vùng cần vẽ |
| Compositing động | Theo dõi ảnh hưởng của mask, matte và các layer phụ thuộc |

So sánh chi phí cập nhật tile với vẽ lại toàn bộ trên cả cảnh ít thay đổi và cảnh chuyển động toàn màn hình. Kiểm tra frame đầu, tua ngẫu nhiên, chuyển vòng lặp và thay đổi kích thước để phát hiện pixel cũ còn sót lại.

### Bộ nhớ và Flutter

Đo riêng scene, bộ nhớ tạm native, coverage, frame cache, texture và worker. Với danh sách sticker, so sánh các instance dùng chung asset và các asset khác nhau. Theo dõi thời gian đến frame đầu, bộ nhớ đỉnh, bộ nhớ sau khi cuộn ra khỏi màn hình và số lần upload texture.

Kiểm chứng việc chia sẻ composition, bỏ qua frame trùng, dừng vẽ ngoài màn hình, prewarm theo hướng cuộn và điều chỉnh cache theo DPR hoặc áp lực bộ nhớ. Xem [playback](playback-experiments.md) và [ngân sách cache](lod-cache.md).

## 4. FastSVG

Xem [kế hoạch phát triển FastSVG](fastsvg.md) để đối chiếu renderer, các phần FastVector còn thiếu, API tùy biến lúc chạy và điều kiện qua từng mốc. [Khảo sát SVG ban đầu](../benchmark/fastsvg/README.md) ghi lại bộ mẫu và cách lặp lại các phép thử.

Tập trung vào icon, illustration và asset của design system trong ứng dụng Flutter. Mức P0 xác định phạm vi bản thử nghiệm đầu tiên. Mỗi tính năng chưa hỗ trợ cần có chẩn đoán chỉ rõ phần tử hoặc thuộc tính liên quan.

| Ưu tiên | Phạm vi |
| --- | --- |
| P0 · Hình học | Đầy đủ lệnh path tuyệt đối và tương đối, rect, circle, ellipse, line, polygon, polyline, transform, viewBox, preserveAspectRatio |
| P0 · Màu và nét | Fill, stroke, fill-rule, dash array và offset, group opacity, kế thừa style, linear và radial gradient |
| P0 · Cấu trúc | Group, defs, use, symbol, clipPath và tham chiếu nội bộ |
| P1 | Mask, CSS selector thường gặp, ảnh nhúng, filter cơ bản |
| P2 | Text và pattern, tùy tần suất trong bộ mẫu |
| Ngoài phạm vi | SMIL, JavaScript, DOM tương tác và khả năng tương thích đầy đủ với trình duyệt |

### Biên dịch scene tĩnh

Đọc UTF-8, phân tích XML, giải quyết style và tham chiếu, sau đó tạo geometry và paint. Thử gộp transform tĩnh, dùng chung geometry qua `<use>`, tính trước bounds và bảng màu gradient. Giữ đường cong Bézier gốc để vẽ ở nhiều tỷ lệ. Chỉ gộp nhóm hoặc lệnh vẽ khi bảo toàn thứ tự, opacity và compositing.

### Chế độ hiển thị

| Chế độ | Trường hợp kiểm chứng |
| --- | --- |
| Vector | Zoom hoặc kích thước thay đổi liên tục |
| Picture | Flutter vẽ lại cùng một asset tĩnh nhiều lần |
| Raster | Danh sách icon có kích thước và DPR ổn định |

Đo thời gian đến lần vẽ đầu, chi phí repaint và bộ nhớ của từng chế độ trước khi chọn mặc định. Thử biên dịch SVG lúc build nếu chi phí chuẩn bị lúc chạy đáng kể. Phiên bản dữ liệu thử nghiệm đi cùng compiler và runtime.

## 5. Benchmark và tiêu chí đánh giá

Lấy [báo cáo renderer](../benchmark/results/report.md) và [báo cáo bộ nhớ](../benchmark/results/memory_report.md) làm điểm tham khảo cho FastLottie. Đo FastVector độc lập để phân biệt chi phí raster với chi phí biên dịch và đánh giá animation.

| Nhóm | Đối chiếu và phép đo |
| --- | --- |
| FastLottie | ThorVG, rlottie, tlottie ở cấp renderer. Lottie Flutter, dotLottie và Lottie Android/iOS ở cấp ứng dụng |
| FastSVG | flutter_svg, vector_graphics, ThorVG, resvg và Flutter Canvas với geometry dựng sẵn |
| FastVector | Flatten Bézier, stroke, boolean, scanline, gradient, coverage, layer, blur, cấp phát và chi phí gửi lệnh |

Tách thời gian đọc, giải nén, parse và compile khỏi thời gian đánh giá, dựng geometry, raster và compositing. Đo riêng chuyển pixel, upload texture và hiển thị. Báo cáo lần chạy đầu và sau khi làm nóng, p50/p95, bộ nhớ đỉnh, phiên bản, thiết bị, kích thước, cấu hình luồng và trạng thái cache.

### Chỉ tiêu thử thách

Các mức dưới đây là mục tiêu nghiên cứu. Chốt commit, thiết bị và bộ mẫu làm mốc trước khi tối ưu. Khi so sánh, giữ cùng kích thước, chất lượng ảnh và điều kiện đo. Công bố cả những mẫu chậm hơn.

| Sản phẩm | Chỉ tiêu |
| --- | --- |
| FastLottie · CPU | Đạt 2× tốc độ ThorVG một luồng khi vẽ không cache trên bộ mẫu chuẩn. Đo riêng khoảng cách giữa Dart thuần và ThorVG |
| FastLottie · Scene | Giảm 50% thời gian đánh giá frame và 30% bộ nhớ scene so với mốc ban đầu. Hướng đến 0 cấp phát Dart trên đường vẽ phổ biến sau khi làm nóng |
| FastLottie · Flutter | p95 thời gian frame dưới 4 ms với 16 sticker đồng thời trên thiết bị Android đã chọn. Tránh raster và upload lại khi đã xác định nội dung trùng |
| FastSVG · Khởi tạo | Parse và compile icon nhanh gấp 3 lần flutter_svg. Thử đạt tốc độ chuẩn bị asset đã biên dịch gấp 5–10 lần đọc SVG lúc chạy |
| FastSVG · Bộ nhớ và độ phủ | Giảm 50% bộ nhớ so với mốc đã chọn. Vẽ đúng trên 99% bộ icon mục tiêu. Dùng chung scene cho các instance trùng nguồn, xuất ảnh bằng Dart độc lập |
| FastVector | Tăng tốc gradient ít nhất 5 lần so với mốc ban đầu. Đo băng thông tô màu đặc, số lần sao chép, số lệnh FFI và bộ nhớ tạm theo vùng vẽ |

### Điều kiện chấp nhận tối ưu

Mỗi PR ghi lại mức thay đổi tốc độ, bộ nhớ, chất lượng ảnh và các trường hợp bị chậm đi. So sánh ảnh với ngưỡng được xác định cho từng loại phép vẽ, kiểm tra riêng vùng rìa khử răng cưa. Mọi sai lệch mới cần được giải thích và duyệt trước khi bật mặc định.

Chạy các [bộ test theo package](../README.md#development) liên quan đến thay đổi. Theo [quy ước của repo](../AGENTS.md), khi thử nghiệm web, ghi asset sinh ra vào thư mục tạm. Chỉ cập nhật các file Wasm và worker đã lưu trong repo khi chuẩn bị phát hành.
