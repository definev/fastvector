# Đổi theme và màu dotLottie khi đang phát

## Animation không dùng dynamic properties

So sánh bản trước khi đổi API (`d9606ba`) với bản có `FastLottieStyle`.
Dart 3.15.0-219.0.dev AOT trên macOS arm64, native kernels, 10 tệp
`benchmark/fixtures/tgs/*.tgs` theo thứ tự tên, 128 × 128. Mỗi tick xử lý
cả 10 sticker. Đảo thứ tự chạy hai bản sau mỗi cặp. Bảng ghi trung vị
của từng chỉ số theo tiến trình. [Dữ liệu từng lượt](properties_default.csv).

| Phép đo | Lượt mỗi bản × tick | p50 trước → sau (µs) | p95 trước → sau (µs) | RSS đỉnh trước → sau (MiB) |
| --- | --- | ---: | ---: | ---: |
| Render với workspace riêng | 12 × 160 | 1724,83 → 1720,88 | 1867,06 → 1860,10 | 46,94 → 46,92 |
| Render với workspace chung | 12 × 160 | 1711,85 → 1712,65 | 1858,58 → 1843,92 | 44,45 → 44,44 |
| Chỉ duyệt scene | 12 × 160 | 79,77 → 80,00 | 95,40 → 101,00 | 34,05 → 34,00 |
| Chỉ duyệt scene | 12 × 4000 | 72,83 → 75,37 | 84,38 → 108,56 | 60,45 → 60,41 |
| Chỉ duyệt scene | 32 × 4000 | 73,06 → 73,33 | 85,67 → 86,35 | 60,43 → 60,41 |

Checksum trùng ở mọi cặp. Số byte của output, coverage, stroke outline và
scratch pixel giữ nguyên ở cả hai phép render. P95 của phép duyệt riêng
dao động mạnh giữa các lượt. Khi tăng lên 32 cặp, chênh lệch giảm còn
0,69 µs. Hai phép render chưa cho thấy chi phí tăng đáng kể. RSS là bộ
nhớ cả tiến trình. Các phép đo này chưa đánh giá thời gian compile,
heap Dart riêng, jank trên Android hay chi phí khi bật chỉ mục.

Để chạy lại, build từng bản vào thư mục riêng rồi chạy luân phiên
`resident`, `shared` và `walk`. Với `walk`, thử thêm 4000 tick.

```sh
dart build cli -t benchmark/stickers/bench.dart -o /tmp/props-new
/tmp/props-new/bundle/bin/bench resident 128 160 benchmark/fixtures/tgs/*.tgs
```

## Benchmark màu trước khi đổi API

Ngày 13/12/2026, Apple M5, macOS 27.2.1 arm64, Flutter 3.52.0-0.1.pre
(`5ca4f3615e`), Dart 3.15.0-219.0.dev, profile, 120 Hz (8,33 ms/frame), DPR 2.

**Với bộ chọn màu, dùng vector và gọi `withStyle` tối đa một lần mỗi frame.**
Trên Orbit gốc, p95 đổi cả bốn màu liên tục là 0,014 ms cho lời gọi API
và 0,178–0,182 ms cho UI. Dữ liệu raster vẫn cho thấy tỷ lệ trượt cache cao.

## Cập nhật sau tối ưu vector

Số liệu bên dưới so với phiên bản `withStyle` đầu tiên, cùng máy và fixture.
Các mục từ “Thời gian nhận composition mới” trở đi là **đường cơ sở trước tối ưu**.
Xem [dữ liệu bổ sung](style_vector_m5.jsonl). Mỗi dòng `info` bắt đầu
một lượt chạy, lần lượt là `stages` trước và sau, `vector` sau, rồi
`continuous` sau khi khởi động lại ứng dụng.

Với Orbit ×16, đo riêng 200 lần sau 20 lần làm nóng, p50 tạo biến thể
4 màu giảm từ 225 xuống 7 µs. Tạo scene riêng cho một player độc lập
vẫn tốn 206 µs (trước 209 µs), ghi lệnh vẽ đầu tiên kèm tạo player
mất 392 µs (trước 407 µs), lần tiếp theo 165 µs (trước 168 µs).
Khi cập nhật widget đang hiển thị, chuyển scene riêng cho player kế tiếp
giúp tránh cả hai bước khởi tạo lại. Mỗi player vẫn tự quản lý cache ảnh.

| Cảnh | Thay đổi | API p50 trước → sau (µs) | UI p95 trước → sau (µs) |
| --- | --- | ---: | ---: |
| Orbit | Theme | 39 → 34 | 438 → 234 |
| Orbit | 1 màu | 44 → 6 | 458 → 153 |
| Orbit | 4 màu | 42 → 6 | 426 → 157 |
| Orbit ×16 | Theme | 330 → 302 | 2.634 → 1.366 |
| Orbit ×16 | 1 màu | 322 → 17 | 1.751 → 480 |
| Orbit ×16 | 4 màu | 327 → 18 | 1.878 → 420 |

