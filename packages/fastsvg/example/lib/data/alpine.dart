import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

const hours = ['Dawn', 'Day', 'Sunset', 'Night'];
const hourIcons = [
  Icons.brightness_4_outlined,
  Icons.wb_sunny_outlined,
  Icons.wb_twilight_outlined,
  Icons.dark_mode_outlined,
];
const _keys = [
  'sky',
  'horizon',
  'light',
  'cloud',
  'ice',
  'rock',
  'far',
  'mid',
  'near',
  'ink',
  'water',
  'wood',
];
const _schemes = [
  [
    0xa29be1,
    0xffdbbe,
    0xfff9d5,
    0xffe4da,
    0xffede2,
    0xac82b4,
    0xaa7eb0,
    0x75559a,
    0x493c78,
    0x232047,
    0xe4c3e9,
    0xef916e,
  ],
  [
    0x55bce2,
    0xffedbd,
    0xfffbd6,
    0xfffef2,
    0xfffef5,
    0x749ac2,
    0x74a8bf,
    0x397f97,
    0x13616b,
    0x092e3d,
    0xa3eeeb,
    0xff7049,
  ],
  [
    0xfc7181,
    0xffcd74,
    0xfff9cb,
    0xffd69a,
    0xffdbab,
    0xda5868,
    0xed6960,
    0xb8405c,
    0x642553,
    0x241938,
    0xffaa77,
    0xff603c,
  ],
  [
    0x16133e,
    0x8571da,
    0xedfcff,
    0x947de7,
    0xc0bcff,
    0x6458ad,
    0x5a4b9f,
    0x383279,
    0x211e56,
    0x0c0c2b,
    0x8385ef,
    0xff8961,
  ],
];

Map<String, Color> skyColors(double hour) => {
  for (var i = 0; i < _keys.length; i++)
    _keys[i]: Color.lerp(
      Color(0xff000000 | _schemes[hour.floor()][i]),
      Color(0xff000000 | _schemes[hour.ceil()][i]),
      hour % 1,
    )!,
};

