# Decoder dotLottie hybrid trên Pixel 7a

Ngày 15/12/2026, Android 17 arm64, Flutter profile, Dart 3.15.0-219.0.dev,
archive 4.6.0. Các lần kiểm tra Android thermal status đều ở mức 1.
Mã decoder đã đo nằm trong commit `3df121d` của PR #66.

**Trên native, dùng RawZLibFilter khi animation nén DEFLATE có JSON lớn hơn
2 MiB và không quá 16 MiB.** Giữ nguyên kiểm tra ngân sách trước khi cấp phát,
xử lý input theo khối 64 KiB, kiểm tra số byte đầu ra và CRC. Nếu người gọi
tăng ngân sách trên 16 MiB, entry vượt 16 MiB tiếp tục dùng archive để tránh
cấp trước buffer lớn theo header. Web, manifest, theme và entry lưu không nén
vẫn đi qua archive. Không đổi API công khai.

## Kiểm tra bản tích hợp

Mỗi ô so sánh archive → hybrid. N là số lần decode mỗi phương án.
Thời gian tính theo ms. ΔRSS là trung vị mức tăng RSS đỉnh của chuỗi decode
liên tục, tính theo MiB. Cột giữ lại là chênh lệch heap và external memory
sau GC khi còn giữ một kết quả so với khi thả, tính theo MiB.

| File | JSON (MiB) | N | p50 | p95 | ΔRSS | Giữ lại |
|---|---:|---:|---:|---:|---:|---:|
| Cosmos | 0,010 | 5400 | 0,168 → 0,152 | 0,413 → 0,345 | 7,115 → 7,309 | 0,012 → 0,012 |
| Morph | 0,154 | 1920 | 0,450 → 0,458 | 2,408 → 2,395 | 4,127 → 4,236 | 0,250 → 0,250 |
| Phoenix | 0,650 | 720 | 3,967 → 4,164 | 7,527 → 7,220 | 6,434 → 7,590 | 1,000 → 1,000 |
| Tiger ×2 | 0,817 | 288 | 5,141 → 5,175 | 9,243 → 9,485 | 5,711 → 4,574 | 1,000 → 1,000 |
| Tiger ×3 | 1,226 | 288 | 6,968 → 7,620 | 13,785 → 13,252 | 8,984 → 10,164 | 2,000 → 2,000 |
| Phoenix ×2 | 1,300 | 288 | 7,809 → 7,947 | 12,691 → 13,797 | 10,102 → 10,197 | 2,000 → 2,000 |
| Tiger ×4 | 1,634 | 288 | 7,622 → 7,927 | 13,358 → 12,056 | 10,846 → 10,865 | 2,000 → 2,000 |
| Phoenix ×3 | 1,950 | 288 | 9,107 → 9,146 | 14,331 → 14,187 | 9,158 → 7,471 | 2,000 → 2,000 |
| Tiger ×5 | 2,043 | 288 | 10,915 → 5,617 | 15,723 → 12,361 | 14,869 → 9,088 | 4,000 → 2,043 |
| Phoenix ×4 | 2,600 | 216 | 13,983 → 8,215 | 20,806 → 15,032 | 22,924 → 7,586 | 4,000 → 2,600 |
| Phoenix ×12 | 7,800 | 96 | 33,487 → 28,498 | 52,386 → 41,531 | 40,875 → 18,088 | 8,000 → 7,800 |

Trên ba file lớn, p50 giảm 15–49% và p95 đều giảm. Trung vị RSS đỉnh tuyệt đối
lần lượt là 294,98 → 294,73, 302,42 → 291,80 và 321,66 → 302,25 MiB.
RSS nền biến động nên ΔRSS giảm không đồng nghĩa mức giảm tương ứng trên
toàn tiến trình. Sau khi thả và GC, heap cộng external dao động 12,535–12,543 MiB.

Tám file còn lại đều dùng archive, cùng kích thước buffer ở cả hai bản.
Thời gian có dao động. Tiger ×3 tăng 9,3% ở p50 dù p95 giảm. Riêng Phoenix ×2
tăng 1,106 ms ở p95. Dữ liệu trên một thiết bị chưa đủ để kết luận các chênh
lệch nhỏ này do nhánh kiểm tra kích thước.

