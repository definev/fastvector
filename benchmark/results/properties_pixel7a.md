# Pixel 7a · Chi phí cập nhật dynamic properties

Đây là kết quả trước tối ưu layer. Xem [kết quả sau tối ưu và đối chứng A/B](layer_edits_pixel7a.md).

**Khi tương tác liên tục, ưu tiên vector.** Orbit chạy tốt ở cả ba thuộc
tính khi đo ngắn. Với 16 lớp, đổi opacity và scale theo từng tick tốn
nhiều thời gian UI hơn đổi màu theo slot và gây giật. Trên Orbit raster,
cache ít tái sử dụng và heap sau GC tăng tới khoảng 50 MiB.

Đo ngày 13/12/2026 trên Pixel 7a, Android 17 arm64, 90 Hz, DPR 2,444,
Flutter profile, Impeller/Vulkan và Dart 3.15.0-219.0.dev. Mã thư viện
ở `d0864f8`, kèm thay đổi trong [benchmark Flutter](../../example/benchmark/style.dart)
và [driver Node](../style.mjs). [Dữ liệu Flutter và VM](properties_pixel7a.jsonl).

## Phương pháp

- Một widget 256 × 256 logical pixel, phát Orbit từ cosmos.lottie, theme Coral mặc định.
  Orbit ×16 là một composition chứa 16 bản sao layer gốc theo lưới 4 × 4.
  Đối chứng dùng cùng phiên bản thư viện. Chỉ phát không bật index hoặc gọi
  `withStyle`. Ca bật index giữ tên và binding nhưng không đổi style.
- Mỗi tick thay slot `body` bằng một RGB mới hoặc điều chỉnh toàn bộ layer
  cấp đầu bằng `path(['*'])`. Opacity chạy từ 0,3 đến 1 và scale từ 0,7
  đến 1 theo chu kỳ 180 tick. Ca kết hợp gộp cả ba vào một style.
  Hai selector được tạo sẵn. Không dùng thanh kéo hoặc compile lại.
- Làm nóng 120 tick riêng từng ca rồi đo 2 × 900 tick. Hai lượt dùng
  chung cache, giữa các ca tháo widget và dispose cache. Có thêm lượt
  3.600 tick liền cho vector. Thu đủ 37.800 FrameTiming đo, loại warmup.
- P95 tính bằng ms. Báo giá trị p95 cao hơn trong hai lượt cho từng cột.
  API gồm tạo style và gọi `withStyle`. UI đã bao gồm chi phí API.
  Cột quá ngân sách đếm riêng UI và raster trên 11,11 ms. Tick trễ là
  khoảng cách giữa hai tick vượt 16,67 ms. Không cộng các bộ đếm này.
- Heap được lấy qua VM Service sau khi yêu cầu GC, theo thứ tự sau làm nóng,
  sau lượt đầu và sau lượt hai. Không ép GC trong lượt đo. RSS là giá trị
  lớn nhất lấy mẫu mỗi 30 tick và cuối lượt, tính cho cả tiến trình.
  RSS phụ thuộc thứ tự chạy và bộ nhớ allocator giữ lại. Không dùng chênh
  lệch RSS để tính riêng dung lượng index. Các số đo không cho biết tổng
  lượng cấp phát tạm trong một frame.

## Orbit · vector

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,77 | 2,63 | 0 / 0 | 0 | 5,626 → 5,633 → 5,633 | 262,6 |
| Chỉ bật index | — | 1,18 | 2,42 | 0 / 0 | 0 | 5,646 → 5,654 → 5,654 | 225,6 |
| Color | 0,15 | 2,06 | 2,51 | 0 / 0 | 0 | 5,625 → 5,625 → 5,625 | 220,6 |
| Opacity | 0,74 | 3,66 | 2,56 | 0 / 0 | 0 | 5,687 → 5,687 → 5,691 | 224,6 |
| Scale | 0,58 | 3,52 | 2,65 | 0 / 0 | 0 | 5,692 → 5,692 → 5,692 | 224,2 |
| Cả ba | 0,75 | 3,63 | 2,50 | 0 / 0 | 0 | 5,705 → 5,692 → 5,689 | 220,5 |

Ở ca chỉ phát, VM ghi nhận 0 `_PropertyIndex`, 0 `LottieValue` và
1 composition. Khi chỉ bật index có 172 binding và heap tăng khoảng
21 KiB. Khi đổi cả ba, chi phí giữ lại sau GC so với chỉ phát khoảng
0,06 MiB. Số composition giữ lại là 2, gồm bản gốc và bản đang phát.