Trung vị từng phân vị của 3 lượt × 240 frame. Bản mới chạy riêng các
lượt `live`. Bản cũ xen kẽ các cách compile. Khi chuyển qua lại giữa
Aurora có keyframe và theme tĩnh, 2 trong 3 lần làm đổi cách lấy mẫu.
Các lần này vẫn fork lại để giữ đúng frame khi tua và báo đúng `isStatic`.
Các biến thể dùng chung keyframe chỉ cập nhật màu trên trạng thái vẽ riêng
của widget. Yêu cầu `contentKey` (ví dụ khi dùng shared picture cache)
vẫn cần tính hash trên scene đã áp màu.

### Hai lượt đổi 4 màu liên tục, mỗi lượt 3.600 frame

| Cảnh | API p95 (µs) | UI p95 (ms) | UI hoặc raster vượt 8,33 ms | Khoảng tick >12,5 ms |
| --- | ---: | ---: | ---: | ---: |
| Orbit | 14 / 14 | 0,178 / 0,182 | 1 / 1 | 0 / 1 |
| Orbit ×16 | 28 / 31 | 0,420 / 0,460 | 0 / 0 | 0 / 0 |

Nhận đủ 14.400 cập nhật. Orbit có một frame UI 8,68 ms ở lượt đầu và
một frame raster 9,377 ms ở lượt sau, có một khoảng tick 66,7 ms.
Không đủ dữ liệu để quy nguyên nhân cho GC hoặc cập nhật màu.

Khi khởi động lại, heap sau GC từ lúc làm nóng đến cuối lượt là
5,006 → 5,007 MiB (Orbit) và 5,450 → 5,451 MiB (×16). Không tăng số
player hoặc composition. RSS cao nhất quan sát lần lượt 154,4 và 152,6 MiB,
cao hơn lượt cũ (96,3 và 98,2 MiB). Trước khi bắt đầu đo, RSS tiến trình mới
đã ở mức 141,8 MiB, cuối hai lượt còn 107,1 và 109,6 MiB. Các lượt khác
tiến trình, không suy ra lượng RAM tiết kiệm từ chênh lệch RSS.

### Đối chứng raster

Với một màu mới mỗi frame, lượt raster sau tối ưu vector vẫn có 2 hit
và 3.722 miss, heap sau GC 51,57 MiB. Có 31/3.600 frame vượt ngân sách.
Trong lần kết nối thứ năm, bản đối chứng tạm thời chạy 4 lượt × 1.800 tick
với cùng một ứng dụng profile. Mỗi lượt làm nóng 120 tick và hủy cache sau đo.
`eager` dùng `LottieScene.withStyle` tạo sẵn template như trước. `live` dùng
template mới. Đếm được 3, 23, 19, 9 frame chậm theo thứ tự eager, live,
live, eager. Tải hệ thống biến động mạnh trong quá trình đo. Chưa thể
loại trừ hồi quy raster. Bản cuối dùng lại màu đã tính cho `contentKey`
nếu phải tạo thêm scene cho lần vẽ dự phòng.
Hai lần chạy lại sau thay đổi nhỏ này bị gián đoạn và hết thời gian chờ.
Không dùng các mẫu dở dang để kết luận về hiệu năng raster của bản cuối.
Thay đổi này chỉ tác động đến fork sau khi đã tính hash. Lượt vector
mặc định không dùng cache ảnh chia sẻ và không đi qua nhánh này.

Để đo riêng phần mới, chạy `node benchmark/style.mjs "$VM" vector`
hoặc thay `vector` bằng `stages` theo hướng dẫn cuối trang.

## Thời gian nhận composition mới

Mỗi ô là **p50 / p95**, đơn vị ms. Lấy trung vị của từng phân vị qua
3 lượt × 240 yêu cầu, sau khi làm nóng. Cột cuối đếm tổng số kết quả
compile nền kịp áp dụng trước tick kế tiếp. Xem [dữ liệu gốc](style_m5.jsonl).

