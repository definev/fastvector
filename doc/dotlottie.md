# Kế hoạch hỗ trợ dotLottie cho FastLottie

**Kế hoạch cho [issue #63](https://github.com/definev/fastvector/issues/63).** Người dùng nhận file `.lottie` từ designer có thể mở trực tiếp và chọn animation trong gói. Chia thành hai mốc có thể phát hành riêng.

| Mốc | Người dùng làm được gì | Điều kiện phát hành |
| --- | --- | --- |
| M1 · Gói v1/v2 và nhiều animation | Mở animation thuộc tập tính năng hiện có qua asset, bytes, network và Dart headless | Chọn đúng animation, cho kết quả như JSON gốc trên native và web, báo lỗi rõ khi gặp layer ảnh |
| M2 · Ảnh trong gói | Hiển thị ảnh tĩnh được tham chiếu bởi layer `ty: 2`, kể cả trong precomp | Vẽ đúng trên software raster và Flutter Canvas, giới hạn bộ nhớ và phân biệt cache theo nội dung ảnh |

M1 có thể giải quyết ngay trường hợp vector trong issue. Theo dõi phần ảnh đến M2 trước khi coi toàn bộ yêu cầu đã hoàn thành. Đã hỗ trợ theme màu v2. Chưa triển khai state machine, font, text, audio, playlist hoặc tải tài nguyên ngoài gói. Giữ quyền điều khiển phát ở `controller`, `animate` và `repeat` của Flutter.

## Trạng thái M1

Đã triển khai [decoder và manifest](../packages/fastlottie_core/lib/src/dotlottie/decoder.dart) cùng [test core](../packages/fastlottie_core/test/dotlottie_test.dart) và [test Flutter](../packages/fastlottie/test/dotlottie_test.dart). Dùng chức năng giới hạn đầu ra và kiểm CRC của `archive` cho ZIP, giữ nguyên đường giải nén TGS. Ưu tiên tiếp theo của M1 là độ tương thích vector. Phần ảnh trong M2 vẫn ở mức thiết kế.

### Mở rộng vector đã triển khai

- **Slot màu.** Compiler đọc `c.sid` trên fill và stroke đặc, cả trong precomp, từ JSON, TGS và dotLottie. Thứ tự ưu tiên là `style` của widget, `FastLottieOptions.style`, theme đã chọn, `slots[id].p` và cuối cùng là màu gốc. Màu thay thế từ ứng dụng là RGB đục. Opacity của paint vẫn do animation điều khiển.
- **Theme v2.** Dùng `themeIdsFor(animationId)` để lấy theme khả dụng. Chọn bằng `themeId`, mặc định theo `initialTheme`. Theme được liệt kê riêng theo animation chỉ áp dụng cho các animation đó. Lọc thêm theo `rules[].animations`. Hỗ trợ rule `Color` tĩnh hoặc keyframe với hold và easing chung cho RGB. Rule loại khác và expression áp dụng cho animation đang chọn sẽ báo lỗi.
- **Bo góc.** `rd` hỗ trợ bán kính tĩnh hoặc động cho góc nhọn của path Bézier, hình chữ nhật, đa giác và ngôi sao. Giữ đầu mút của path hở và các đỉnh đã cong. Đặt trước trim và merge. Chưa áp dụng nhiều lần trên cùng path hoặc khi path đổi trạng thái đóng/mở.
- **Repeater.** `rp` đặt sau các paint và trước transform cuối nhóm. Hỗ trợ tối đa 256 bản sao, offset nguyên, cả hai thứ tự xếp lớp, vị trí, tâm xoay, góc, tỉ lệ và opacity đầu/cuối. Tham số repeater phải tĩnh. Nội dung bên trong có thể chuyển động. Compiler tính cả chi phí lặp lồng nhau vào hạn mức lệnh.
- **Đổi thuộc tính trong lúc phát.** `FastLottieComposition.withStyle(style)` và `LottieScene.withStyle` tạo biến thể từ scene đã biên dịch. Mỗi lần gọi thay toàn bộ style. Gọi `withStyle()` để quay về theme ban đầu và xóa màu ứng dụng. Các widget nguồn tự dùng lại animation khi chỉ đổi màu hoặc theme.
- **Thuộc tính động.** [Hướng dẫn](user-guide.md#dynamic-properties) và [test](../packages/fastlottie_core/test/properties_test.dart) minh họa cách đổi màu, gradient, opacity, độ dày nét và transform. Bật `indexProperties: true` khi nạp để tra `bindings` và chỉnh theo tên về sau. Style ban đầu cần chỉ mục sẽ tự bật tùy chọn này. Nếu chỉ dùng theme và màu theo slot thì không cần lập chỉ mục. Các rule do ứng dụng cung cấp độc lập với rule `Color` trong tệp theme v2.
- **Chi phí.** Widget vector giữ lại path, transform và lệnh vẽ riêng khi chỉ đổi màu và các keyframe giữ nguyên. Khi đổi opacity hoặc scale ở layer cấp đầu và giữ nguyên thời điểm lấy mẫu, player dùng lại path và paint riêng, sau đó dựng lại transform và lệnh vẽ. Các thay đổi ở group, paint lồng nhau hoặc thay đổi thời điểm lấy mẫu vẫn tạo trạng thái phát mới. Xem [kết quả trên Pixel 7a](../benchmark/results/layer_edits_pixel7a.md). Cache vẫn phân biệt theo màu thực tế. Xem [benchmark đổi màu liên tục](../benchmark/results/style_report.md). Với dotLottie, giữ bản sao nén của các theme tương thích (tổng tối đa 16 MiB), giới hạn đầu ra 256 KiB mỗi theme và lưu tối đa bốn theme đã xử lý gần nhất. Chỉ API xuất JSON `decodeLottieBytes` mới cần gộp slot vào JSON. Worker web giữ mẫu vector gần nhất, worker mới hoặc đã xóa cache cần biên dịch lại mẫu. Chỉ cập nhật worker đóng gói khi phát hành.

Xem [test vector core](../packages/fastlottie_core/test/vector_features_test.dart) và [test widget](../packages/fastlottie/test/dotlottie_test.dart) để kiểm tra màu, cache, tua ngược và pixel ở hai chế độ vẽ.

## API

```dart
final animation = FastLottie.asset('assets/anim.lottie');

final success = FastLottie.asset(
  'assets/status.lottie',
  options: const FastLottieOptions(animationId: 'success'),
  style: FastLottieStyle(themeId: 'dark', values: [
    LottieTarget.slot('accent').rgb(0x3168ff),
    LottieTarget.path(['**', 'Outline']).strokeWidth(2),
  ]),
);
```

Thêm `String? animationId` vào [FastLottieOptions](../packages/fastlottie_core/lib/src/scene/options.dart), gồm cả `==` và `hashCode`. Các API nạp nguồn đã truyền `options` qua compile pool. [Widget](../packages/fastlottie/lib/src/flutter/source_widget.dart) đã so sánh options khi rebuild và [network loader](../packages/fastlottie_core/lib/src/network/network_loader.dart) đã dùng options để gộp yêu cầu. Nhờ vậy, đổi ID sẽ nạp lại và hai ID khác nhau sẽ không nhận nhầm composition.

Giữ kiểu trả về `Uint8List` của `decodeLottieBytes`, thêm tham số tùy chọn `animationId` cho người cần lấy JSON. ID chỉ áp dụng khi giải mã gói. JSON và TGS giữ nguyên hành vi. Dùng `DotLottieManifest.fromBytes(bytes)` để đọc `animationIds` và `defaultAnimationId` mà không biên dịch animation.

## Quy tắc chọn animation

| Manifest | File JSON | Thư mục ảnh | Mặc định trong manifest |
| --- | --- | --- | --- |
| [v1](https://dotlottie.io/spec/1.0/) · `"1"`, `"1.0"` | `animations/<id>.json` | `images/` | `activeAnimationId` |
| [v2](https://dotlottie.io/spec/2.0/) · `"2"`, `"2.0"` | `a/<id>.json` | `i/` | `initial.animation` |

1. Ưu tiên ID do ứng dụng truyền, tiếp theo là mặc định của phiên bản tương ứng. Nếu cả hai đều vắng mặt, lấy `animations[0].id`. So khớp chính xác, giữ khoảng trắng và phân biệt chữ hoa, chữ thường.
2. Nếu v2 chỉ chỉ định `initial.stateMachine`, báo chưa hỗ trợ và hướng dẫn truyền ID cụ thể. Cho phép chọn trực tiếp animation độc lập khi gói có theme hoặc state machine. M1 áp dụng theme màu đã chọn và chưa dùng màu nền của manifest.
3. Từ chối manifest thiếu, phiên bản lạ, danh sách rỗng, ID trùng, ID không tồn tại hoặc thiếu file được chọn. Báo lỗi kèm trường manifest, ID hoặc đường dẫn liên quan. Không tự chuyển sang file JSON khác khi lựa chọn sai.

**Ca kiểm thử thực tế.** Trong [multi_anim_theme.lottie](https://github.com/LottieFiles/dotlottie-rs/blob/main/dotlottie-rs/assets/animations/dotlottie/v2/multi_anim_theme.lottie), ZIP chứa `rect` trước nhưng manifest liệt kê `circle` trước. Kết quả mặc định phải là `circle`. Mẫu [image.lottie](https://github.com/LottieFiles/dotlottie-rs/blob/main/dotlottie-rs/assets/animations/dotlottie/v2/image.lottie) nằm trong thư mục v2 của repo tham chiếu nhưng khai báo `"1.0"`, dùng `u: "/images/"` và có cả layer text. Tạo fixture nhỏ riêng để kiểm tra ảnh độc lập với text.

## M1 · Đọc gói và tích hợp

### PR 1 · Decoder và kiểm thử trong fastlottie_core

- Mở rộng [decoding.dart](../packages/fastlottie_core/lib/decoding.dart) để nhận diện ZIP bằng chữ ký byte, kể cả khi URL không có đuôi file. Giữ đường đọc nhanh cho JSON và gzip/TGS. Đặt logic ZIP và manifest trong module nội bộ, dùng `archive` đã có trong core.
- Duyệt header bằng `ZipDirectory.headers` để giới hạn số entry và phát hiện tên trùng trước khi tạo bảng tra. Chỉ giải nén `manifest.json` ở gốc, JSON được chọn và theme tương ứng nếu có. Không ghi ra đĩa, không đọc đệ quy và không giữ cả ZIP qua một view nhỏ của buffer sau khi biên dịch.
- Đề xuất giới hạn ban đầu 1.024 entry, 256 KiB cho manifest và `maximumBytes` hiện có cho JSON giải nén (mặc định 16 MiB). Giới hạn tải mạng áp dụng riêng cho bytes nhận về. Kiểm tra kích thước khai báo trước khi cấp phát, giới hạn cả đầu ra thực trong lúc giải nén và kiểm CRC của entry đã đọc. Chỉ nhận Store và Deflate. Từ chối entry mã hóa, symlink, đường dẫn tuyệt đối, ký tự phân cách bất hợp lệ và đoạn `..`.
- Tạo ZIP trong bộ nhớ cho test v1/v2, ID có khoảng trắng, thứ tự ZIP đảo ngược, theme JSON đứng trước, default khác phần tử đầu và override bằng ID. Thử ZIP hỏng, CRC sai, vượt hạn mức, khóa trùng, ID sai và file chưa chọn có dữ liệu không hợp lệ. Chạy lại [test TGS](../packages/fastlottie_core/test/tgs_test.dart).

### PR 2 · Nạp nguồn, cache và web

- Truyền ID vào decoder ở [LottieScene.fromBytes](../packages/fastlottie_core/lib/src/renderer/raster_core.dart) và [FastLottieComposition.fromBytes](../packages/fastlottie/lib/src/flutter/composition.dart). Chuyển bytes UTF-8 đã chọn vào `compileBytes`. Compiler dùng parser đầy đủ khi gặp slot hoặc modifier mới. Trên native, giữ giải nén trong compile pool với API async.
- Với web, đưa JSON đã chọn vào `_workerSource`. [Browser worker](../packages/fastlottie_core/lib/src/worker/raster_worker.dart) nhận JSON gốc và dữ liệu màu riêng. Khi mẫu còn trong worker, lần đổi màu tiếp theo chỉ gửi dữ liệu màu và ID mẫu. Kiểm thử cả worker và đường chạy inline. Đo thời gian mở gói trên web vì compile pool ở đây chạy inline. Chỉ build worker thử nghiệm bằng `tool/build_web_worker.dart --output` vào thư mục tạm ngoài hai thư mục Wasm đã check-in.
- Cache nguồn trên đĩa giữ ZIP theo URI và headers. Cache frame tiếp tục dùng [contentKey của scene](../packages/fastlottie_core/lib/src/scene/content_key.dart). Đề xuất dùng `ArgumentError` khi ID do ứng dụng truyền không tồn tại và `FormatException` khi gói hỏng. Như vậy [network loader](../packages/fastlottie_core/lib/src/network/network_loader.dart) sẽ không tải lại ZIP hợp lệ từ mạng chỉ vì ứng dụng chọn sai ID.
- Kiểm tra asset, bytes, network, headless, sync và async. Đổi ID khi request cũ chưa xong, hủy request, dùng hai ID cùng URI, thử lại qua `errorBuilder`. So kích thước, thời lượng, `contentKey` và pixel ở đầu, giữa, cuối với JSON gốc trên từng backend. Đo thời gian đến frame đầu và bộ nhớ đỉnh so với JSON/TGS, kể cả gói có nhiều entry không dùng.
- Cập nhật README, hướng dẫn sử dụng, [bảng tính năng](supported-features.md), [hướng dẫn chuyển từ lottie](migrating-from-lottie.md) và các bản tương ứng trong `packages/fastlottie/doc/`. Ghi rõ giới hạn M1. Gói có ảnh chưa dùng vẫn mở được. Layer ảnh được chọn tiếp tục báo `UnsupportedLottieException` kèm JSON path, kể cả ở chế độ lenient.

## M2 · Layer ảnh

Xem [thiết kế layer ảnh cho FastLottie và FastVector](image-layers.md) để biết cách liên kết ảnh từ JSON, TGS và ZIP, dùng chung phép vẽ giữa các backend, chuẩn bị tài nguyên Flutter, quản lý bộ nhớ worker và kiểm thử trước khi phát hành. Thiết kế này thay thế kế hoạch sơ bộ PR 3–4.

Đề xuất bắt đầu bằng PNG tĩnh nhúng hoặc đi kèm gói. JPEG, WebP và dữ liệu rời do ứng dụng cung cấp sẽ được đánh giá sau khi có số đo trên thiết bị. M2 chưa được triển khai.