### Kiểm tra liên tục 3.600 tick

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,33 | 2,60 | 0 / 0 | 0 | 5,634 → 5,642 | 254,5 |
| Cả ba | 0,72 | 3,93 | 2,67 | 6 / 0 | 4 | 5,757 → 5,755 | 260,1 |

Trong khoảng 40 giây đổi cả ba thuộc tính, 6/3.600 frame vượt ngân
sách UI (0,17%). UI p99 là 4,73 ms, đỉnh 24,37 ms. Heap sau GC hầu
như không đổi so với sau làm nóng, cao hơn chỉ phát khoảng 0,11 MiB.

Trong 3.598 frame Impeller của lượt kết hợp, Perfetto ghi nhận 9 khoảng
hiển thị trên 16,67 ms, 0 Self Jank, 1 Late Present và 513 frame được
gắn nhãn Buffer Stuffing nhưng vẫn On-time Present. Không tính 513
frame này thành frame rơi. Trace đối chứng bắt đầu trễ, chỉ bao phủ
38,7 giây và ghi nhận 1 khoảng dài trên 3.491 frame. Log Android có
thông báo SurfaceComposerClient về release buffer callback. Chưa xác
định mối liên hệ với các đỉnh thời gian.

## Orbit ×16 · vector

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 7,54 | 7,18 | 0 / 1 | 0 | 6,122 → 6,122 → 6,122 | 227,5 |
| Chỉ bật index | — | 9,74 | 7,00 | 17 / 0 | 0 | 6,411 → 6,411 → 6,411 | 235,7 |
| Color | 0,23 | 5,77 | 6,78 | 0 / 0 | 0 | 6,124 → 6,124 → 6,124 | 232,8 |
| Opacity | 8,97 | 16,27 | 7,18 | 242 / 1 | 83 | 6,999 → 6,992 → 6,982 | 248,0 |
| Scale | 8,26 | 15,07 | 6,88 | 234 / 0 | 75 | 7,002 → 6,992 → 6,962 | 253,3 |
| Cả ba | 9,19 | 15,92 | 7,25 | 236 / 0 | 93 | 7,009 → 6,946 → 6,979 | 246,9 |

Index chứa 2.752 binding. Heap khi chỉ bật index tăng khoảng 0,29 MiB.
Với opacity, scale và cả ba, heap tăng thêm khoảng 0,84–0,86 MiB so với
chỉ phát và gần như ổn định giữa hai lượt. Thời gian UI vượt ngân sách
ở khoảng 13% tick. Ở cùng cảnh, đổi màu qua slot giữ được đường cập nhật
nhanh. Số liệu riêng ca bật index có dao động giữa hai lượt. Thứ tự chạy
cố định nên không thể quy toàn bộ chênh lệch thời gian cho index.

### Kiểm chứng bằng Android FrameTimeline

| Cập nhật | Frame Impeller | Self Jank | Khoảng hiển thị >16,67 ms | Dài nhất (ms) |
|---|---:|---:|---:|---:|
| Chỉ phát | 1787 | 0 | 18 | 22,25 |
| Chỉ bật index | 1691 | 0 | 116 | 22,28 |
| Color | 1803 | 0 | 2 | 22,19 |
| Opacity | 1675 | 26 | 201 | 33,30 |
| Scale | 1670 | 19 | 200 | 33,32 |
| Cả ba | 1674 | 21 | 209 | 44,36 |

Đọc `actual_frame_timeline_slice` từ Perfetto, lọc ImpellerSurface
cùng tiến trình với cửa sổ app, ghép với display bằng `display_frame_token`.
Tách các đợt cách nhau trên 210 ms, lấy hai đợt dài khoảng 10 giây mỗi ca.
Mỗi đợt có thể gồm frame chuyển trạng thái ở biên. Self Jank là nhãn
Android quy cho app. Khoảng hiển thị dài tính theo thời gian kết thúc
display frame kế tiếp. Một tick Flutter không đảm bảo một buffer mới.
Không coi số frame UI quá ngân sách là số frame rơi trên màn hình.

## Orbit · raster

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,13 | 1,70 | 0 / 0 | 1 | 9,850 → 12,169 → 12,169 | 262,3 |
| Color | 0,09 | 2,29 | 2,13 | 0 / 0 | 0 | 21,309 → 48,077 → 50,405 | 332,2 |
| Opacity | 0,35 | 2,35 | 2,38 | 0 / 0 | 0 | 22,012 → 39,808 → 45,593 | 337,8 |
| Scale | 0,35 | 2,43 | 2,39 | 0 / 0 | 0 | 20,593 → 32,718 → 36,354 | 341,1 |
| Cả ba | 0,37 | 2,35 | 2,00 | 0 / 0 | 0 | 21,223 → 49,147 → 50,379 | 359,3 |