// The body is deliberately wider than the phone crop. Keep the tower near
// the sun so both stay within the portrait safe area.
final alpine = _landscape();
String _landscape() {
  final rng = math.Random(13);
  String trees(
    int start,
    int end,
    double Function(double) ground,
    double max,
    String color,
  ) {
    final out = StringBuffer('<g fill="var(--$color)">');
    for (
      double i = start.toDouble();
      i < end;
      i += max * .065 + rng.nextDouble() * max * .14
    ) {
      final h = (.18 + .82 * rng.nextDouble()) * max;
      out.write(
        '<use href="#fir" transform="translate(${i.round()} ${ground(i).round()}) scale(${(h / 100).toStringAsFixed(2)})"/>',
      );
    }
    return '${out.toString()}</g>';
  }

  final source =
      '''
<svg xmlns="http://www.w3.org/2000/svg" width="1440" height="440" viewBox="0 0 1440 440">
<defs>
 <linearGradient id="air" x2="0" y2="1"><stop stop-color="var(--sky,#fc7181)"/><stop offset="1" stop-color="var(--horizon,#ffcd74)"/></linearGradient>
 <linearGradient id="lake" x2="0" y2="1"><stop stop-color="var(--horizon,#ffcd74)"/><stop offset="1" stop-color="var(--water,#ffaa77)"/></linearGradient>
 <path id="fir" d="M0 0V-100L-6-77L-3-78L-11-61L-6-64L-16-44L-10-46L-21-25L-13-28L-24-10L-3-14V0H3V-14L23-11L14-20L19-19L9-37L17-33L7-56L12-54L5-73L8-71L0-100Z"/>
 <path id="bird" d="M-18-4Q-6-4 0 2Q6-6 17-7Q6-3 0 7Q-6 0-18-4"/>
</defs>
<rect width="1440" height="282" fill="url(#air)"/>
<g class="stars" fill="#fff">
${List.generate(84, (i) => '<circle cx="${rng.nextInt(1440)}" cy="${rng.nextInt(180)}" r="${i % 4 == 0 ? 1.6 : .8}"/>').join()}
</g>
<circle id="sun" cx="822" cy="143" r="86" fill="var(--light,#fff9cb)"/>
<g id="clouds" fill="var(--cloud,#ffd69a)" opacity=".72">
<path d="M-100 94H385L295 87L267 75H206L183 65H106L58 46H-100ZM420 109H603L532 100H467ZM893 77H1320V23L1245 40H1170L1151 50H1082L1045 65H973ZM670 155H858L802 149H724ZM873 125H1220L1147 116H1075L1047 106H993L966 117Z"/>
</g>
<path fill="var(--far)" d="M0 148L196 140L368 213L557 147L641 203L689 179L759 219L906 168L940 180L1159 99L1440 198V283H0Z"/>
<path fill="var(--rock)" d="M-10 110L204 150L277 126L304 134L430 44L473 85L493 90L541 135L555 132L737 253L750 281H0Z"/>
<path fill="var(--ice)" d="M262 166L430 44L473 85L493 90L541 135L555 132L640 190L553 155L535 163L474 111L490 142L444 106L430 152L418 126L371 182L393 115L368 136L377 111Z"/>
<path fill="var(--mid)" d="M0 87L125 105L187 147L227 159L279 193L326 176L397 197L415 191L493 222L522 217L713 289H0ZM812 276L949 219L1001 207L1093 171L1205 160L1353 57L1440 112V283Z"/>
<rect y="273" width="1440" height="167" fill="url(#lake)"/>
<g fill="var(--light)" opacity=".8">
${List.generate(34, (i) {
        final width = rng.nextInt(110) + 9;
        return '<rect x="${829 - width ~/ 2 + rng.nextInt(56) - 28}" y="${275 + i * 4}" width="$width" height="${1 + rng.nextInt(3)}"/>';
      }).join()}
</g>
<path fill="var(--near)" d="M0 125L147 166L208 212L310 217L454 269L684 306H0ZM923 294L1137 210L1440 125V298Z"/>
${trees(0, 470, (x) => 146 + x * .29, 60, 'near')}
${trees(470, 650, (x) => 206 + x * .16, 28, 'near')}
${trees(946, 1440, (x) => 683 - x * .4, 48, 'near')}
<g fill="var(--ink)" id="birds"><use href="#bird" transform="translate(640 86) rotate(12)"/><use href="#bird" transform="translate(688 113) scale(.7)"/><use href="#bird" transform="translate(607 117) rotate(-15) scale(.5)"/></g>
<g id="tower" transform="translate(1060 231)" fill="var(--ink)" stroke="var(--ink)" stroke-linejoin="round">
<path d="M-30 2L-43 86M30 2L43 86M-32 6L38 66M32 6L-38 66" stroke-width="7"/>
<path d="M-39-47H39V0H-39Z"/>
<path d="M-36-43H36V-17H-36Z" fill="var(--wood)"/>
<path d="M-34-40H34V-26H-34Z" fill="var(--light)"/>
<path d="M-22-44V-24M-7-44V-24M8-44V-24M23-44V-24M-56-14H56M-55 0V-15M55 0V-15M-46 0V-15M46 0V-15M23-50V-99" stroke-width="3"/>
<path fill="var(--wood)" d="M24-98L53-92L24-86Z"/>
<path d="M-61 0H61V7H-61ZM-55-45L-18-67H24L55-45Z"/>
</g>
<path fill="var(--ink)" d="M0 174L120 216L240 260L348 295L569 324L632 346L695 351L778 388L915 357L961 336L998 330L1019 306L1084 296L1200 249L1348 179L1440 126V440H0Z"/>
${trees(0, 376, (x) => 187 + x * .34, 162, 'ink')}
${trees(376, 740, (x) => 235 + x * .205, 52, 'ink')}
${trees(1104, 1440, (x) => 800 - x * .44, 154, 'ink')}
<g fill="var(--ink)"><use href="#fir" transform="translate(108 332) scale(3.3)"/><use href="#fir" transform="translate(222 330) scale(2.35)"/><use href="#fir" transform="translate(1283 327) scale(2.8)"/><use href="#fir" transform="translate(1379 330) scale(3.7)"/></g>
</svg>''';
  // Keep a complete sunset palette when the XML is copied out of Flutter.
  return source.replaceAllMapped(RegExp(r'var\(--([a-z]+)\)'), (match) {
    final key = match[1]!;
    final value = _schemes[2][_keys.indexOf(key)]
        .toRadixString(16)
        .padLeft(6, '0');
    return 'var(--$key,#$value)';
  });
}
