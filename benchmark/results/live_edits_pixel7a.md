# Đổi style và cache picture trên Pixel 7a

Ngày 14/12/2026, Android arm64, Impeller Vulkan, 90 Hz, Flutter profile,
Dart 3.15.0-219.0.dev. Orbit ×16 hiển thị ở 256 × 256 logical pixel.
Mỗi ca có 120 tick làm nóng và 2 lượt 900 tick. Mỗi tick đổi style một lần,
trừ hai ca chỉ phát. Cả hai bản dùng cùng SDK và lockfile.

## Cùng mã benchmark

So sánh thư viện trước (`021a0b8`) và sau (`7b3852c`) bằng cùng
`example/benchmark/style.dart` và driver của `021a0b8`. Mỗi ô thời gian lấy
p95 cao hơn của hai lượt, đơn vị ms. Hai cột quá ngân sách đếm riêng số
frame UI hoặc raster vượt 11,11 ms. Cột trễ đếm khoảng tick trên 16,67 ms.
Heap là heap Dart sau GC ở cuối lượt thứ hai. RSS là đỉnh lấy mẫu trong
hai lượt. Đơn vị bộ nhớ là MiB.

| Orbit ×16 | API | UI | Raster | Quá UI | Quá raster | Trễ | Heap | RSS |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | 0,000 → 0,000 | 9,006 → 9,068 | 6,991 → 6,995 | 10 → 10 | 2 → 0 | 4 → 3 | 6,119 → 6,119 | 269,055 → 268,750 |
| Chỉ bật index | 0,000 → 0,000 | 10,844 → 8,507 | 7,233 → 6,900 | 43 → 7 | 1 → 2 | 2 → 0 | 6,421 → 6,420 | 269,312 → 272,141 |
| Màu | 0,286 → 0,332 | 6,164 → 5,473 | 7,046 → 7,115 | 0 → 0 | 1 → 1 | 1 → 1 | 6,123 → 6,123 | 273,879 → 275,871 |
| Opacity | 0,301 → 0,286 | 5,854 → 5,786 | 6,714 → 6,898 | 0 → 0 | 2 → 2 | 3 → 1 | 6,428 → 6,428 | 278,273 → 283,309 |
| Scale | 0,279 → 0,347 | 5,430 → 5,664 | 6,695 → 6,944 | 0 → 0 | 3 → 0 | 3 → 2 | 6,424 → 6,424 | 267,145 → 289,246 |
| Cả ba | 0,378 → 0,320 | 5,599 → 5,706 | 6,727 → 6,916 | 0 → 0 | 0 → 5 | 1 → 0 | 6,429 → 6,429 | 270,180 → 290,773 |

Bốn ca đổi liên tục đều có 0/1.800 frame UI vượt ngân sách ở cả hai bản.
Tổng số frame raster vượt ngân sách là 6 → 8 trên 7.200 frame, khoảng tick
trễ là 8 → 4. Thời gian áp dụng cả ba thuộc tính giảm khoảng 15% ở p95,
nhưng riêng scale tăng 68 µs. Các phép đo chưa cho thấy cải thiện đồng đều.
Đây là Flutter FrameTiming và khoảng tick, chưa đo số frame thực tế bị mất
bằng Android FrameTimeline.

Heap sau GC của mỗi ca bằng nhau giữa hai lượt. Heap khi tháo widget cuối
suite về 5,609 MiB cả hai bản. RSS cao nhất trong suite tăng 12,5 MiB.
Riêng ca kết hợp tăng 20,6 MiB, khi tháo widget vẫn chênh khoảng 9 MiB.
RSS bao gồm cả bộ nhớ native và bộ cấp phát của tiến trình. Chưa xác định
nguyên nhân của phần tăng này. Thiết bị báo mức nhiệt 2 trước khi chạy và
lên 3 trong chuỗi đo. Cần lặp lại khi máy mát để tách ảnh hưởng của nhiệt.

## Chỉ phát, không bật index

Thử nghiệm cấp phát map picture trễ cho mọi player có UI p95 trung vị
10,730 ms, 116/3.600 frame UI quá ngân sách. Bản cuối giữ cách khởi tạo và
tra map ban đầu, chỉ hoãn ghi picture ở lần cache miss đầu sau khi chuyển
scene. Không thêm trường lưu trạng thái vào player, layer hoặc paint.