## Chọn ngưỡng

So sánh archive → RawZLibFilter dùng cho mọi entry DEFLATE như
[thử nghiệm ban đầu](decode_pixel7a.md). Đo 2.664 lần trên tám file trước
khi tích hợp. Hai ca ở 1,634 và 1,950 MiB có p95 tăng. Với Phoenix ×3,
ΔRSS cũng tăng hơn gấp đôi. Từ Tiger ×5 trở lên, p50, p95 và ΔRSS đều
giảm ở các mẫu đã đo. Ngưỡng 2 MiB là lựa chọn thực nghiệm trên tập file này.

| File | JSON (MiB) | p50 (ms) | p95 (ms) | ΔRSS (MiB) |
|---|---:|---:|---:|---:|
| Phoenix | 0,650 | 4,013 → 2,398 | 7,494 → 6,428 | 4,955 → 6,686 |
| Tiger ×2 | 0,817 | 5,548 → 2,779 | 9,187 → 7,044 | 7,734 → 6,852 |
| Tiger ×3 | 1,226 | 7,250 → 4,003 | 14,124 → 9,193 | 8,842 → 8,182 |
| Phoenix ×2 | 1,300 | 7,646 → 4,463 | 11,439 → 10,043 | 8,973 → 8,084 |
| Tiger ×4 | 1,634 | 8,848 → 5,446 | 13,776 → 13,919 | 13,111 → 10,164 |
| Phoenix ×3 | 1,950 | 9,223 → 6,830 | 13,306 → 14,238 | 7,627 → 17,008 |
| Tiger ×5 | 2,043 | 10,394 → 5,500 | 14,476 → 11,996 | 16,877 → 12,557 |
| Phoenix ×4 | 2,600 | 12,514 → 7,654 | 18,460 → 15,106 | 19,490 → 6,559 |

## Cách đo và chạy lại

Đo từ ZIP trong RAM đến JSON UTF-8 và thuộc tính theme ban đầu, trước khi
compile scene. Mỗi chế độ chạy sáu lượt đảo thứ tự hai phương án. Gộp hai
lần chạy timing của bản tích hợp (20.160 mẫu), lấy trung vị và p95 theo
thứ hạng ceil(0,95 × N). Đo bộ nhớ riêng bằng timer 1 ms ở isolate khác
cộng mẫu cuối mỗi lần decode. Đây là đỉnh lấy mẫu, có thể bỏ sót đỉnh ngắn.
Số lần decode mỗi chuỗi là 150 cho Cosmos, 50 cho Morph, 20 cho Phoenix,
10 cho Phoenix ×4, 6 cho Phoenix ×12 và 12 cho các file còn lại.

Giữ năm fixture ban đầu và thêm bản nhân layer từ Tiger
(`emoji_u1f405.tgs`) và Phoenix. Các file có dấu × là dữ liệu tổng hợp.
Kiểm tra JSON từng byte và nội dung theme trước khi đo. Bản hybrid gọi
trực tiếp mã production. Đối chứng dùng bản sao decoder trong thư mục tạm
với nhánh hybrid được bỏ qua. Trong lượt chọn ngưỡng trước khi tích hợp,
đối chứng gọi trực tiếp decoder cũ. Không so sánh chéo hai bộ đo.

Từ gốc repo, chạy `python3 benchmark/prepare_decode.py`, sau đó từ thư mục
`example` chạy `fvm flutter run --profile -d "$DEVICE_ID" --no-pub -t .dart_tool/decode_bench/main.dart`.
Chờ app báo ready. Đặt VM bằng URL VM Service và chạy từ gốc repo bằng Node 22+.

```sh
node benchmark/decode.mjs "$VM" memory threshold
node benchmark/decode.mjs "$VM" time threshold
# Khởi động lại app và cập nhật VM trước khi đo hybrid.
node benchmark/decode.mjs "$VM" memory hybrid
node benchmark/decode.mjs "$VM" time hybrid
node benchmark/decode.mjs "$VM" time hybrid
```

[Dữ liệu JSONL](decode_hybrid_pixel7a.jsonl) có trường `run` phân biệt
`threshold_mem`, `threshold_time`, `hybrid_mem`, `hybrid_time` và `hybrid_repeat`.