| Cảnh | Thay đổi | withStyle | Compile nền | Compile đồng bộ | Kịp áp dụng ở nền |
| --- | --- | ---: | ---: | ---: | ---: |
| Orbit | Theme | 0,039 / 0,100 | 0,763 / 3,295 | 0,588 / 1,121 | 591/720 |
| Orbit | 1 màu | 0,044 / 0,113 | 0,755 / 2,113 | 0,598 / 1,166 | 720/720 |
| Orbit | 4 màu | 0,042 / 0,109 | 0,771 / 2,188 | 0,596 / 1,092 | 716/720 |
| Orbit ×16 | Theme | 0,330 / 0,858 | 8,734 / 15,890 | 6,491 / 9,905 | 366/720 |
| Orbit ×16 | 1 màu | 0,322 / 0,632 | 10,918 / 40,904 | 6,422 / 10,339 | 241/720 |
| Orbit ×16 | 4 màu | 0,327 / 0,611 | 8,075 / 12,784 | 6,495 / 9,593 | 382/720 |

- `live` gọi `withStyle` trên composition hiện tại. Ba theme Coral, Lagoon,
  Aurora đã có trong cache. Thử màu dùng Aurora và RGB mới mỗi tick.
  Số đo không bao gồm lần mở gói hay lần giải mã theme đầu tiên.
- `pool` tái dựng luồng cũ với code hiện tại. Giữ ZIP trong RAM, giải nén,
  gộp theme vào JSON bằng `decodeLottieBytes`, compile lại, tính `contentKey`
  và `prepareForPlayback` trên compile pool native. Thời gian tính cả chờ
  và chuyển kết quả. `sync` chạy cùng công việc trên UI để đo rủi ro chặn UI.
  Cả hai dùng compiler hiện tại, chưa chạy binary của phiên bản cũ.
- Đo từ lúc có màu đầu vào đến khi nhận composition, trước `setState`.
  `live` có thể hoãn chuẩn bị player đến lúc vẽ. Xem thêm thời gian UI
  bên dưới. Thời gian chờ pool không phải CPU time hay độ trễ tới màn hình.
  Ví dụ, p50 đổi theme Orbit qua pool là 9,880, 0,720 và 0,763 ms qua ba lượt.
  Lượt đầu có tới 13 yêu cầu đang chờ. Không suy ra theme luôn chậm hơn màu.
- Với cảnh ×16 đổi 4 màu, `sync` có 186/720 frame vượt ngân sách ở UI
  hoặc raster, p95 UI 10,383 ms. `live` có 0/720, p95 UI 1,878 ms và nhận
  đủ 720 cập nhật. `pool` cũng có 0/720 nhưng bỏ 338 kết quả đến muộn.

## Đổi liên tục trong 3.600 tick

Mỗi lượt làm nóng 120 tick rồi chạy khoảng 30 giây. Không ép GC trong
lúc đo. Đếm frame mà UI hoặc raster vượt 8,33 ms, tổng thời gian frame
(`totalSpan`) vượt 8,33 ms và khoảng cách tick vượt 12,5 ms riêng biệt.
Ba chỉ số có thể trùng nhau. Chúng không đếm trực tiếp số frame mất trên
màn hình. Mỗi lượt chỉ có một widget FastLottie 256 × 256 logical pixel,
không bao gồm phần điều khiển của demo.

| Cảnh | Cách chạy | Kịp áp dụng | UI p95 (ms) | Raster p95 (ms) | UI hoặc raster chậm | Tổng chậm | Tick gián đoạn |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Orbit raster | Chỉ phát | – | 0,171 | 0,325 | 0 | 0 | 0 |
| Orbit raster | withStyle | 3600 | 0,571 | 0,430 | 0 | 1 | 2 |
| Orbit vector | Compile nền | 3572 | 0,387 | 0,399 | 0 | 1 | 3 |
| Orbit vector | withStyle | 3600 | 0,456 | 0,409 | 0 | 0 | 0 |
| Orbit ×16 vector | Chỉ phát | – | 0,377 | 0,924 | 0 | 0 | 0 |
| Orbit ×16 vector | Compile nền | 1436 | 1,184 | 0,962 | 1 | 5 | 2 |
| Orbit ×16 vector | withStyle | 3600 | 2,424 | 0,954 | 1 | 2 | 1 |

Với Orbit ×16, compile nền nhận 1.436/3.600 màu đúng hạn (39,9%).
Có lúc 37 yêu cầu cùng chờ kết quả, p95 từ lúc gửi đến nhận là 119,525 ms.
UI vẫn nhanh một phần vì ít kết quả được áp dụng. `withStyle` nhận đủ
3.600 lần, p95 API 0,795 ms, p99 1,059 ms. Có một frame UI tới 15,211 ms.
Không thể xác định nguyên nhân của từng đỉnh trễ chỉ bằng FrameTiming.

## Bộ nhớ

Đơn vị MiB. Heap Dart từ VM service sau yêu cầu GC, tính cả ứng dụng đo.
RSS của cả tiến trình lấy mẫu mỗi 30 tick và cuối lượt, có thể bỏ sót
đỉnh ngắn. Bộ nhớ sau GC không đo lượng cấp phát tạm mỗi frame.