Mỗi bản chạy thêm một lần riêng và hai lần trong chuỗi cũ–mới–mới–cũ.
Khởi động lại app cho mỗi lần. Cả bốn lần trong chuỗi đều bắt đầu ở mức
nhiệt 3. Bảng lấy trung vị UI p95 của các lượt 900 tick, cộng dồn số frame
quá ngân sách. Hàng tổng hợp bao gồm cả ca chỉ phát trong suite đầy đủ.

| Nhóm | Tick mỗi bản | UI p95 trước → sau (ms) | Quá UI | Quá raster | Trễ |
|---|---:|---:|---:|---:|---:|
| Suite đầy đủ và lần riêng | 3.600 | 8,878 → 9,867 | 29 → 77 | 2 → 1 | 4 → 7 |
| Chuỗi luân phiên | 3.600 | 10,515 → 9,134 | 102 → 32 | 1 → 1 | 6 → 4 |
| Tổng hợp | 7.200 | 9,674 → 9,269 | 131 → 109 | 3 → 2 | 10 → 11 |

Cả hai bản đều giữ 0 `_PropertyIndex`, heap sau GC 6,119 MiB. Chiều thay
đổi thời gian đảo giữa hai nhóm nên chưa thấy hồi quy ổn định và cũng
chưa thể khẳng định tăng tốc khi chỉ phát.

## Đo chi phí từng bước

Dùng `stages` ở `a2c8517`. Mỗi ca làm nóng 20 lần, đo 200 lần trên canvas
ghi lệnh, lấy p95 theo µs. Lần vẽ đầu sau chuyển scene dùng progress 0,25.
Lần kế dùng 0,5 trên cùng player. Đây là thời gian CPU khi gọi các hàm.
Không cộng các phân vị để suy ra chi phí một frame trên màn hình.

| Orbit ×16 vector | Style | Tạo player | Chuyển scene | Dispose | Vẽ đầu | Vẽ tiếp |
|---|---:|---:|---:|---:|---:|---:|
| Màu | 24 | 1 | 39 | 10 | 605 | 673 |
| Opacity | 43 | 1 | 48 | 10 | 798 | 727 |
| Scale | 38 | 1 | 47 | 9 | 725 | 729 |
| Cả ba | 48 | 1 | 49 | 9 | 782 | 739 |

Đổi style liên tục trên Orbit và Orbit ×16 với cache mặc định ghi **0 picture
riêng ở lần vẽ đầu trong 1.600 lần chuyển scene**. Khi style giữ nguyên, lần
vẽ tiếp theo được cache theo cấu hình của player. Cache dùng chung của ứng dụng
vẫn được tra ngay để có thể dùng lại preset. Trường hợp phải fork mới do đổi
timing nằm ngoài phép đo chuyển scene này.

Với cả ba thay đổi trên Orbit ×16, p95 vẽ lần đầu và lần tiếp theo khi tắt
cache lần lượt là 778 và 630 µs. Hai lần dùng frame khác nhau, nên hiệu đó
không đại diện riêng cho chi phí flatten. Cần đo trực tiếp trước khi thay đổi
cách bake transform và alpha.

## Chạy lại

Trong thư mục `example`, chạy `flutter run --profile -d "$DEVICE_ID" --no-pub -t benchmark/style.dart`.
Giữ app ở foreground. Từ gốc repo, đặt `VM` bằng URL VM Service Flutter in ra,
rồi chạy từng lệnh bên dưới. Nên khởi động lại app trước mỗi suite để đo bộ nhớ.

```sh
node benchmark/style.mjs "$VM" stress
node benchmark/style.mjs "$VM" stress-control
node benchmark/style.mjs "$VM" stress-nocache
node benchmark/style.mjs "$VM" stages
```

[Dữ liệu JSONL](live_edits_pixel7a.jsonl) dùng trường `run` để phân biệt
`before` (bản gốc), `stress-narrow` (bản cuối cùng dùng cùng mã đo),
`stages-final` (chi phí từng bước của bản cuối), `control-before` và
`control-narrow` (đo lại khi chỉ phát). Các lượt `pair-*` là bốn lần khởi động luân phiên cuối cùng. `stages` đo bản thử `after`.

Hai bản thử trung gian `matched` và `after` dùng cách tạo map cache trễ
đã loại bỏ. `matched` dùng benchmark gốc, `after` dùng benchmark mở rộng.
`control-matched` là đối chứng chỉ phát của bản thử. Lưu các lượt này để
kiểm tra lại quyết định giữ nguyên cách tra cache ban đầu.
