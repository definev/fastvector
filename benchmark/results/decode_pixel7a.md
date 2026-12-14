# Giải nén dotLottie trên Pixel 7a

Ngày 15/12/2026, Pixel 7a thật, Android 17 arm64, Flutter profile,
Dart 3.15.0-219.0.dev, archive 4.6.0, decoder tại `a4a9221`.
Các lần kiểm tra Android thermal status đều ở mức 1. Nhiệt độ pin từ 36,3 đến 38,5 °C.

Xem [kết quả sau khi tích hợp decoder hybrid](decode_hybrid_pixel7a.md)
để đối chiếu ngưỡng 2 MiB với implementation cuối cùng.

## Kết luận

Với hai file lớn nhất, ưu tiên thử C nếu mục tiêu là giảm thời gian decode
và kiềm chế đỉnh RSS khi tải liên tiếp. Trên Phoenix ×12, C giảm 20% thời gian
trung vị và 44% mức tăng RSS đỉnh trung vị so với A. B có p95 tốt nhất ở
file này, nhưng hai trong sáu lượt đo RSS tăng hơn 92 MiB.
Với ba file nhỏ hơn, A có mức tăng RSS thấp nhất khi decode liên tiếp.
Dữ liệu này chưa đủ để đặt ngưỡng chuyển phương án theo dung lượng ZIP.
Morph chỉ lớn hơn Cosmos 1.901 byte sau nén, nhưng JSON lớn gấp 15 lần.

- **A** dùng nguyên `readDotLottieAnimation` của fastlottie_core, qua
  `package:archive` và native zlib.
- **B** gọi trực tiếp `ZLibCodec(raw: true).decoder.startChunkedConversion`
  với `BytesBuilder(copy: false)`. Sink giới hạn số byte ngay khi nhận từng khối.
- **C** dùng `RawZLibFilter.inflateFilter(raw: true)` và cấp trước một
  `Uint8List` đúng kích thước đã kiểm tra. Vẫn có các khối đầu ra tạm từ zlib.

## Thời gian

Mỗi ô là p50 / p95 tính bằng ms. Cột N là số mẫu mỗi phương án.
Gộp hai lần chạy, mỗi lần sáu lượt với đủ sáu hoán vị A/B/C và đảo chiều
thứ tự file sau mỗi lượt. Mỗi nhóm làm nóng thêm 1/8 số lần đo, làm tròn lên.
Tính trung vị trên từng mẫu, p95 lấy mẫu thứ ceil(0,95 × N) sau khi sắp xếp.

| File | ZIP (byte) | JSON (byte) | N | A · archive | B · codec | C · filter |
|---|---:|---:|---:|---:|---:|---:|
| Cosmos | 4393 | 10768 | 5400 | 0,142 / 0,411 | 0,124 / 0,368 | 0,128 / 0,468 |
| Morph | 6294 | 161619 | 1920 | 0,489 / 2,262 | 0,291 / 0,658 | 0,276 / 0,669 |
| Phoenix | 147199 | 681495 | 720 | 4,011 / 6,559 | 2,205 / 6,050 | 2,240 / 6,164 |
| Phoenix ×4 | 584730 | 2726261 | 216 | 13,227 / 17,502 | 9,213 / 15,211 | 7,925 / 14,460 |
| Phoenix ×12 | 1751257 | 8178561 | 96 | 32,932 / 50,353 | 26,599 / 35,188 | 26,358 / 38,986 |

Đo từ bytes trong RAM đến JSON UTF-8 của animation đã chọn, gồm đọc ZIP,
parse manifest, kiểm tra giới hạn, CRC, giữ theme tương thích và giải mã theme
ban đầu nếu có. Không tính đọc asset, tạo fixture, parse JSON animation,
compile, truyền qua isolate hoặc vẽ frame. Không suy ra jank từ phép đo này.

Cosmos dùng trực tiếp `cosmos.lottie` với Orbit và Coral. Bốn file còn lại
là ZIP dotLottie v2 tạo trong RAM ở mức nén 6, một animation, không theme.
Morph dùng `morph.json`. Phoenix lấy JSON từ `emoji_u1f426_200d_1f525.tgs`.
Hai ca tổng hợp nhân bản layer và precomp của Phoenix với ID riêng.
Trước mỗi lần chạy, app đối chiếu từng byte JSON và nội dung theme B/C với A.

## Bộ nhớ khi giữ một kết quả

