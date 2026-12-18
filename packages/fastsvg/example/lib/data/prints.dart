import 'dart:math' as math;

const logo = '''<svg viewBox="0 0 40 40"><g stroke="#ff502e" stroke-width="6">
<path d="M20 0V40M0 20H40M6 6L34 34M6 34L34 6"/></g></svg>''';

String svg(String body) =>
    '<svg xmlns="http://www.w3.org/2000/svg" width="360" height="300" viewBox="0 0 360 300">\n$body\n</svg>';

final flower = svg('''
<style>.petal { fill: #fff9e7; } .leaf { fill: #65cb73; }</style>
<g stroke="#201c25" stroke-width="4" stroke-linejoin="round">
 <path id="stem" fill="#60b669" d="M167 146Q165 211 198 269H214Q177 185 181 142Z"/>
 <path class="leaf" id="left" d="M192 255Q105 267 68 193Q162 180 192 255Z"/>
 <path class="leaf" id="right" d="M190 233Q190 167 286 164Q268 237 190 233Z"/>
 <g pointer-events="none" fill="none" stroke-linecap="round"><path d="M187 250L107 211M193 230L249 188"/></g>
 <g transform="rotate(-13 166 123)">
 ${List.generate(10, (i) => '<path id="petal-${i + 1}" class="petal" transform="rotate(${i * 36} 166 123)" d="M147 91C113 17 211 1 185 91Z"/>').join('\n')}
 <circle id="face" fill="#ffbb19" cx="166" cy="123" r="52"/>
 <g pointer-events="none" fill="#201c25">
 <ellipse cx="151" cy="112" rx="3.5" ry="11"/><ellipse cx="181" cy="112" rx="3.5" ry="11"/>
 <path d="M139 132C145 157 187 157 193 132M135 134L143 130M189 130L197 134" fill="none" stroke-linecap="round"/>
 </g></g>
 <path id="sparkle" fill="#fff9e7" d="M270 39Q270 69 294 70Q270 72 270 99Q267 72 245 70Q267 69 270 39Z"/>
 <path id="star" fill="#fc623c" d="M76 128Q76 146 93 148Q76 149 76 169Q74 150 58 148Q74 146 76 128Z"/>
</g>''');

String ribbon({int loops = 3, double twist = 0.5, int effect = 0}) {
  final out = StringBuffer(
    '''
<defs>
 <linearGradient id="silk" x1="0" y1="0" x2=".88" y2="1" gradientTransform="rotate(${twist * 180} .5 .5)">
  <stop stop-color="#ffffbc"/><stop offset=".18" stop-color="#ff9e77"/>
  <stop offset=".42" stop-color="#fe51aa"/><stop offset=".62" stop-color="#932eff"/>
  <stop offset=".79" stop-color="#5e85ff"/><stop offset="1" stop-color="#81fcff"/>
 </linearGradient>
 <filter id="blur"><feGaussianBlur stdDeviation="${twist * 8 + .5}"/></filter>
 <filter id="shadow"><feDropShadow dx="3" dy="8" stdDeviation="4" flood-color="#f349a4"/></filter>
 <filter id="shift"><feColorMatrix type="hueRotate" values="${twist * 300}"/></filter>
</defs>
<g fill="none" stroke="url(#silk)" stroke-width="2.8" ${effect == 0 ? '' : 'filter="url(#${['', 'blur', 'shadow', 'shift'][effect]})"'}>''',
  );
  for (int i = 0; i < 86; i++) {
    final t = i / 85 * 2 * math.pi;
    final x = 180 + 78 * math.cos(t);
    final y = 150 + 63 * math.sin(t);
    final angle = t * 180 / math.pi * (loops / 2) + twist * 180;
    out.writeln(
      '<ellipse cx="0" cy="0" rx="57" ry="25" transform="translate(${x.toStringAsFixed(2)} ${y.toStringAsFixed(2)}) rotate(${angle.toStringAsFixed(2)})"/>',
    );
  }
  return svg('$out</g>');
}

String textile(int motif, double scale, double rotation, int mask) {
  final tile = [
    '<path d="M0 0H60A60 60 0 0 1 0 60Z" fill="#ff4d24"/><circle cx="30" cy="30" r="14" fill="#ffbabb"/>',
    '<path d="M0 0Q30 0 30 30Q30 0 60 0Q60 30 30 30Q60 30 60 60Q30 60 30 30Q30 60 0 60Q0 30 30 30Q0 0 0 0" fill="#ffbabb"/><circle cx="30" cy="30" r="9" fill="#ff4d24"/>',
    '<path fill="#ffbabb" d="M0 0H60L0 60Z"/><path fill="#ff4d24" d="M0 0H30L0 30ZM30 60H60V30Z"/>',
  ][motif];
  return svg(
    '''
<defs>
 <pattern id="tile" patternUnits="userSpaceOnUse" width="60" height="60" patternTransform="rotate($rotation) scale($scale)">
 <rect width="60" height="60" fill="#2c225f"/>$tile</pattern>
 <clipPath id="arch"><rect x="72" y="26" width="216" height="248" rx="108"/></clipPath>
 <radialGradient id="fade"><stop offset=".32" stop-color="white"/><stop offset="1" stop-color="black"/></radialGradient>
 <mask id="soft" mask-type="luminance"><rect width="360" height="300" fill="url(#fade)"/></mask>
</defs>
<rect width="360" height="300" fill="url(#tile)" ${['', 'clip-path="url(#arch)"', 'mask="url(#soft)"'][mask]}/>''',
  );
}

String trails(double dash, double offset, int cap) => svg('''
<defs><marker id="end" orient="auto" markerWidth="4" markerHeight="4" refX="3" refY="2">
<path d="M0 0L4 2L0 4L1 2Z" fill="context-stroke"/></marker></defs>
<g stroke-linecap="${['round', 'square', 'butt'][cap]}" stroke-width="6" stroke-dasharray="$dash 11" stroke-dashoffset="$offset" marker-end="url(#end)" fill="none">
${List.generate(7, (i) => '<path stroke="${['#ff6343', '#ff975d', '#ffda64', '#a1f5b6', '#5ed4f5', '#b1b0ff', '#edb2ff'][i]}" d="M32 ${107 + i * 19} C120 ${-63 + i * 23} 201 ${247 + i * 21} 324 ${65 + i * 19}"/>').join('\n')}
</g>''');

String planets(double overlap, int blend) => svg('''
<defs>
<radialGradient id="pearl" cx=".34" cy=".26" r=".73"><stop stop-color="#fff7bd"/><stop offset=".46" stop-color="#ff9c8d"/><stop offset="1" stop-color="#ff3754"/></radialGradient>
<linearGradient id="pool" x2=".8" y2="1"><stop stop-color="#9df5ef"/><stop offset=".7" stop-color="#4161ff"/><stop offset="1" stop-color="#812dff"/></linearGradient>
</defs>
<circle cx="${180 - overlap}" cy="128" r="90" fill="url(#pearl)"/>
<circle cx="${180 + overlap}" cy="172" r="90" fill="url(#pool)" style="mix-blend-mode:${['multiply', 'screen', 'difference', 'normal'][blend]}"/>
''');

const probe = '''<svg viewBox="0 0 80 80">
  <script>blocked()</script>
  <circle cx="40" cy="40" r="32" fill="#ff6239"/>
  <image href="https://example.org/photo.png"/>
</svg>''';
