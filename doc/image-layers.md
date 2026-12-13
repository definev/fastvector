# Thiết kế layer ảnh cho FastLottie và FastVector

**Trạng thái** · Đề xuất kỹ thuật cho [M2 của dotLottie](dotlottie.md). Chưa thay đổi renderer, dependency hay interface công khai. Tên lớp mới, hạn mức và ngưỡng đo dưới đây là đề xuất để thử nghiệm.

**Mục tiêu** · Một ảnh tĩnh phải tham gia đúng thứ tự vẽ, transform, thời gian, mask, matte và blend của scene. Cùng một animation trong JSON, TGS hoặc dotLottie phải cho cùng pixel khi dùng cùng bitmap. Ứng dụng đang dùng vector thuần vẫn giữ đường compile, khóa cache và cách quản lý player hiện tại.

**Quyết định chính** · Dùng bitmap bất biến làm dữ liệu đầu vào của phép vẽ. FastLottie giải quyết tham chiếu và bố trí ảnh. FastVector vẽ hình chữ nhật chứa bitmap. Phần Flutter chuẩn bị và giữ tài nguyên của engine. Giải mã tệp, truyền dữ liệu sang worker và upload lên Flutter đều diễn ra ngoài vòng lặp vẽ.

### Tóm tắt cho người duyệt