Trung vị chênh lệch MiB của heap Dart cộng external sau GC giữa khi giữ
một kết quả và sau khi thả. Kết quả gồm JSON và thuộc tính theme đã chọn.
Cột `capacity` trong dữ liệu thô là kích thước buffer chứa JSON.

| File | A | B | C |
|---|---:|---:|---:|
| Cosmos | 0,012 | 0,012 | 0,012 |
| Morph | 0,250 | 0,154 | 0,154 |
| Phoenix | 1,000 | 0,650 | 0,650 |
| Phoenix ×4 | 4,000 | 2,600 | 2,600 |
| Phoenix ×12 | 8,000 | 7,800 | 7,800 |

Sau khi thả kết quả và yêu cầu GC, heap cộng external của isolate chính
nằm trong 9,306–9,312 MiB trên 90 nhóm. Chưa thấy tích lũy đáng kể ở đây.
Số đo này không bao gồm toàn bộ bộ nhớ native hay tổng số byte cấp phát.

## Mức tăng RSS đỉnh khi decode liên tiếp

Mỗi ô là trung vị (min–max) của sáu lượt, đơn vị MiB. Mỗi lượt lấy
`sampledPeak - rssStart` của cả chuỗi, thả kết quả sau từng lần decode.
Đo riêng với thời gian. Một isolate lấy mẫu theo timer 1 ms (11.348 mẫu),
kết hợp đọc RSS sau từng lần decode. Có thể bỏ sót đỉnh ngắn.
RSS gồm cả VM, Flutter, bộ cấp phát native và isolate đo. Các lượt chung
tiến trình có thể tái sử dụng bộ nhớ, nên chỉ so sánh trong cùng hàng.

| File | Lần/lượt | A | B | C |
|---|---:|---:|---:|---:|
| Cosmos | 150 | 7,60 (6,45–8,46) | 13,98 (13,50–14,10) | 13,41 (13,03–14,23) |
| Morph | 50 | 4,07 (3,78–4,98) | 11,87 (10,75–12,41) | 10,65 (9,68–12,79) |
| Phoenix | 20 | 4,38 (3,54–5,38) | 6,95 (5,70–8,02) | 8,54 (6,41–16,28) |
| Phoenix ×4 | 10 | 19,94 (9,12–22,25) | 9,31 (8,96–53,50) | 11,92 (5,77–16,93) |
| Phoenix ×12 | 6 | 33,91 (30,15–45,77) | 33,28 (23,98–92,93) | 19,11 (17,20–21,59) |

Với Phoenix ×12, trung vị RSS đỉnh tuyệt đối của tiến trình là 330,48 /
322,96 / 318,30 MiB cho A/B/C. Mức giảm 44% của C chỉ áp dụng cho phần
tăng thêm trong chuỗi. Với Phoenix ×4, RSS đỉnh tuyệt đối là 307,95 /
312,08 / 310,33 MiB. Lợi thế về phần tăng thêm ở hàng này phụ thuộc vào
RSS ban đầu và không thể hiện mức giảm tương ứng trên toàn tiến trình.

## Chạy lại

Từ gốc repo sau khi cài dependency, tạo bản sao decoder trong
`example/.dart_tool/decode_bench`. Khi đo ở `a4a9221`, A gọi trực tiếp
decoder production. Khi chạy lại trên nhánh đã tích hợp hybrid, A dùng bản
sao decoder bỏ qua nhánh hybrid để giữ nguyên đối chứng archive. B/C thay
cách giải nén DEFLATE và giữ kiểm tra kích thước, CRC.

```sh
python3 benchmark/prepare_decode.py
cd example
fvm flutter run --profile --no-pub -d "$DEVICE_ID" -t .dart_tool/decode_bench/main.dart
```

Chờ app hiện ready. Trong terminal khác ở gốc repo, đặt VM bằng URL
VM Service do Flutter in ra, dùng Node 22 trở lên.

```sh
node benchmark/decode.mjs "$VM" time > /tmp/time.jsonl
# Khởi động lại app cho lượt bộ nhớ và cập nhật VM.
node benchmark/decode.mjs "$VM" memory > /tmp/memory.jsonl
node benchmark/decode.mjs "$VM" time > /tmp/time2.jsonl
```

[Dữ liệu gốc](decode_pixel7a.jsonl) thêm trường `run` tương ứng với ba lần
chạy. Lượt `time` đầu dùng bản build trước khi thêm isolate lấy mẫu RSS.
Lượt `time2` dùng bản build có isolate này và chỉ bật lấy mẫu ở chế độ
`memory`. Cả hai lượt dùng cùng mã giải nén và không bật lấy mẫu trong lúc đo thời gian.
