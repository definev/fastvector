# Đổi opacity và scale khi đang phát trên Pixel 7a

**Orbit ×16, vector, 90 Hz.** Khi đổi opacity hoặc scale của 16 layer ở mỗi tick,
thời gian cập nhật p95 giảm khoảng 96%. Cả ba ca chỉnh layer đều hết frame
UI vượt 11,11 ms trong lượt đo lại. Android vẫn ghi nhận vài khoảng hiển thị dài.

## Trước và sau tối ưu

| Orbit ×16 | API p95 (ms) | UI p95 (ms) | UI quá 11,11 ms / 1.800 | Self Jank | Khoảng hiển thị >16,67 ms | Heap cuối sau GC (MiB) |
|---|---:|---:|---:|---:|---:|---:|
| Opacity | 8,97 → 0,31 | 16,27 → 5,81 | 242 → 0 | 26 → 0 | 201 → 1 | 6,982 → 6,434 |
| Scale | 8,26 → 0,29 | 15,07 → 5,69 | 234 → 0 | 19 → 0 | 200 → 3 | 6,962 → 6,430 |
| Color + opacity + scale | 9,19 → 0,32 | 15,92 → 5,65 | 236 → 0 | 21 → 0 | 209 → 1 | 6,979 → 6,434 |

[Đối chứng trước tối ưu](properties_pixel7a.md) dùng thư viện ở
`d0864f8`. Bản mới chỉ sao chép các layer cấp đầu của template cho
`FastLottieComposition.withStyle`. Khi chuyển player vector, các layer mới
nhận lại geometry, paint và precomp riêng của player trước. Tạo lại transform,
liên kết parent và matte, bounds và lệnh vẽ để bỏ ma trận và alpha đã tính sẵn.
Khi đổi cả ba, số đối tượng `_Style` sau GC giảm từ 1.664 xuống 832,
`_Compiler` từ 4 xuống 3. Heap cao hơn chỉ phát cùng lượt khoảng 0,31 MiB,
trong đó riêng bật index đã chênh khoảng 0,30 MiB.

Áp dụng cho opacity và scale của layer gốc, kể cả khi kết hợp với màu theo
slot có timing tương thích. Phép nhân có thể giữ keyframe gốc. Thay track
động bằng hằng số, thêm chuỗi keyframe, chỉnh group hoặc paint lồng nhau
vẫn dùng bản sao đầy đủ. Kết quả này đo Flutter vector. API headless
`LottieScene.withStyle` và đường tạo content key, worker, cache ảnh vẫn
cần scene đã áp dụng các giá trị.

## Kiểm soát khi không dùng dynamic properties

Ngày 14/12/2026, cài luân phiên bản mới, cũ, cũ, mới trên cùng Pixel 7a.
Cùng benchmark và scene Orbit ×16, cùng SDK và lockfile, khởi động lại app
mỗi lần. Chạy 120 tick làm nóng và 2 × 900 tick đo mỗi lần. Trạng thái
nhiệt Android từ 0 lên 1. [Dữ liệu 4 lượt](layer_edits_control.jsonl).

| Chỉ phát, không index | Trước | Sau |
|---|---:|---:|
| UI p50 (ms) | 0,564 | 0,559 |
| UI p95 (ms) | 7,87 | 7,96 |
| Raster p95 (ms) | 6,64 | 6,67 |
| Frame UI / raster vượt ngân sách trên 3.600 | 14 / 2 | 3 / 3 |
| Tick trễ | 5 | 4 |
| Heap sau GC (MiB) | 6,114 | 6,118 |
| RSS đỉnh lấy mẫu (MiB) | 269,97 | 265,32 |

Lấy trung vị của bốn lượt 900 tick cho từng chỉ số thời gian và bộ nhớ,
cộng dồn các bộ đếm. UI p95 từng lượt nằm trong 6,62–10,15 ms trước và
6,94–8,37 ms sau. Chênh lệch trung vị 0,093 ms nhỏ so với độ dao động này.
Heap sau GC tăng 4.480 byte trong cả hai cặp. Cả hai bản đều giữ 0
`_PropertyIndex`, 0 `LottieValue`, 1 composition, 2 compiler, 441 track và
832 paint. Không có trường dữ liệu mới trên layer, transform hay paint.
Chưa thấy hồi quy rõ rệt. Phép đo không chứng minh mọi chi phí bằng nhau.

## Chi tiết đo ngày 13/12/2026