| Câu hỏi | Đề xuất |
| --- | --- |
| Người dùng thay đổi gì? | Giữ `FastLottie.asset('assets/anim.lottie')` cho nguồn tự chứa. Widget tự chuẩn bị. Người gọi trực tiếp `player.draw`, `scene.draw` hoặc replay lên Flutter Canvas cần chuẩn bị ảnh trước khi vẽ vector |
| Tại sao cần thay đổi cả bốn package? | [Tách nguồn và scene](#3-mở-nguồn-liên-kết-và-biên-dịch) để giữ được ảnh ZIP. [Dùng chung phép vẽ](#4-bitmap-và-phép-vẽ-dùng-chung) để software, Flutter và renderer tương lai cùng dùng được |
| Điều gì dễ gây hồi quy? | Layer bị loại như null, cache dùng sai ảnh, upload trong lúc paint, bản sao pixel ở nhiều worker và picture giữ tài nguyên sau dispose |
| Điều gì chưa chốt? | Codec có chặn được cấp phát trước decode hay không, cách [gửi dữ liệu](#7-cache-isolate-và-web-worker) trên thiết bị thật, ngân sách bộ nhớ và chi phí build đối với ứng dụng thuần vector |
| Khi nào triển khai? | Theo [sáu PR](#9-trình-tự-triển-khai-đề-xuất), bắt đầu bằng fixture, benchmark và kiểm định codec trước khi công bố interface |

## 1. Phạm vi và bằng chứng

[Đặc tả layer](https://lottie.github.io/lottie-spec/latest/specs/layers/) gắn layer `ty: 2` với asset qua `refId`. [Đặc tả asset](https://lottie.github.io/lottie-spec/latest/specs/assets/) định nghĩa khung `w,h`, tên hoặc data URL `p`, thư mục `u` và cờ nhúng `e`. Khung này giới hạn hình ảnh ngay cả khi kích thước pixel gốc khác kích thước tác giả khai báo.

| Giai đoạn | Đầu vào | Hành vi cần đạt |
| --- | --- | --- |
| M2a | PNG tĩnh trong data URI và trong gói [v1](https://dotlottie.io/spec/1.0/) hoặc [v2](https://dotlottie.io/spec/2.0/) | Vẽ trên Dart headless, Flutter raster, poster, vector và web. Hỗ trợ precomp, alpha, mask, track matte và blend đã có |
| M2b | JPEG, WebP tĩnh và tài nguyên rời do ứng dụng cung cấp | Chỉ bật từng định dạng sau khi đạt kiểm thử màu, giới hạn bộ nhớ và kích thước build. Dùng lại cùng phép vẽ |
| Để sau | GIF/APNG/WebP động, SVG lồng, chuỗi ảnh, theme thay ảnh, font, tải URL tự động | Báo rõ tính năng chưa hỗ trợ. Ảnh động cần thêm quy tắc thời gian và cache riêng |

**Khảo sát cục bộ** trên cây mã ở `331a8d7` cùng thay đổi M1. Quét `layers` ở gốc, trong `assets` và `comps`, đếm theo file, chưa loại bản sao hay nhánh không thể phát. Cả 1.126 animation dưới `test/fixtures`, `example/assets` và `benchmark/fixtures` đều không có `ty: 2`. Ba trong 106 mẫu ở thư mục tham chiếu cục bộ `rlottie-master/example/resource` có ảnh. Bộ này không được quản lý trong Git, CI phải tự tạo fixture nhỏ.

| Mẫu | Quan sát | Hệ quả |
| --- | --- | --- |
| `image_embedded.json`, `image_test.json` | Một ảnh nhúng và một ảnh rời, cùng khung 200 × 300 | Tách nguồn bytes khỏi phép vẽ |
| `29056-nepenthe-illustration.json` | 47 layer ảnh trong precomp, 43 PNG bảng màu, 5 layer có mask, một ID dùng 5 lần | Dùng chung pixel qua precomp và fork. Decode theo asset, tránh làm lại theo layer |
| [image.lottie](https://github.com/LottieFiles/dotlottie-rs/blob/main/dotlottie-rs/assets/animations/dotlottie/v2/image.lottie) | Manifest `1.0`, `u="/images/"`, PNG 1362 × 1362, kèm text và font | Cần mẫu ảnh độc lập. M2 không tự giải quyết lỗi font của file này |

### Chi phí đã đo trước khi chọn codec

Thử riêng [package:image](https://pub.dev/packages/image) 4.13.1 với `archive` 4.6.0, Dart 3.15.0-219.0.dev AOT trên macOS arm64. Đọc JSON và base64 trước khi bấm giờ. Mỗi lượt decode lần lượt từng PNG duy nhất, giữ các buffer đầu ra đến hết lượt. Bỏ 3 lượt làm nóng, lấy 20 lượt, p50 và p95 theo thứ hạng 10 và 19. Đây là thời gian xử lý ảnh, chưa gồm compile, truyền isolate, vẽ hoặc upload.

| Mẫu và cách chuyển | Decode p50 | Decode + chuyển BGRA p50 | Tổng p95 |
| --- | ---: | ---: | ---: |
| 1 PNG 200 × 300, chuyển qua RGBA8 | 0,99 ms | 1,13 ms | 1,57 ms |
| 43 PNG, chuyển qua RGBA8 | 35,73 ms | 171,79 ms | 174,68 ms |
| 43 PNG, nhân alpha trước trên bảng màu rồi tra theo chỉ số | 36,09 ms | 54,59 ms | 58,25 ms |

Mẫu 43 ảnh có SHA-256 `9efd828b55a3088513e0c3a1347bffbed06be54133aaec5c4b01bf341906b7c8`. Tổng 88.716 byte PNG tạo 15.684.772 byte pixel, khoảng 14,96 MiB. So tất cả 3.921.193 pixel của hai cách chuyển, kết quả giống hệt nhau. Có cả PNG chỉ số 1, 4 và 8 bit. Phải mở rộng bảng màu, kể cả độ trong suốt, trước khi coi dữ liệu là RGBA8. Nên giữ cách chuyển phổ thông làm chuẩn và tối ưu riêng ảnh bảng màu sau test.

Thử thêm chương trình tối thiểu `dart compile js -O2 --no-source-maps` rồi `gzip -cn`. Cùng đoạn đọc ZIP, bản chỉ đọc bytes là 70.065 byte, thêm decode PNG và đổi RGBA8 là 95.659 byte, thêm cả JPEG và WebP là 138.297 byte. Đây là mẫu ước lượng ảnh hưởng tree shaking, chưa phải dung lượng tăng của ứng dụng. Đo lại host JS, Wasm, worker và AOT thật trước khi chốt dependency. Không dùng bộ nhận diện tự động kéo mọi codec vào build.

**Đề xuất** · Bắt đầu với bộ giải mã PNG thuần Dart gọi trực tiếp trong module nội bộ của `fastlottie_core`. Một implementation dùng được cả headless và Flutter giúp đối chiếu pixel. Nếu không kiểm soát được cấp phát, thời gian trên thiết bị hoặc kích thước app vector thuần, giữ interface pixel và thay codec hoặc tách gói codec tùy chọn. Chỉ tách khi có số đo. Tránh đưa thư viện giải mã ảnh vào dependency bắt buộc của `fastvector`.

### Các lựa chọn đã cân nhắc

| Cách làm | Điểm thuận lợi | Quyết định |
| --- | --- | --- |
| Đổi mọi đường dẫn ZIP thành data URI | Dễ tái sử dụng API nhận JSON | Loại vì phải ghi lại JSON, tăng dung lượng truyền và mất thông tin entry để chẩn đoán. Nguồn chỉ cần sống đến lúc gắn bitmap |
| Dùng codec của Flutter làm nguồn duy nhất | Có sẵn nhiều định dạng và tạo được `ui.Image` | Loại vì headless cũng phải render. Đọc ngược pixel từ engine để gửi worker thêm một lần chuyển dữ liệu và phụ thuộc nền tảng |
| Raster sẵn cả layer thành ảnh ở kích thước widget | Chi phí phát lại thấp khi cảnh tĩnh | Dùng cache frame hiện có sau compositing. Nếu lưu sớm hơn, mỗi thay đổi transform, mask hoặc DPR có thể buộc tạo bản khác |
| Decode ảnh gốc một lần rồi vẽ qua FastVector | Cùng dữ liệu cho hai backend, tái sử dụng được qua nhiều kích thước | Chọn để thử. Đổi lại cần giới hạn số bản sao CPU và chỉ upload khi thật sự cần Canvas |

## 2. Phân chia công việc giữa các module

```mermaid
flowchart TD
  S["JSON / TGS / dotLottie"] --> O["Mở nguồn và chọn animation"]
  O --> C["Compile scene, liên kết asset và precomp"]
  O --> B["Đọc bytes theo yêu cầu"]
  C --> Q["Danh sách ảnh cần dùng"]
  Q --> B
  B --> D["Kiểm hạn mức, giải mã, chuẩn hóa pixel"]
  D --> T["Bảng bitmap bất biến"]
  C --> R["Scene sẵn sàng + contentKey"]
  T --> R
  R --> A["LottieSoftwareSession / raster worker"]
  R --> V["LottieScene.draw / recorder"]
  A --> K["Phép vẽ bitmap CPU dùng chung"]
  V --> SC["SoftwareVectorCanvas"]
  SC --> K
  V --> FC["FlutterVectorCanvas"]
  T --> U["Chuẩn bị ui.Image theo nhu cầu"]
  U --> FC
  K --> F["Pixel đích hoặc strip đã ghép"]
  FC --> P["Canvas / Picture"]
```

| Module | Sở hữu | Giữ ngoài module |
| --- | --- | --- |
| `fastlottie_core` | Nguồn, quy tắc Lottie, tìm asset, hạn mức decode, liên kết scene, content key, giao thức worker | `dart:ui`, widget, texture |
| `fastvector` | Bitmap bất biến, lệnh vẽ, lấy mẫu và trộn pixel CPU, recording/replay | ZIP, `refId`, codec file, cache animation |
| `fastvector_flutter` | Chuyển pixel chuẩn sang `ui.Image`, ánh xạ bitmap đã chuẩn bị sang Canvas, giải phóng handle | Lịch phát, ID animation, bộ tải mạng |
| `fastlottie` | Khi nào chuẩn bị ảnh, chia sẻ giữa player, hiển thị chờ/lỗi, giới hạn và thu hồi tài nguyên | Thuật toán PNG, phép nội suy pixel |

Một renderer SVG sau này có thể đưa bitmap và hình chữ nhật đích vào FastVector sau khi tự xử lý quy tắc SVG. Không thêm scene graph chung cho SVG và Lottie. Không thêm widget ảnh bên trên hoặc dưới animation vì ảnh có thể nằm giữa hai shape, trong precomp hoặc làm matte.

## 3. Mở nguồn, liên kết và biên dịch

### Giữ một đường nạp cho mọi nguồn

Hiện [decodeLottieBytes](../packages/fastlottie_core/lib/decoding.dart) chỉ trả JSON. Sau khi hàm trả về, [bảng entry ZIP](../packages/fastlottie_core/lib/src/dotlottie/decoder.dart) cũng mất. Nếu tiếp tục dùng kết quả này làm đầu vào duy nhất, compiler không thể đọc ảnh bên cạnh JSON.

- Giữ hành vi công khai của `decodeLottieBytes` và `DotLottieManifest.fromBytes`. Bổ sung hàm nội bộ mở nguồn trả JSON đã chọn và khả năng đọc entry theo tên, có giới hạn. Hàm lấy JSON là một người dùng của cùng hàm mở nguồn. Chỉ duyệt ZIP một lần trong một lần compile.
- Cho [FastLottieComposition.fromBytes](../packages/fastlottie/lib/src/flutter/composition.dart) và [LottieScene.fromBytes](../packages/fastlottie_core/lib/src/renderer/raster_core.dart) gọi cùng module compile của core. Core trả scene hoàn chỉnh và, khi web yêu cầu, JSON sở hữu riêng cho worker. Đặt interface liên package ở một thư viện hẹp như `workers.dart`, tránh import `src/` xuyên package.
- `fromJson`, `compile` và `compileBytes` dùng chung quy tắc ảnh nhúng. `compileBytes` vẫn nhận UTF-8 JSON. Người dùng tách JSON từ ZIP bằng tay sẽ mất ảnh rời. Nêu rõ trong hướng dẫn dùng trực tiếp bytes gốc.
- Giữ [streaming compiler](../packages/fastlottie_core/lib/src/scene/streaming_compiler.dart) cho vector. Khi gặp `ty: 2`, dùng compiler đầy đủ như đường fallback hiện có. Không quét chuỗi tìm `"ty":2`, không serialize lại cả JSON để chèn base64. Scene vector thuần không tạo bảng bitmap, không chạy codec và không đổi wire format.

### Một lần compile, hai bước nội bộ

1. **Liên kết cấu trúc.** [Compiler](../packages/fastlottie_core/lib/src/scene/compiler.dart) kiểm tra loại asset, ID và kích thước, dựng layer với chỉ số ảnh tạm. Dùng cùng bảng asset ở mọi precomp. Phát hiện ID tham chiếu mơ hồ, thiếu `refId`, trỏ nhầm precomp và vòng lặp. Giữ giới hạn độ sâu và số lệnh. Sau khi liên kết parent, matte và loại nội dung ẩn, duyệt các nhánh có thể vẽ để lấy tập ảnh cần thiết. Tính cả matte source và precomp lồng nhau, dùng tập đã thăm. Layer ẩn vẫn được kiểm tra cấu trúc và có thể điều khiển con, không cần đọc pixel đã loại bỏ.
2. **Gắn tài nguyên.** Mỗi tham chiếu giữ `assetId`, đường dẫn JSON và khung tác giả. Đọc các ảnh cần thiết, kiểm tra header và dự trù bộ nhớ trước khi decode. Chỉ công bố scene khi mọi bitmap bắt buộc đã sẵn sàng và hash đã xác định. Nếu thất bại, bỏ toàn bộ trạng thái tạm. Không để scene thiếu pixel lọt vào cache. Đóng nguồn và bỏ tham chiếu tới ZIP, chuỗi base64 và buffer tạm ngay khi xong. Web có thể giữ JSON gốc chứa base64, cần tính riêng chi phí này.

Kết quả là scene chỉ đọc với **bảng bitmap dùng chung** và chỉ số cố định ở mỗi layer. Giữ bảng trên scene gốc, truyền qua ngữ cảnh vẽ cho các precomp. Không để từng layer giữ bản sao pixel, closure đọc file, con trỏ FFI hay handle Flutter. [Fork](../packages/fastlottie_core/lib/src/scene/fork.dart) và các bản sao theo `VectorPathFactory` dùng chung bảng trong một isolate. Kiểu nội bộ chưa gắn đủ ảnh không được có `draw`, `fork` hay `contentKey` công khai.

### Quy tắc tìm ảnh

| Nguồn | Quy tắc |
| --- | --- |
| `p` là data URI | Nhận `data:image/png;base64,...` trong M2a, kể cả thiếu `e`. Nếu `e=1` mà dữ liệu là đường dẫn thì báo lỗi. Kiểm giới hạn trước base64 và đối chiếu MIME với chữ ký |
| ZIP | Ghép `u` và `p` theo đoạn đường dẫn, tra chính xác trong `images/` của v1 hoặc `i/` của v2. Chấp nhận `i/x.png`, `u="i/"` + `p="x.png"` và tên trần trong thư mục ảnh. Bỏ đúng một dấu `/` đầu chỉ trước tên thư mục ảnh hợp lệ như `/images/`. Tôn trọng thư mục con và chữ hoa/thường |
| JSON hoặc TGS có file rời | M2a báo cần dữ liệu ngoài. M2b cho phép ứng dụng cấp tập bytes bất biến theo ID, lấy snapshot trước khi đưa vào compile pool. Không tự suy ra file bên cạnh, URL, credential hoặc AssetBundle |
| URL, đường dẫn ngoài phạm vi | Từ chối scheme, host, ổ đĩa, `..`, dấu gạch chéo ngược, NUL và tên trùng. Không giải mã percent-encoding để tìm đường khác, không dò toàn ZIP theo basename, không mở ZIP lồng |

M2b nên cung cấp dữ liệu rời bằng tham số của **nguồn**. Đừng đưa callback, byte array hoặc `ImageProvider` vào `FastLottieOptions`. Với dữ liệu ngoài, không gộp tác vụ compile nếu danh tính tài nguyên khác hoặc chưa biết. Việc chia sẻ tải ZIP gốc theo URI + headers vẫn độc lập. Mọi thay thế ảnh tạo composition mới để không thay đổi scene đang được dùng.

### Hạn mức và lỗi

Các con số dưới đây là điểm khởi đầu để thử tải, cần chốt sau khi chạy trên thiết bị. Giữ giới hạn M1 cho ZIP, manifest và JSON. Dùng cùng chính sách với sync, async, headless và Flutter.

| Phạm vi | Mức thử | Cách thực thi |
| --- | ---: | --- |
| Một composition | 128 ID ảnh cần dùng, 16 MiB dữ liệu ảnh nén cộng dồn | Tính byte thực đọc từ ZIP hoặc base64. Cùng entry chỉ đọc một lần. Các entry khác nhau có cùng nội dung vẫn tính chi phí đọc |
| Một bitmap | 4.096 mỗi chiều, tối đa 4.194.304 pixel | Xác thực kích thước trong header trước khi cấp phát, kiểm lại kết quả codec. So sánh bằng phép chia trước khi nhân |
| Pixel giữ lại của một composition | 32 MiB | Tính một lần cho mỗi bitmap duy nhất. Cùng ID có nhiều layer chỉ tăng số lệnh |
| Bộ nhớ tạm decode | Thử 16 MiB ngoài pixel cuối, xử lý tuần tự | Tính cả dữ liệu sau inflate, palette, scanline, metadata nén và buffer đổi định dạng. Nếu codec không giới hạn được thì chưa đạt điều kiện nhận nguồn không tin cậy |

Xác thực PNG ở đầu vào, kể cả kích thước chunk, độ sâu màu, palette, alpha, CRC và dấu hiệu ảnh động. Kiểm chứng codec có giới hạn thực khi inflate và đọc metadata, không chỉ kiểm `w × h`. M2a ưu tiên PNG tĩnh 8 bit và PNG bảng màu 1/2/4/8 bit. Với profile màu, interlace hay 16 bit chưa được kiểm chứng, báo giới hạn cụ thể thay vì tự hạ chất lượng. Dùng vùng màu sRGB nhất quán giữa các backend.

Kiểm tra mã [image 4.13.1](https://pub.dev/packages/image/versions/4.13.1) cho thấy `PngDecoder(maxPixels: ...)` kiểm số pixel và đọc từng dòng, nhưng vẫn ghép các khối `IDAT` vào một buffer và tạo ảnh trung gian. Riêng RGBA8 ở ngưỡng 4.194.304 pixel đã cần **16 MiB** cho ảnh trung gian. Vì thế hai giới hạn pixel và bộ nhớ tạm trong bảng không thể đồng thời đạt ở mọi đầu vào bằng cách chuyển đổi phổ thông. Trước decode phải cộng phần đỉnh dự kiến của các buffer sống cùng lúc, giảm kích thước tối đa được nhận nếu cần. Nếu không chứng minh được giới hạn thì thử codec ghi trực tiếp vào đích theo dòng.

Trong mẫu 43 PNG, cả 43 đều có `sRGB`, `gAMA=45455`, `tRNS` và `zTXt`. Dùng mẫu này để kiểm tra hai trường hợp dễ bỏ sót. Chấp nhận khai báo màu sRGB tương thích mà không hiệu chỉnh gamma hai lần. Bỏ qua nội dung text nén sau khi kiểm tra cấu trúc và CRC, không giải nén metadata không cần cho pixel. Giới hạn cả số chunk và tổng byte metadata trước khi giao cho codec. Kiểm tra riêng ảnh có nhiều `IDAT` và PNG có dữ liệu giải nén dư.

- Sai cấu trúc, thiếu ảnh bắt buộc hoặc dữ liệu hỏng báo `FormatException` với đường dẫn layer, asset và tên entry rút gọn. Định dạng hay tổ hợp chưa hỗ trợ báo `UnsupportedLottieException`. Cả strict và lenient đều không được bỏ qua nội dung nhìn thấy hoặc matte. Không đưa base64, token hay URL đầy đủ vào lỗi.
- Phân biệt lỗi vượt hạn mức, thiếu dữ liệu do người gọi và nguồn hỏng. [Network loader](../packages/fastlottie_core/lib/src/network/network_loader.dart) hiện tải lại khi bắt `FormatException`, bao gồm cả `UnsupportedLottieException`. Chỉ thử tải lại một lần khi có bằng chứng cache nguồn hỏng. Giữ cơ chế khôi phục cache cũ. Không retry tự động với lỗi tính năng, ngân sách hay thiếu ID.
- Token hủy được kiểm trước khi đọc, giữa các ảnh và trước lúc publish. Tác vụ đồng bộ đang chạy không mặc nhiên bị ngắt bởi hủy Future. Hủy kết quả muộn và hoàn trả mọi reservation. Nếu cần hủy giữa chừng trên isolate, đo rồi bổ sung tín hiệu tương tự cancel slot của raster worker.

## 4. Bitmap và phép vẽ dùng chung

[PixelBufferSurface](../packages/fastvector/lib/src/software/pixel_buffer_surface.dart) là đích ghi có vòng đời riêng. Đề xuất kiểu nguồn `VectorBitmap` bất biến, kích thước nguyên dương, các hàng liên tiếp và không có padding. Mỗi pixel là số `0xAARRGGBB` đã nhân alpha, bytes truyền trên dây theo thứ tự BGRA8 little-endian. Kiểm tra rõ thứ tự byte trên JS, Wasm và native. [PixelFormat của Flutter](https://api.flutter.dev/flutter/dart-ui/PixelFormat.html) cũng yêu cầu alpha đã nhân trước cho BGRA8888.

- Chuyển một lần khi nạp. Với màu thẳng, `c' = (c × a + 127) ~/ 255`. Nếu alpha bằng 0 thì RGB bằng 0. Không nhân lại với dữ liệu đã premultiply. Không dùng trực tiếp `Color32` vì nó lưu alpha thẳng.
- Factory công khai phải sao chép dữ liệu có thể bị người gọi sửa. Chỉ nhận quyền sở hữu trực tiếp khi chứng minh không còn alias có thể ghi. Không để lộ view có thể lấy lại buffer ghi. Để tránh thêm một bản sao, thử factory của FastVector tự cấp phát và lấy màu từ nguồn chỉ trong thời gian khởi tạo. Đo chi phí trước khi quyết định.
- Cho phép đọc kích thước, số byte, digest đã tính một lần và xuất **bản sao** bytes cho cầu nối Flutter hoặc worker. Không dùng `NativePixelBuffer` làm dữ liệu bền của template. Hạn dùng bộ nhớ tạm của renderer kết thúc sau lần vẽ.

### Interface đề xuất

Không thêm phương thức bắt buộc vào [VectorCanvas](../packages/fastvector/lib/src/backend/vector_canvas.dart) vì bên thứ ba có thể đang `implements` interface này. Thêm interface nhỏ, có thể kiểm tra trước khi vẽ. Tên minh họa dưới đây chưa phải cam kết phát hành.

```dart
abstract interface class BitmapCanvas implements VectorCanvas {
  /// Throws before drawing if any bitmap is unavailable on this target.
  void checkBitmaps(Iterable<VectorBitmap> bitmaps);

  void drawBitmap(
    VectorBitmap bitmap,
    Rect2D destination, {
    int opacity = 255,
  });
}
```

M2 dùng toàn bộ ảnh nguồn, lọc song tuyến tính, `srcOver` và trạng thái transform, clip, saveLayer của canvas. Opacity trong 0..255. Các blend khác áp dụng tại lớp bao hiện có. Chưa cần crop nguồn, shader pattern, atlas hay tham số riêng Lottie. Khi thêm tính năng thay đổi phép lấy mẫu phải xét cả namespace cache.

- [SoftwareVectorCanvas](../packages/fastvector/lib/src/software/software_backend.dart) thực thi trực tiếp. [VectorCommandRecorder](../packages/fastvector/lib/src/backend/recording_canvas.dart) ghi tham chiếu bất biến, rect và opacity. Danh sách bitmap cần thiết đi kèm recording để Flutter chuẩn bị trước replay. `clear` và `dispose` thả tham chiếu.
- [FlutterVectorCanvas](../packages/fastvector_flutter/lib/src/flutter_canvas.dart) có biến thể được tạo với bảng ảnh đã sẵn sàng. Kiểm tra cả khả năng vẽ và đủ tài nguyên trước lệnh đầu tiên của `LottieScene.draw` hoặc `replay`. Canvas cũ tiếp tục vẽ scene vector. Với canvas thiếu khả năng, báo lỗi có hướng dẫn chuyển sang software hoặc chuẩn bị ảnh. Không vẽ dở dang rồi mới phát hiện lỗi.
- `checkBitmaps` nhận tập bất biến đã loại trùng. Với Flutter, xác thực cả tập lúc chuẩn bị và dùng identity của tập cùng quyền sử dụng còn hiệu lực để kiểm nhanh khi vẽ. Khi replay lên một bảng chứa nhiều ảnh hơn, kiểm từng phần tử lần đầu. Software và recorder đã có pixel CPU nên không cần duyệt lại. Tránh lặp việc kiểm tra ở precomp hoặc mỗi frame.
- Cả hai nhánh CPU dùng **một kernel trong fastvector**. Phép vẽ FastLottie chuyên biệt nhận trực tiếp đích, stride, gốc vùng scratch, clip, coverage, ma trận, alpha và bitmap. Canvas chung chuyển trạng thái của nó sang cùng kernel. Không chuyển mỗi frame thành display list trung gian.

### Từ khung tác giả đến pixel đích

1. `w,h` của asset phải hữu hạn và dương. Chọn cách căn giữa và giữ tỉ lệ mà [đặc tả asset](https://lottie.github.io/lottie-spec/latest/specs/assets/) khuyến nghị. Với ảnh `W × H`, đặt `s = min(w/W, h/H)`, rect cục bộ rộng `W·s`, cao `H·s`, gốc `((w-W·s)/2, (h-H·s)/2)`. Ví dụ ảnh 400 × 200 trong khung 100 × 100 vẽ vào `(0,25)–(100,75)`. Phần còn lại trong suốt. Anchor và mask giữ hệ tọa độ layer, không dịch theo mép ảnh đã căn.
2. Áp dụng thứ tự transform layer, parent, precomp và viewport đã có. Không nhân DPR thêm lần nữa. Đưa bốn góc rect qua ma trận để lấy vùng bao, cắt với clip và đích. Tọa độ nguồn tính từ pixel center `(x+0.5, y+0.5)` qua [Affine2D.inverse](../packages/fastvector/lib/src/core/primitives.dart). Nếu ma trận suy biến thì không vẽ. Từ điểm local `q`, lấy `u=(qx-left)·W/dstWidth-0.5`, tương tự với `v`.
3. Dùng coverage của tứ giác đã biến đổi, kể cả xoay, skew, phản chiếu và mép lẻ. Clamp chỉ số tap ở mép trong trước nội suy trên BGRA đã nhân alpha. Ngoài tứ giác là trong suốt. Không phủ toàn bộ hình chữ nhật bao khi xoay. Chỉ áp dụng alpha layer, coverage cạnh và mask mỗi thứ một lần. Ghi đúng `(y-originY)·stride + x-originX`. Không sửa pixel padding.
4. Flutter dùng [Canvas.drawImageRect](https://api.flutter.dev/flutter/dart-ui/Canvas/drawImageRect.html) với toàn ảnh, rect cục bộ và `FilterQuality.low` để đối chiếu. Thử thêm phóng nhỏ mạnh, fractional offset và nền tương phản. Chỉ tối ưu trường hợp 1:1, opaque, dịch nguyên bằng copy hàng khi không còn clip mềm hay blend đặc biệt. Chưa thêm SIMD/C/Wasm riêng trước khi có profile.

## 5. Đưa layer ảnh vào scene

Thay cặp điều kiện suy đoán có nội dung bằng một quy ước duy nhất ở [_Layer](../packages/fastlottie_core/lib/src/scene/scene.dart). Mỗi layer có tối đa một nội dung là group, precomp hoặc ảnh. Null layer không có nội dung. Ưu tiên một trường nội dung có kiểu phân biệt, với getter chuyên biệt cho đường nhanh hiện hữu. So bộ nhớ và tốc độ truy cập trên vector thuần trước khi chốt bố trí. Không bọc ảnh trong shape giả vì `_Group` đồng thời là nguồn path cho trim, merge và style.

| Điểm cần thay đổi | Điều kiện cần kiểm thử |
| --- | --- |
| `_Layer.hasContent`, `visible`, `stripHiddenContent`, `isStaticInRange`, `_localContentBounds` | Ảnh hiện trong `[ip, op)`. Ảnh tĩnh có thể nằm trong layer chuyển động. Bounds lấy từ rect đã căn. Parent ẩn vẫn truyền transform cho con |
| [Flat scene](../packages/fastlottie_core/lib/src/scene/flat_scene.dart) và [scene census](../packages/fastlottie_core/lib/src/scene/scene_census.dart) | Ban đầu đi qua `_opLayerComplex` trên cả hai đường vẽ. Không bị loại là null hay bị gộp vào batch shape. Chỉ thêm opcode riêng khi cần |
| [Frame changes](../packages/fastlottie_core/lib/src/scene/frame_changes.dart) và fork | Tính cả parent động, opacity, mask, matte source, khoảng hiển thị, time remap và stretch âm. Không đánh dấu mọi frame thay đổi chỉ vì có ảnh |
| Canvas | Gom việc phát nội dung về một nơi dùng chung cho nhánh không transform, nhánh thường, `_drawWithComplexCanvasMasks` và `_drawContent`. Dùng lại isolation và clipping của precomp |
| [Software scene](../packages/fastlottie_core/lib/src/renderer/software_scene.dart) | Thêm nhánh ảnh trong `_renderLayerInto` sau tính mask và chọn đích scratch. Đi qua `_flushTilesMidFrame` khi trộn với lệnh tile. Dùng đúng `renderOx/Oy`, stride, mask và blend của đích hiện hành |
| [Raster workspace](../packages/fastlottie_core/lib/src/renderer/raster_workspace.dart) | Bản đầu tắt tái dùng tile giữa các frame cho scene có bitmap nếu chưa chứng minh được lớp nền đúng. Vẫn dùng cache frame hoàn chỉnh khi `sameSourceSample` đúng. Kiểm tra di chuyển khỏi vị trí cũ không để lại vệt |

Giữ ngữ nghĩa hiện hành của layer opacity và parent. Ảnh có thể là nguồn hoặc đích của matte alpha/luma, kể cả đảo. Luma lấy từ RGB đã nhân alpha theo [compositor](../packages/fastvector/lib/src/software/compositing.dart). Thử mask có nhiều mức opacity và blend nền trong precomp cô lập. `Set Matte` vốn giới hạn ở shape, không tự mở rộng. Đối với Fill, Inner Shadow và tổ hợp effect chưa có test, chặn rõ tại compiler đến khi hai backend đạt cùng kết quả.

## 6. Chuẩn bị, quyền sở hữu và bộ nhớ

### Flutter

[FastLottiePlayer.draw](../packages/fastlottie/lib/src/flutter/player.dart) là hàm đồng bộ. [Chuyển pixel sang ảnh Flutter](https://api.flutter.dev/flutter/dart-ui/decodeImageFromPixels.html) hoàn thành qua callback. Mở rộng [FlutterPixelBridge](../packages/fastvector_flutter/lib/src/pixel_bridge.dart) để nhận bitmap, dùng lại đường native và web hiện có, tránh cấp phát thêm một `PixelBufferSurface` chỉ để chuyển kiểu. Không gắn `ui.Image` vào composition, không buộc mọi người dùng phải thêm `composition.dispose()`.

| Người dùng | Hành vi đề xuất |
| --- | --- |
| `FastLottie.asset/bytes/network` | Cú pháp M1 không đổi. Nguồn tự chứa tự chọn và giải mã ảnh. Duy trì placeholder khi chờ vector, chuyển lỗi chuẩn bị vào `errorBuilder` và hỗ trợ retry |
| `FastLottie(composition: ...)`, `FastLottieView` | Dùng cùng trạng thái player. Khi chờ, giữ layout, chưa bắt đầu clock nội bộ. Controller ngoài tiếp tục chạy, khi sẵn sàng đọc progress mới nhất. Cần kênh báo lỗi cho widget trực tiếp, tránh chờ vô hạn |
| Player do ứng dụng quản lý | Đề xuất `await player.prepareImages()` cho vector, gọi nhiều lần cùng một Future đang chạy. `draw` trước khi sẵn sàng báo `StateError` có hướng dẫn. Player thuần vector không cần gọi. `prepareRaster()` hiện tự vẽ qua Canvas nên phải chờ bước này |
| Raster mặc định và poster | Chỉ dùng bitmap CPU ở worker, upload strip cuối. Khi thiếu strip, dùng `coldFallback` hoặc placeholder. Không tự tạo texture nguồn chỉ vì `allowUiVectorFallback` mặc định bật. Nếu raster thất bại và được phép fallback, chuẩn bị vector một lần rồi invalidate |
| Headless | Khi compile thành công, `LottieSoftwareSession.renderFrame` dùng được ngay. Khi vẽ qua Flutter adapter bên ngoài player, cho phép chuẩn bị từ danh sách bitmap của scene hoặc recorder |

### Tránh chờ vô hạn khi chưa có frame

Tách trạng thái **nguồn** (đang compile, thành công, lỗi), **strip** (theo kích thước và frame yêu cầu) và **ảnh Canvas** (chưa cần, đang upload, dùng được, lỗi, đã trả). Một player có thể đang chờ strip mới trong khi ảnh Canvas vẫn sẵn sàng. Đổi kích thước chỉ làm mất hiệu lực yêu cầu strip cũ. Đổi composition mới làm mất hiệu lực cả ba.

[Raster coordinator](../packages/fastlottie/lib/src/flutter/raster_coordinator.dart) hiện trả cùng kết quả `(null, null, 0)` cho nhiều trường hợp. Cần phân biệt nguyên nhân nội bộ để tránh chờ một strip không bao giờ được tạo. Khi không còn ảnh nào để hiển thị, áp dụng bảng sau cho scene có bitmap.

| Kết quả | Xử lý |
| --- | --- |
| Có strip hợp lệ hoặc slot cũ cùng entry | Dùng như hiện tại. Strip trong suốt là kết quả hợp lệ, kết thúc chờ |
| Đang chờ worker hoặc upload strip | Dùng `coldFallback` hoặc placeholder. Giữ leaf render trong layout để nó tiếp tục yêu cầu strip và nhận invalidate |
| Tạm ngừng yêu cầu do ẩn hoặc `requestRaster=false` | Không khởi động upload hay báo lỗi. Thử lại khi được phép phát |
| Cache tắt, không nhận được entry hoặc worker báo lỗi cuối cùng | Nếu cho phép fallback thì lên lịch chuẩn bị Canvas ngoài paint một lần. Nếu cấm fallback, báo trạng thái không thể hiển thị và cho phép thử lại khi cấu hình, kích thước hoặc ngân sách thay đổi |
| Upload Canvas lỗi | Trả quyền sử dụng đã lấy, báo lỗi đúng player. Retry bước chuẩn bị từ composition còn sống, tránh tải lại ZIP |

Hiện [source widget](../packages/fastlottie/lib/src/flutter/source_widget.dart) chỉ nhận lỗi lúc nạp. Đề xuất chuyển tiếp hai builder xuống widget phát và cho [FastLottieView](../packages/fastlottie/lib/src/flutter/widget.dart) nhận cùng hai tham số tùy chọn. Thông báo đổi trạng thái ngoài pha paint, giữ nguyên kích thước và semantics. Với controller nội bộ, yêu cầu frame đầu qua layout/prewarm ở progress 0 ngay khi có kích thước, chỉ chạy clock khi có thể vẽ. Không chặn clock chung của các player khác. Player dùng clock chung đọc mẫu hiện tại khi tham gia. Khi đổi ID, tuyệt đối không hiển thị strip hoặc placeholder lấy từ ID trước.

Dùng cùng generation với yêu cầu tải và vòng đời player. Đổi nguồn, ID, mode hoặc hủy trong lúc chuẩn bị phải vô hiệu hóa kết quả cũ. Không đặt `await` trong `paint`. Chỉ thông báo lại khi toàn bộ tập ảnh sẵn sàng hoặc có lỗi. Kiểm tra mọi nhánh vẽ trực tiếp, ghi picture, `prepareRaster`, fallback, prewarm, hidden, reduced motion và subframe khi `useFrameRate=false` bỏ qua cache raster. Nếu người gọi yêu cầu vẽ subframe bằng API đồng bộ, yêu cầu chuẩn bị ảnh trước như vector.

### Ai giữ gì

| Tài nguyên | Chủ sở hữu | Khi giải phóng |
| --- | --- | --- |
| Bytes nguồn, bảng ZIP, bộ nhớ codec | Một tác vụ compile | Sau khi gắn ảnh, lỗi hoặc hủy. Disk cache chỉ giữ bytes nguồn theo chính sách hiện có |
| Bitmap CPU bất biến | Composition/scene, fork và recording còn sống cùng tham chiếu | GC khi hết tham chiếu. Không dùng finalizer để bảo đảm hạn mức. Bộ nhớ do ứng dụng giữ trực tiếp nằm ngoài ngân sách cache |
| Bitmap của worker | Một lần đăng ký scene tại một worker | Thay thế, đủ frame, eviction, clear, lỗi hoặc shutdown, cùng `ws.releaseScene` |
| `ui.Image` nguồn | Kho ảnh có giới hạn trong Flutter, theo identity của pixel. Player và picture giữ quyền sử dụng khi cần | Sau khi tham chiếu cuối hết hạn và qua thời điểm paint, dùng hàng đợi giải phóng như [raster cache](../packages/fastlottie/lib/src/flutter/raster_cache.dart) |
| Picture và strip đã ghép | [Picture cache](../packages/fastlottie/lib/src/flutter/picture_cache.dart), player hoặc raster cache | Picture giữ ảnh phải tính vào ngân sách ngay cả khi player đã rời UI. Strip độc lập với ảnh nguồn sau khi ghép |

Kho Flutter gộp các upload trùng còn chạy. Một người dùng hủy không hủy ảnh mà người khác đang chờ. Từng người nhận handle riêng phải tuân thủ [quy tắc clone/dispose của Flutter](https://api.flutter.dev/flutter/dart-ui/Image/clone.html). Khi chưa có cơ chế tính chi phí ảnh giữ bởi picture, bỏ qua lưu picture lâu dài cho scene ảnh và vẽ trực tiếp với bitmap đã chuẩn bị. Vẫn cho phép `prepareRaster` tạo picture tạm có thời hạn xác định.

### Dự trù toàn hệ thống

[Raster cache](../packages/fastlottie/lib/src/flutter/raster_cache.dart) đã giới hạn texture strip và dữ liệu nén. Giới hạn số scene trong worker và số lệnh trong picture cache chưa chặn được bộ nhớ bitmap. Ví dụ 14,96 MiB ở host + 2 worker + 1 bản cho Canvas có thể chiếm khoảng **59,8 MiB** chỉ cho ảnh nguồn, trước buffer tạm, strip và chi phí engine. 24 scene khác nhau cùng cỡ tại một worker có thể gần 359 MiB.

- Tách thống kê byte của nguồn, decode đang chạy, bitmap CPU ở host, bản sao đang gửi, bitmap ở mỗi worker, upload đang chờ, ảnh Flutter đang được dùng, ảnh chờ dispose và strip cuối. Đếm bitmap dùng chung một lần trong cùng miền bộ nhớ. Không cộng lặp handle clone. RSS và GPU thực tế cần đo riêng.
- Thử ngân sách tổng 64 MiB cho bản sao bitmap của **cả pool** và 32 MiB cho ảnh nguồn Flutter, độc lập với giới hạn strip. Ưu tiên xếp cùng `contentKey` vào cùng worker dù kích thước render khác. Đặt trước số byte khi gửi, chuyển sang byte thường trú khi worker xác nhận và trả lại nếu hủy. Bản đang dùng được giữ đến hết lệnh.
- Khi thiếu chỗ, bỏ prewarm, loại LRU không dùng, giảm concurrency và xếp hàng có giới hạn. Nếu một yêu cầu không bao giờ vừa, trả lỗi ngân sách có số byte cần thiết, không lặp retry. Không tự đổi DPR để giải quyết bitmap nguồn lớn. Chỉ nạp bản giảm độ phân giải sau khi có chính sách chất lượng và khóa cache tương ứng.
- M2a giới hạn chia sẻ CPU trong cùng composition và các fork. 24 player giữ một composition dùng chung một bảng. 24 lần compile độc lập có thể tạo 24 bảng. Khuyến nghị chia sẻ composition và đo trường hợp xấu này trước khi quyết định thêm cache CPU liên composition có giới hạn.

## 7. Cache, isolate và web worker

### Khóa cache theo kết quả hiển thị

- Tính digest một lần khi tạo bitmap từ kích thước pixel, phiên bản biểu diễn và bytes BGRA chuẩn, bỏ padding. Ưu tiên SHA-256 làm định danh nội dung, đo chi phí trên thiết bị. Có thể gộp bytes nén trùng trong một lần compile trước decode bằng digest kèm đối chiếu bytes. Tránh dùng `hashCode` của đối tượng Dart hay tên file làm định danh pixel.
- Ở [content_key.dart](../packages/fastlottie_core/lib/src/scene/content_key.dart), thêm cờ nội dung ảnh, digest bitmap, khung tác giả, quy tắc fit và phiên bản lấy mẫu ở chính layer sử dụng. Không hash thứ tự bảng, chỉ số tạm, entry không dùng, URL, ID animation hay thời gian ZIP. Đảo hai ảnh ở hai layer phải đổi key. Cùng bitmap với khung khác cũng phải đổi key.
- Giữ nguyên mọi bit của khóa scene không có ảnh, kể cả precomp. Không cần vô hiệu hóa toàn bộ `.flcache` của vector ở lần bổ sung đầu nếu chỉ scene mới thay đổi. Khi đổi kết quả pixel của scene đã phát hành, đổi phiên bản tương ứng theo [rasterSemanticsVersion](../packages/fastlottie_core/lib/src/renderer/raster_core.dart). Chạy bộ kiểm thử khóa giữa map, bytes, isolate, JS và Wasm.
- Giữ nguyên cache nguồn và chính sách có thể đọc strip từ disk trước khi đăng ký scene. Cache nguồn hợp lệ vẫn có thể không phát được một animation. M2a chấp nhận phải chuẩn bị bitmap trước khi biết khóa chính xác. Không tuyên bố cache frame loại bỏ chi phí decode ảnh lúc nạp lại.

### Truyền dữ liệu

| Đường đi | Thiết kế đề xuất |
| --- | --- |
| Native compile pool → host | [Pool hiện tại](../packages/fastlottie_core/lib/src/platform/compile_pool_io.dart) gửi kết quả qua port. Tách scene có chỉ số khỏi bảng pixel khi truyền, kèm mô tả kích thước, digest và một payload đóng gói. Gắn lại đúng một lần phía nhận. Nếu dùng `TransferableTypedData`, đo cả chi phí tạo payload và đỉnh bộ nhớ |
| Host → native raster worker | Gửi scene không kèm pixel trong object graph và bảng bitmap riêng khi cần đăng ký. Tránh gửi cả bảng trong scene rồi gửi thêm payload. Worker inline chỉ cần fork và dùng chung bảng. Giới hạn số byte in-flight trước khi đóng gói |
| Host → browser worker | Giữ JSON đã chọn của M1. Với scene có ảnh, thêm lệnh đăng ký riêng kèm metadata và buffer pixel. Worker biên dịch lại cấu trúc từ JSON rồi gắn bảng theo ID đã kiểm, bỏ qua decode ảnh. Không chuyển cả ZIP, không detach buffer gốc và không truyền `ui.Image` |
| Web không có worker tương thích | Dùng đường inline đã có, ghi chẩn đoán. Cần đo thời gian compile và decode ban đầu ngay cả khi raster worker hoạt động vì [compile pool web](../packages/fastlottie_core/lib/src/platform/compile_pool_stub.dart) hiện chạy inline |

[SendPort.send](https://api.dart.dev/dart-isolate/SendPort/send.html) có thể sao chép đồ thị đối tượng. [TransferableTypedData](https://api.dart.dev/dart-isolate/TransferableTypedData-class.html) chuyển nhanh nhưng khởi tạo tốn công tuyến tính theo byte. **Điểm cần chứng minh trước khi chọn cách truyền** là độ trễ trên UI. Đối chiếu hai phương án cho cùng mẫu lớn.

| Phương án | Lợi thế | Rủi ro |
| --- | --- | --- |
| Gửi pixel chuẩn một lần mỗi đăng ký, ưu tiên thử trước | Một lần decode, cùng pixel, worker không cần codec | Đóng gói 15 MiB trên UI có thể vượt ngân sách frame. Cần đo eviction và đăng ký lại |
| Gửi ảnh nén đã chọn, decode tại worker | Ít byte đi qua UI và ít dữ liệu chờ gửi | Lặp lại decode, tăng kích thước worker, phải kiểm digest pixel và đảm bảo cùng codec |

**Đo riêng chi phí gửi trên macOS arm64.** Dart AOT, một isolate nhận, một buffer liên tiếp đã khởi tạo, chờ phản hồi trước mỗi lượt. Bỏ 5 lượt đầu, 40 lượt đo. Đồng hồ phía gửi tính cả `TransferableTypedData.fromList` khi có, dừng ngay khi `send` trả về. Bên nhận materialize nếu cần và đọc hai đầu buffer. Chưa gồm scene, ghép nhiều buffer, decode, frame hay Flutter.

| Payload giả lập | Gửi Uint8List p50 / p95 | Tạo và gửi TransferableTypedData p50 / p95 |
| --- | ---: | ---: |
| 88.716 byte, tương ứng 43 PNG nén | 12 / 47 µs | 13 / 60 µs |
| 240.000 byte, một ảnh 200 × 300 | 17 / 49 µs | 20 / 58 µs |
| 15.684.772 byte, pixel của 43 ảnh | 1.206 / 2.118 µs | 396 / 1.059 µs |

Với buffer lớn, gửi thẳng đã vượt mục tiêu thử 2 ms ở p95 ngay trên desktop. Đo tiếp với 43 buffer có kích thước đúng theo từng ảnh của mẫu, điền cùng một giá trị, cùng quy trình như trên. Chạy hai lượt cho từng cách, số dưới đây là p50 / p95 của phía gửi tính bằng µs.

| Đầu vào của `TransferableTypedData.fromList` | Lượt 1 | Lượt 2 |
| --- | ---: | ---: |
| Danh sách buffer gốc | 374 / 1.354 | 310 / 423 |
| Danh sách view chỉ đọc đã tạo sẵn | 304 / 365 | 280 / 362 |
| Tạo bản sao từng buffer rồi mới đóng gói | 1.365 / 1.622 | 1.329 / 1.463 |

Ưu tiên thử đóng gói trực tiếp từ các view nội bộ chỉ đọc. Đoạn đo chưa tính chi phí tạo view hay xác thực pixel. Để giữ hợp đồng bất biến, FastVector có thể cung cấp hàm đóng gói theo nền tảng, không trả bộ nhớ gốc cho người gọi. Vẫn tính một bản sao do tạo `TransferableTypedData`. Không suy ra view nhanh hơn buffer gốc từ hai lượt này. Cần so thêm trên mobile với thời gian decode lại ở mỗi worker và chi phí lưu bản nén trên host.

Nếu cả hai đều không đạt, thử gửi trực tiếp từ compile isolate sang worker giữ scene, có cơ chế phục hồi khi worker mất. Không thêm giao thức này trước số đo. Trên web, nếu decode ảnh chặn UI, chuyển tác vụ chuẩn bị ảnh lớn sang worker có khả năng decode riêng hoặc giới hạn rõ phạm vi web. Chia nhỏ theo ảnh chỉ giúp khi từng ảnh cũng đủ nhanh.

### Tính tương thích và phục hồi

1. [Giao thức web](../packages/fastlottie_core/lib/src/worker/raster_web_protocol.dart) hiện chỉ chuyển trường phẳng và typed arrays. Thêm bit khả năng ở phần cuối `workerReady`, coi worker cũ thiếu bit là không hỗ trợ. Kiểm tra trước khi gửi cả hàng chờ khởi động. Giữ opcode cũ với vector. Tránh xung đột opcode 7 dành cho lenient.
2. Gói đăng ký ảnh gồm phiên bản, `contentKey`, JSON, tùy chọn compile, bảng liên kết ID → vị trí, mô tả bitmap duy nhất và payload. Xác thực tổng length, offset, giới hạn, ID thiếu/trùng, phiên bản và key trước khi đưa vào bảng scene. Với JS chuyển bản sao riêng vì buffer transfer có thể bị detach. Kiểm tra riêng dart2wasm.
3. [Worker pool](../packages/fastlottie_core/lib/src/worker/worker_pool.dart) hiện có đường `repSceneMissing` và thử lại một lần. Giữ giới hạn đó. Phân biệt worker cũ, scene bị thu hồi, lỗi decode và lỗi ngân sách. Khi worker mất hoặc restart, xóa reservation và thông tin đăng ký theo thế hệ. Không để completion cũ gắn ảnh vào scene mới.
4. [Raster worker](../packages/fastlottie_core/lib/src/worker/raster_worker.dart) phải thông báo trả byte khi loại scene sớm vì đủ frame, LRU, lỗi hoặc clear. Không suy ra bộ nhớ thực từ số key ở host. Hủy đăng ký đang chờ cũng phải trả reservation. Trường hợp cache nguồn còn nhưng worker bị thay phải dựng lại được từ composition.

## 8. Tiêu chí trước khi bật hỗ trợ

### Bộ kiểm thử bắt buộc

| Nhóm | Kiểm chứng |
| --- | --- |
| Input | Cùng ảnh trong JSON map, JSON bytes, TGS, data URI và ZIP v1/v2. Chọn ID khác nhau, trùng basename, thư mục con, `/images/`, ảnh thừa hỏng, ID thiếu/trùng, sai loại asset, precomp lặp, nhánh ẩn và matte chỉ dùng gián tiếp |
| Codec | PNG RGBA, RGB, grayscale, palette 1/2/4/8 bit có alpha, cạnh trong suốt có RGB khác 0, CRC sai, dữ liệu cắt, kích thước quá lớn, MIME sai, APNG. Kiểm cả giới hạn bằng đúng ngưỡng và vượt một đơn vị. Ghi nhận byte cấp phát trước khi thất bại |
| Hình học | Ảnh 2 × 2 bốn màu có kết quả tính tay. Dịch nguyên/lẻ, scale âm, scale 0, xoay, skew, anchor, tỉ lệ khác khung, viewport và DPR khác nhau. Clip lồng, stride có padding, vùng scratch lệch gốc. So CPU chung, CPU chuyên biệt, Flutter Canvas và replay |
| Compositing | Đặt ảnh giữa hai shape. Mask alpha lẻ, subtract, invert, matte alpha/luma hai chiều, precomp làm matte, blend trên nền khác màu, parent chuyển động và time remap. So nền đen, trắng và trong suốt để thấy viền tối hoặc nhân alpha hai lần |
| Thời gian và cache | Đầu/giữa/cuối, ranh `ip/op`, tua ngược, loop, frame trùng, poster, resize, worker eviction rồi đăng ký lại, cache disk ấm, hai ZIP cùng JSON khác ảnh, hai ảnh giống pixel khác dữ liệu nén. So render từ đầu với render tái sử dụng đích |
| Vòng đời | 24 player chung composition, 24 composition riêng, đổi ID trong lúc upload, đổi mode, cuộn ra/vào, hủy trước khi decode xong, lỗi upload, retry, cache clear và memory pressure. Không leak handle, stale frame hoặc hàng chờ không giới hạn |
| Nền tảng | VM, AOT thiết bị Android/iOS, Chrome JS và Wasm, worker mới/cũ, worker bị chặn, inline, Flutter Canvas trên thiết bị và headless. So nghiêm ngặt giữa hai đường CPU dùng chung kernel |

Đầu ra tham chiếu phải độc lập. Ảnh 2 × 2, đặt nguyên pixel và alpha có giá trị tính tay, yêu cầu khớp byte CPU. Với transform và antialiasing, đo sai số riêng phần trong và dải biên, xem ảnh diff trước khi phê duyệt dung sai cho backend. Dùng bản vẽ Flutter trực tiếp hoặc một player Lottie khác làm đối chiếu bổ sung. Chỉ so JSON với ZIP sẽ bỏ sót lỗi chung của hai đường.

Ví dụ, một pixel đỏ alpha 128 có giá trị premultiplied `0x80800000`. Dùng làm matte cho pixel trắng đục thì alpha đầu ra mong đợi lần lượt là 128, 127, 38 và 217 với bốn mode alpha, alpha đảo, luma, luma đảo theo công thức CPU hiện hành. Không nhân alpha lần hai khi tính luma. [Test đối chiếu rlottie](../packages/fastlottie/test/rlottie_features_test.dart) tùy chọn đã có sai khác ở matte luma trên cả bản gốc `331a8d7` và M1. Trước khi công bố hỗ trợ matte ảnh, tách riêng sai khác có sẵn bằng ca tính tay này và xác minh trên Flutter. Không nới dung sai toàn bộ bộ test để cho qua.

### Đo hiệu năng và điều kiện dừng

- Tách thời gian đọc nguồn, parse, inflate, decode, đổi pixel, hash, tạo payload, chờ worker, upload, frame đầu và frame ấm. Ghi p50/p95, byte copy, số decode, số upload và đỉnh bộ nhớ ở từng miền. Đo cả ảnh đơn, 43 PNG bảng màu, 24 player dùng chung, 24 ảnh khác nhau và cuộn 500 sticker theo [roadmap](ROADMAP.md).
- Với vòng lặp đã nóng, số lần decode, hash pixel, đăng ký lại và upload **ảnh nguồn** phải bằng 0 khi chưa có eviction. Cho phép upload strip mới theo lịch hiện tại. Ảnh cùng nội dung trong một composition chỉ tạo một bitmap. Fork không tăng số byte pixel trong cùng isolate.
- Đề xuất kiểm tra p95 frame ấm và thời gian compile vector thuần không chậm quá 3% so với cùng commit gốc trên cùng thiết bị sau khi đo nhiễu. Đo thêm dung lượng AOT, JS, Wasm và worker. Chưa chốt con số cho kích thước build trước khi thử trên app thật.
- Với UI 90 Hz, mỗi frame chỉ có 11,11 ms cho toàn ứng dụng. Thử mục tiêu p95 không quá 2 ms công việc đồng bộ bổ sung trên UI mỗi frame cho đóng gói/upload ảnh. Nếu vượt, phải đổi vị trí thực thi hoặc kích thước batch trước khi bật mặc định. Không dùng số đo AOT desktop thay cho Android, iOS hay web.
- Khi hủy hết người dùng, byte đang giữ quyền sử dụng và reservation về 0 sau khi hàng đợi giải phóng kết thúc. Cache nhàn rỗi phải dưới hạn mức. Sau clear, không còn bitmap do cache giữ. Đo qua nhiều vòng để tách GC chậm khỏi tham chiếu bị giữ.

## 9. Trình tự triển khai đề xuất

| PR | Nội dung | Điều kiện đi tiếp |
| --- | --- | --- |
| 1 · Đo và tạo chuẩn | Fixture tự tạo, thử codec và cách chuyển pixel, đo JS/Wasm và hai cách truyền, kiểm tra giới hạn codec | Chọn được codec và đường truyền đạt giới hạn. Nếu chưa đạt, dừng trước khi đổi interface công khai |
| 2 · FastVector | Bitmap, kernel CPU tham chiếu, interface bổ sung, software canvas và recorder | Khớp pixel tính tay, clip, stride, alpha và replay. Canvas bên thứ ba vẫn biên dịch |
| 3 · FastVector Flutter | Kho ảnh có quyền sử dụng, upload async, vẽ Canvas, thu hồi sau frame | So ảnh trên Flutter và CPU. Kiểm thử dispose trong khi đang upload và replay nhiều lần |
| 4 · Core | Mở nguồn, liên kết ảnh, compiler, fork, bounds, frame changes, content key và software chuyên biệt | Headless JSON/TGS/ZIP đúng, cache không lẫn. Chưa phát hành riêng khi Flutter chưa sẵn sàng |
| 5 · Worker và cache | Ngân sách byte, đăng ký/thu hồi, fallback web, kiểm tra disk hit và worker cũ | Không tăng bản sao theo frame, không có vòng retry hoặc mất khả năng fallback |
| 6 · Flutter và phát hành | Player, source widget, lỗi, prewarm, demo và tài liệu hỗ trợ | Qua toàn bộ ma trận, số đo và kiểm thử hồi quy trước khi công bố M2a |

Giữ các kiểm thử M1 về chọn animation và giới hạn ZIP. Khi bật M2, thay test từ chối toàn bộ `ty: 2` bằng test ảnh hợp lệ, thiếu `refId` và định dạng chưa hỗ trợ. Khi phát triển, dùng `tool/build_web_worker.dart --output` và thư mục tạm. Chỉ tái tạo các asset Wasm và worker đã check-in lúc chuẩn bị release theo [AGENTS.md](../AGENTS.md).

**Bước quyết định kế tiếp** là thử PNG có giới hạn bộ nhớ và so đường truyền worker trên thiết bị. Nếu chưa giải quyết được hai điểm này thì chưa chốt kiểu lưu pixel công khai, dependency hay mức mặc định cho người dùng.