| Cảnh | Cách chạy | Heap sau làm nóng | Heap sau 3.600 tick | RSS cao nhất quan sát |
| --- | --- | ---: | ---: | ---: |
| Orbit raster | Chỉ phát | 19,912 | 21,735 | 125,7 |
| Orbit raster | withStyle | 21,092 | 52,031 | 151,4 |
| Orbit vector | Compile nền | 5,591 | 5,599 | 99,8 |
| Orbit vector | withStyle | 5,626 | 5,630 | 96,3 |
| Orbit ×16 vector | Chỉ phát | 5,593 | 5,594 | 102,5 |
| Orbit ×16 vector | Compile nền | 6,275 | 6,283 | 117,0 |
| Orbit ×16 vector | withStyle | 6,179 | 6,193 | 98,2 |

- Vector giữ 3 composition (2 mẫu + 1 đang hiển thị) và 1 player sau GC
  ở cả hai lần đo với `withStyle`. Sau khi tháo widget còn 2 mẫu, 0 player.
  Kiểm tra độc lập 4 đợt × 600 tick cho thấy heap Orbit lần lượt là 5,709,
  5,615, 5,616 và 5,616 MiB. Chưa thấy dấu hiệu giữ thêm bộ nhớ theo số
  lần đổi màu. Cả hai cách đều tạo đối tượng tạm.
- Raster có cache riêng dùng cấu hình mặc định. Sau làm nóng và 3.600
  tick đổi màu, cache báo 2 hit, 3.722 miss, 31,96 MiB dữ liệu nén
  (giới hạn 32 MiB) và 4,61 MiB GPU theo bộ đếm cache. Heap sau GC
  trong bốn đợt 600 tick là 35,47 → 49,87 → 52,05 → 52,08 MiB.
  Để yên 5 giây vẫn giữ khoảng 52 MiB, sau tháo widget và dispose cache
  còn 5,54 MiB. RSS lúc này vẫn khoảng 132 MiB. Không cộng các bộ đếm
  cache vào RSS hoặc heap vì có thể trùng nhau.
- Với cùng cache, chỉ phát Orbit giữ 21,74 MiB heap, có 928 hit và
  13 miss. Các số đếm này bao gồm làm nóng và chỉ tính truy vấn cache.
  Lúc làm nóng đối chứng raster có 2 frame vượt ngân sách UI hoặc raster.
  Bảng 3.600 tick chỉ phản ánh trạng thái sau làm nóng.

## Cách chạy lại

Từ thư mục gốc dùng Node 22+ và Flutter có hỗ trợ profile native. Mở hai
terminal. Giữ cửa sổ benchmark hiển thị và tránh thao tác trong lúc đo.

```sh
cd example
fvm flutter run -d macos --profile --no-pub -t benchmark/style.dart
```

Thay giá trị `VM` bằng URL Dart VM Service mà Flutter in ở terminal đầu.

```sh
VM='http://127.0.0.1:PORT/TOKEN=/'
node benchmark/style.mjs "$VM" all > /tmp/style.jsonl
node benchmark/style.mjs "$VM" timing >> /tmp/style.jsonl
node benchmark/style.mjs "$VM" timing >> /tmp/style.jsonl
```

Có thể chạy từng phần `smoke`, `timing`, `memory`, `continuous` hoặc
`control`. [Ứng dụng](../../example/benchmark/style.dart) kiểm tra
`contentKey` của hai cách tạo composition với ba mẫu mỗi cấu hình trước khi đo.
[Driver](../style.mjs) kiểm tra số FrameTiming khớp số tick. Trong JSONL,
`source` 0 là Orbit trong [cosmos.lottie](../../example/assets/showcase/cosmos.lottie),
1 là cảnh tổng hợp nhân layer gốc thành lưới 4 × 4 trong cùng một composition.
`slots` 0 là đổi theme hoặc chỉ phát nếu `method` là `playback`.
Thời gian có hậu tố `Us` tính bằng micro giây, bộ nhớ tính bằng byte.
Dữ liệu đính kèm theo thứ tự timing + memory, continuous, timing hai lượt,
rồi control. Mỗi dòng `info` đánh dấu một lần kết nối.

Kết quả giới hạn ở máy này và một asset. Cần đo riêng thiết bị di động,
web, theme chưa cache và nhiều animation cùng chạy. Khi kéo thanh màu,
gộp các sự kiện trong một frame và chỉ dùng màu cuối. Tránh giữ danh sách
các composition từng tạo. Nếu cần raster cho vòng lặp, có thể thử bật lại
sau khi người dùng chọn xong màu.
