# FastSVG · Khảo sát trước khi triển khai

Ngày 17/12/2026, commit `bce2ec4`, macOS arm64, Dart 3.15.0-256.0.dev,
Flutter 3.52.0-1.0.pre-194 (`752df8b80a`). Đây là dữ liệu đầu vào cho
[kế hoạch FastSVG](../../doc/fastsvg.md). Chưa có phép đo tốc độ của FastSVG.

## Tần suất tính năng

Chạy từ thư mục gốc. [audit.py](audit.py) dùng Python 3 và chỉ đọc thư mục
mẫu cục bộ đáng tin cậy. Có thể chạy riêng `python3 benchmark/fastsvg/audit.py doc`.
Để lặp lại khảo sát đầy đủ với các bản package đã có trong Pub cache, chạy trong Bash hoặc Zsh.

```sh
cache="${PUB_CACHE:-$HOME/.pub-cache}/hosted/pub.dev"
python3 benchmark/fastsvg/audit.py doc \
  "$cache/flutter_svg-2.3.2" "$cache/jovial_svg-1.1.29" \
  "$cache/country_flags-4.1.2" "$cache/map_launcher-4.6.0"
```

| Nguồn theo thứ tự đọc | File | Trùng byte | Lỗi XML | Phân tích được |
|---|---:|---:|---:|---:|
| doc | 4 | 0 | 0 | 4 |
| flutter_svg | 86 | 0 | 2 | 84 |
| jovial_svg | 78 | 2 | 2 | 74 |
| country_flags | 266 | 0 | 0 | 266 |
| map_launcher | 32 | 1 | 0 | 31 |
| Tổng | 466 | 3 | 4 | 459 |

SHA-256 của chuỗi các digest nhị phân duy nhất đã sắp thứ tự, kể cả file lỗi,
là `cbdc4fd6d47e2a529e6cea51efdb2b369d12db55fd01aabc2fb1248da4cdeea2`.
Bốn file bị ElementTree từ chối là `invalid_dash_array.svg`, `male.svg`,
`exported_ids.svg` và `coverage3.svg`. Giữ chúng trong nhóm kiểm tra lỗi.

| Có mặt trong file | Số file | Có mặt trong file | Số file |
|---|---:|---|---:|
| `<path>` | 386 | `<clipPath>` | 107 |
| `<use>` | 86 | `<text>` | 42 |
| `<linearGradient>` | 42 | `<radialGradient>` | 24 |
| `gradientTransform` | 29 | `stroke-dasharray` | 14 |
| `<mask>` | 19 | `<image>` | 9 |
| `style` (thuộc tính) | 52 | `<style>` | 12 |
| `<marker>` | 3 | `<filter>` | 1 |

Mỗi tên cục bộ được đếm một lần mỗi file, kể cả trong defs chưa dùng.
Công cụ không xét cascade, giải tham chiếu hay kiểm tra pixel. Các nhóm có
thể giao nhau. Riêng cờ quốc gia chiếm 266/459 file và 87/107 file có clipPath.
Mẫu thử của thư viện có nhiều ca biên. Không suy rộng thành thị phần hoặc
tỷ lệ hỗ trợ SVG. Chưa sao chép asset của package khác vào repo.

## Thử nghiệm qua API công khai

Chạy `dart test` tại `packages/fastvector` (73 qua) và `flutter test --no-pub`
tại `packages/fastvector_flutter` (19 qua). Đây là test hạ tầng trên máy phát triển.
Các phép thử dưới đây chạy trong thư mục tạm, độc lập với hai bộ test đó.

### Một path, hai đích vẽ

Dùng `xml 7.0.1` đọc thuộc tính `d` của `#bolt-outline` trong
[logo.svg](../../doc/logo.svg). Nối bốn hàm của `path_parsing 1.1.0`
(`PathProxy`) với `DartVectorPath`. Gọi `writeSvgPathDataToPath` một lần.
Ở từng tỷ lệ, ghi scale đều và `drawBezierPath` màu trắng vào
`VectorCommandRecorder.portable()`. Replay lên bề mặt trong suốt của
`SoftwareVectorBackend(preferNative: false)` và `FlutterVectorCanvas` qua
`PictureRecorder → toImage → FlutterPixelBridge.fromImage` trong `flutter test`.

| Kích thước | Pixel có alpha ở ít nhất một ảnh | Alpha khác nhau | Trung bình độ lệch tuyệt đối alpha trên vùng có hình (0–255) |
|---|---:|---:|---:|
| 190×180 | 5.610 | 496 | 0,598 |
| 380×360 | 21.839 | 1.000 | 0,299 |
| 760×720 | 86.238 | 2.012 | 0,197 |