| Cập nhật | Hit / miss | Cache nén (MiB) | Heap sau nghỉ → tháo widget (MiB) |
|---|---:|---:|---:|
| Chỉ phát | 636 / 9 | 3,43 | 12,17 → 5,74 |
| Color | 3 / 1923 | 31,93 | 50,40 → 5,60 |
| Opacity | 9 / 1917 | 27,25 | 45,59 → 5,60 |
| Scale | 9 / 1917 | 18,13 | 36,35 → 5,61 |
| Cả ba | 3 / 1923 | 31,93 | 50,38 → 5,60 |

Hit và miss tính cả 120 tick làm nóng và 1 giây nghỉ. Một lần tra cache
không tương ứng một frame hiển thị. Cả bốn ca đổi style đều hit dưới 0,5%.
Raster cho phép vẽ vector trên UI khi trượt cache. Do đó thời gian frame
thấp không có nghĩa worker đã trả kịp ảnh cho mọi lần đổi. Chỉ số
`rendered` đếm số frame trong các strip đã nhận, kể cả render trước.

Sau một giây nghỉ, heap vẫn giữ phần lớn bộ nhớ. Tháo widget và dispose
cache đưa heap về khoảng 5,6–5,7 MiB. Mẫu này cho thấy chi phí lưu cache
đáng kể, chưa thấy bằng chứng rò rỉ tăng mãi. Bộ nhớ nén mặc định có
ngân sách 32 MiB riêng, không phải giới hạn toàn bộ tiến trình.

### Android FrameTimeline của Orbit raster

| Cập nhật | Frame Impeller | Self Jank | Khoảng hiển thị >16,67 ms | Dài nhất (ms) |
|---|---:|---:|---:|---:|
| Chỉ phát | 1803 | 0 | 3 | 22,29 |
| Color | 1805 | 0 | 2 | 22,23 |
| Opacity | 1804 | 0 | 2 | 22,19 |
| Scale | 1804 | 0 | 2 | 22,18 |
| Cả ba | 1804 | 0 | 3 | 22,40 |

## Diễn giải

Chọn vector khi cần phản hồi liên tục. Nếu scale hoặc opacity áp dụng
cho cả widget, cân nhắc thử `ScaleTransition` hoặc `FadeTransition` ở
ngoài FastLottie. Phép đo này chưa kiểm chứng hai cách đó. Với chuyển
động đã biết trước, có thể gắn keyframe một lần thay vì gửi style ở mỗi tick.

Trong [core](../../packages/fastlottie_core/lib/src/renderer/raster_core.dart),
đổi màu theo slot có thể dùng lại scene riêng của player. Các rule theo
path đi qua `_PropertyIndex.apply` và tạo scene từ template. Đây là
điểm nên profile tiếp vì p95 riêng lời gọi API lên tới 9,19 ms ở cảnh
16 lớp. Benchmark chưa phân bổ thời gian giữa fork, GC và vẽ lại.

## Cách chạy lại

Từ gốc repo, khởi chạy ứng dụng trên Pixel và giữ ở foreground.

```sh
(cd example && fvm flutter run -d "$DEVICE_ID" --profile --no-pub -t benchmark/style.dart)
```

Ở terminal khác, đặt `VM` bằng URL Dart VM Service mà Flutter in ra.
Dùng Node 22 trở lên. Đợi driver kết thúc từng suite.

```sh
for suite in properties stress properties-raster soak; do
  node benchmark/style.mjs "$VM" "$suite" > "/tmp/$suite.jsonl"
done
```

Để đối chiếu nhịp hiển thị, thu nguồn `android.surfaceflinger.frametimeline`
của Perfetto trước khi chạy từng suite rồi dùng [truy vấn](properties_pixel7a.sql).
[Xem các đợt đo đã tách](properties_pixel7a_frames.csv). Chỉ lưu số liệu
tổng hợp của ứng dụng. Trạng thái nhiệt Android là 0 khi chuẩn bị và 1
trong các mẫu theo dõi khi chạy. Thiết bị đang sạc. Dữ liệu chỉ đại diện
cho thiết bị và fixture đã thử, không đo màn hình phức tạp của ứng dụng khác.