Pixel 7a, Android 17 arm64, Flutter profile, Impeller/Vulkan, Dart
3.15.0-219.0.dev, 90 Hz, DPR 2,444. Dùng [cùng phương pháp và fixture](properties_pixel7a.md#phương-pháp)
với lần trước. Mỗi ca 120 tick làm nóng và 2 × 900 tick đo, trừ lượt dài
3.600 tick. Mỗi cột thời gian ghi p95 cao hơn của hai lượt, tính bằng ms.
UI gồm cả API. Đếm riêng UI và raster quá 11,11 ms, tick trễ trên 16,67 ms.
Heap đo sau GC ở cuối warmup và từng lượt. RSS là bộ nhớ cả tiến trình,
phụ thuộc thứ tự chạy và bộ nhớ allocator giữ lại. Không ép GC giữa các tick.

[Dữ liệu Flutter và VM](layer_edits_pixel7a.jsonl) gồm các lượt theo thứ tự
`stress`, `properties`, `soak`, `properties-raster`, `repeat`. Có 48.600
FrameTiming ngoài warmup nếu tính cả hai lượt stress. Một ứng dụng khác
ở foreground trước khi lượt stress đầu vào warmup và trace dừng sớm.
Lượt đó có UI p95 10,06 ms cho ca chỉ phát và 5,88 / 5,42 / 5,54 ms cho
opacity, scale và cả ba. Dùng lần chạy lại toàn bộ stress (`repeat`) để
đối chiếu với Perfetto. Lần này riêng ca chỉ phát có 11 frame UI quá
ngân sách so với 0 ở đối chứng ban đầu, nên có thêm phép đo luân phiên ở trên.

### Orbit ×16 vector, lượt đo lại

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 8,19 | 7,02 | 11 / 0 | 0 | 6,126 → 6,126 → 6,126 | 275,0 |
| Chỉ bật index | — | 9,14 | 6,96 | 12 / 0 | 0 | 6,427 → 6,427 → 6,427 | 269,9 |
| Color | 0,34 | 5,73 | 7,16 | 0 / 0 | 0 | 6,129 → 6,129 → 6,129 | 269,9 |
| Opacity | 0,31 | 5,81 | 6,73 | 0 / 0 | 0 | 6,434 → 6,434 → 6,434 | 271,1 |
| Scale | 0,29 | 5,69 | 6,86 | 0 / 1 | 0 | 6,430 → 6,430 → 6,430 | 272,6 |
| Cả ba | 0,32 | 5,65 | 6,82 | 0 / 1 | 0 | 6,435 → 6,434 → 6,434 | 274,1 |

[FrameTimeline](layer_edits_pixel7a_frames.csv) lấy từ [truy vấn Perfetto](properties_pixel7a.sql).
Lọc các đợt dài khoảng 10 giây cho stress và 40 giây cho lượt dài. Có thể
gồm vài frame chuyển trạng thái ở biên. Với scale, có 194 nhãn Buffer
Stuffing và 1 Late Present. Không có Dropped hay Self Jank trong ba ca
chỉnh layer. Một tick Flutter có thể không tạo buffer mới, nhất là khi chỉ
phát animation 30 fps. Không cộng tick trễ, Self Jank và khoảng hiển thị dài.

### Orbit vector

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,91 | 3,48 | 0 / 0 | 1 | 5,652 → 5,660 → 5,660 | 277,4 |
| Chỉ bật index | — | 1,51 | 3,14 | 0 / 0 | 0 | 5,670 → 5,678 → 5,678 | 277,0 |
| Color | 0,13 | 2,31 | 3,10 | 0 / 0 | 0 | 5,648 → 5,648 → 5,648 | 273,5 |
| Opacity | 0,25 | 2,91 | 3,11 | 0 / 0 | 0 | 5,668 → 5,668 → 5,668 | 271,4 |
| Scale | 0,22 | 2,81 | 3,21 | 0 / 1 | 0 | 5,668 → 5,668 → 5,668 | 274,2 |
| Cả ba | 0,30 | 3,01 | 3,12 | 0 / 0 | 0 | 5,668 → 5,668 → 5,668 | 276,1 |

### Orbit vector liên tục trong khoảng 40 giây mỗi ca

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,56 | 3,44 | 0 / 0 | 1 | 5,651 → 5,659 | 275,8 |
| Cả ba | 0,27 | 2,74 | 2,88 | 0 / 0 | 0 | 5,668 → 5,668 | 275,3 |

Khi đổi cả ba, UI p95 giảm từ 3,93 xuống 2,74 ms. Perfetto ghi nhận 2
khoảng dài trên 3.602 frame Impeller, 1 Late Present, 291 Buffer Stuffing
và 0 Self Jank. Heap sau GC ổn định trong khoảng đo này.

### Orbit raster

| Cập nhật | API p95 | UI p95 | Raster p95 | Quá ngân sách UI / raster | Tick trễ | Heap sau GC (MiB) | RSS đỉnh (MiB) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Chỉ phát | — | 1,39 | 2,39 | 0 / 0 | 5 | 9,780 → 12,040 → 12,040 | 285,2 |
| Color | 0,09 | 2,26 | 3,64 | 1 / 0 | 0 | 21,175 → 48,074 → 50,338 | 346,6 |
| Opacity | 0,14 | 2,31 | 3,70 | 0 / 0 | 0 | 22,198 → 39,702 → 44,601 | 349,1 |
| Scale | 0,15 | 2,49 | 3,82 | 0 / 0 | 0 | 20,708 → 32,377 → 36,095 | 350,7 |
| Cả ba | 0,17 | 2,42 | 3,55 | 0 / 1 | 0 | 21,455 → 49,607 → 50,392 | 370,7 |

| Cập nhật | Hit / miss | Cache nén (MiB) | Heap sau nghỉ → tháo widget (MiB) |
|---|---:|---:|---:|
| Chỉ phát | 640 / 5 | 3,43 | 12,04 → 5,61 |
| Color | 3 / 1923 | 31,93 | 50,34 → 5,60 |
| Opacity | 13 / 1913 | 26,76 | 44,60 → 5,60 |
| Scale | 11 / 1915 | 18,08 | 36,09 → 5,60 |
| Cả ba | 3 / 1923 | 31,93 | 50,39 → 5,61 |

Hit và miss tính cả warmup và một giây nghỉ. Khi đổi liên tục cả ba,
chỉ 3/1.926 lượt tra cache trúng. Với raster, heap vẫn tăng trong khi
cache đầy dần. Tháo widget và dispose cache đưa heap về khoảng 5,6 MiB.
Nên dùng vector khi chỉnh liên tục. Không suy rộng ra mọi animation.

## Kiểm tra bổ sung trên macOS arm64

[Đo luân phiên Dart AOT](layer_edits_default.csv) trên 10 TGS mặc định
128 × 128, theo [hướng dẫn](style_report.md). Mỗi tick xử lý đủ 10 tệp.
Bản cũ dùng binary của lần đo sau khi thêm API và trước tối ưu layer.
Bảng ghi trung vị theo tiến trình. Checksum và các số byte output, coverage,
stroke outline và scratch pixel trùng nhau trong từng cặp render.

| Phép đo | Lượt × tick mỗi bản | p50 trước → sau (µs) | p95 trước → sau (µs) | RSS đỉnh trước → sau (MiB) |
|---|---:|---:|---:|---:|
| Workspace riêng | 12 × 160 | 1759,42 → 1786,52 | 1917,29 → 2135,56 | 48,29 → 48,37 |
| Workspace chung | 12 × 160 | 1760,83 → 1763,85 | 1963,44 → 1968,13 | 45,77 → 45,88 |
| Duyệt scene | 12 × 4000 | 74,81 → 74,50 | 91,02 → 92,44 | 61,80 → 61,86 |
| Workspace riêng | 24 × 480 | 1774,17 → 1775,08 | 1950,77 → 1929,63 | 48,25 → 48,33 |
| Workspace chung | 24 × 480 | 1755,29 → 1759,69 | 1989,50 → 1941,67 | 45,48 → 46,48 |

P95 workspace riêng tăng ở lượt ngắn. Lượt dài không lặp lại mức tăng này.
RSS của workspace chung tăng khoảng 1 MiB ở lượt dài dù dung lượng buffer
đo được giữ nguyên.

## Chạy lại

Khởi động [app và driver](properties_pixel7a.md#cách-chạy-lại). Dùng
`node benchmark/style.mjs "$VM" stress-control` cho mỗi lần khởi động ở
phép đối chứng. Để đo bản cũ, dùng cùng file `example/benchmark/style.dart`
và driver với thư viện tại `d0864f8`. Giữ app ở foreground trong suốt lượt đo.