Không gặp pixel chênh 255. Thử nghiệm chỉ vẽ silhouette của một path.
Nó chưa kiểm tra style, gradient, mask, bộ lọc, độ đúng so với SVG gốc hoặc GPU thiết bị.

### Mask màu và nét chấm

- Vẽ hình vuông đen đục 16×16, phủ mask cùng kích thước bằng một màu đục.
  Dùng `compositeMatte(mode: MatteMode2D.luma)` và đọc alpha ở (8, 8).
  Với đỏ, lục, lam thuần, cả `preferNative: false` và `true` cho **76, 150, 29**.
  SVG tương ứng qua `rsvg-convert 2.61.4` cho **54, 183, 18**.
  Chênh lệch phù hợp với [hệ số luma hiện tại](../../packages/fastvector/lib/src/backend/vector_canvas.dart)
  và [quy tắc mask SVG](https://www.w3.org/TR/SVG11/masking.html#Masking).
  Logo dùng mask trắng nên cần giữ riêng phép thử màu này.
- Với đoạn dài 20, `dashPolyPath` trên polyline đã flatten, cycle 4, offset 0
  cho 0 contour với [0, 4] và 5 contour với [1, 3]. Khi vẽ SVG dưới đây bằng
  librsvg, hàng y=4 có 6 cụm pixel khác 0. Nếu chỉ stroke các contour trả về
  sẽ mất các chấm. Hãy kiểm tra cả cap vuông, butt, đường kín và offset âm.

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="8">
  <path d="M2 4H22" stroke="black" stroke-width="2"
        stroke-dasharray="0 4" stroke-linecap="round"/>
</svg>
```

### Bộ lọc của logo

Tạo biến thể chỉ bỏ hai thuộc tính `filter` trên `<use>`, giữ nguyên defs.
Lặp lại trong thư mục tạm với Dart đi kèm Flutter, librsvg và FFmpeg.

```sh
logo="$PWD/doc/logo.svg"
work=$(mktemp -d)
(
  cd "$work" || exit 1
  set -e
  cp "$logo" original.svg
  sed 's/ filter="url(#overlap-shadow)"//g' original.svg > plain.svg
  printf 'name: probe\nenvironment:\n  sdk: ^3.14.0\ndependencies:\n  vector_graphics_compiler: 1.3.9\n' > pubspec.yaml
  dart pub get
  for name in original plain; do
    dart run vector_graphics_compiler -i "$name.svg" -o "$name.vec"
    rsvg-convert "$name.svg" -o "$name.png"
    ffmpeg -loglevel error -i "$name.png" -pix_fmt rgba -f rawvideo "$name.rgba"
  done
  cmp original.vec plain.vec
  python3 - <<'PY'
from pathlib import Path
a, b = [Path(file).read_bytes() for file in ("original.rgba", "plain.rgba")]
assert len(a) == len(b) == 760 * 720 * 4
print(sum(a[i:i+4] != b[i:i+4] for i in range(0, len(a), 4)))
PY
)
```

Với compiler 1.3.9 và codec 1.2.0, hai file `.vec` giống từng byte (1.041 byte).
Cùng thử nghiệm với 1.3.4 và codec 1.1.13 cũng cho hai file giống nhau.
Riêng khi so hai ảnh do librsvg tạo, 72.049/547.200 pixel RGBA khác ít nhất
một kênh. Đây là phép đo ảnh hưởng của filter trong cùng một renderer.
Không dùng con số đó làm sai số giữa Flutter và librsvg. Từ
[compiler 1.3.6](https://pub.dev/packages/vector_graphics_compiler/changelog#136)
đã có blur, offset và merge. Logo yêu cầu thêm flood và composite.

## Bộ mẫu chuẩn PR 08 & Benchmark đối đầu

- Sinh 35 fixture chuẩn (20 P0, 6 P1 gồm `doc/logo.svg`, 3 P2 `<image>`/`<pattern>`, 6 lỗi/bảo mật) + golden PNG (`rsvg-convert`):
  `python3 benchmark/fastsvg/generate_goldens.py`
- Chạy pixel-diff với golden PNG:
  `python3 benchmark/fastsvg/diff_runner.py --actual-dir <dir> --tier all`
- Chạy benchmark Dart AOT + C11 SIMD:
  `dart build cli --target=benchmark/fastsvg/bench_aot.dart -o build/bench/fastsvg_aot && build/bench/fastsvg_aot/bundle/bin/bench_aot`
- Chạy benchmark đối đầu trực tiếp với `flutter_svg 2.3.2` (`vector_graphics_compiler 1.3.9`) và `jovial_svg 1.1.29`:
  `python3 benchmark/fastsvg/run_vs_competitors.py`
