// Standardized cross-framework memory benchmark harness for fastlottie (Dart AOT + C/NEON).
import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastvector/kernels.dart';

typedef _MallocStatsNative = ffi.Void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Uint64>,
);
typedef _MallocStatsDart = void Function(
  ffi.Pointer<ffi.Void>,
  ffi.Pointer<ffi.Uint64>,
);

typedef _TaskInfoNative = ffi.Int32 Function(
  ffi.Uint32,
  ffi.Int32,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Uint32>,
);
typedef _TaskInfoDart = int Function(
  int,
  int,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Uint32>,
);

typedef _MemSample = ({int phys, int rss, int cInUse});

final class _OsMemProbe {
  _OsMemProbe()
    : _lib = Platform.isMacOS
          ? ffi.DynamicLibrary.open('/usr/lib/libSystem.B.dylib')
          : null {
    final lib = _lib;
    if (lib != null) {
      _mallocStats = lib.lookupFunction<_MallocStatsNative, _MallocStatsDart>(
        'malloc_zone_statistics',
      );
      _taskInfo = lib.lookupFunction<_TaskInfoNative, _TaskInfoDart>(
        'task_info',
      );
      _machTaskSelfPtr = lib.lookup<ffi.Uint32>('mach_task_self_');
      _mallocBuf = _calloc(1, 32).cast<ffi.Uint64>();
      // macOS arm64 task_vm_info_data_t: TASK_VM_INFO=22, count=93 (372 bytes),
      // offsetof(phys_footprint)=144 (uint64[18]), offsetof(resident_size)=40 (uint64[5]).
      _vmBuf = _calloc(1, 400).cast<ffi.Int32>();
      _countBuf = _calloc(1, 4).cast<ffi.Uint32>();
    }
  }

  static ffi.Pointer<ffi.Void> _calloc(int n, int sz) {
    final fn = ffi.DynamicLibrary.process()
        .lookupFunction<
          ffi.Pointer<ffi.Void> Function(ffi.Size, ffi.Size),
          ffi.Pointer<ffi.Void> Function(int, int)
        >('calloc');
    return fn(n, sz);
  }

  static void _free(ffi.Pointer<ffi.Void> p) {
    if (p == ffi.nullptr) return;
    final fn = ffi.DynamicLibrary.process()
        .lookupFunction<
          ffi.Void Function(ffi.Pointer<ffi.Void>),
          void Function(ffi.Pointer<ffi.Void>)
        >('free');
    fn(p);
  }

  final ffi.DynamicLibrary? _lib;
  _MallocStatsDart? _mallocStats;
  _TaskInfoDart? _taskInfo;
  ffi.Pointer<ffi.Uint32>? _machTaskSelfPtr;
  ffi.Pointer<ffi.Uint64> _mallocBuf = ffi.nullptr;
  ffi.Pointer<ffi.Int32> _vmBuf = ffi.nullptr;
  ffi.Pointer<ffi.Uint32> _countBuf = ffi.nullptr;

  _MemSample sample() {
    var phys = 0;
    var rss = ProcessInfo.currentRss;
    var cInUse = 0;
    final ti = _taskInfo;
    final selfPtr = _machTaskSelfPtr;
    if (ti != null && selfPtr != null && _vmBuf != ffi.nullptr) {
      _countBuf.value = 93;
      if (ti(selfPtr.value, 22, _vmBuf, _countBuf) == 0) {
        final u64 = _vmBuf.cast<ffi.Uint64>();
        phys = u64[18];
      }
    }
    final ms = _mallocStats;
    if (ms != null && _mallocBuf != ffi.nullptr) {
      ms(ffi.nullptr, _mallocBuf);
      cInUse = _mallocBuf[1];
    }
    return (phys: phys, rss: rss, cInUse: cInUse);
  }

  void dispose() {
    _free(_mallocBuf.cast<ffi.Void>());
    _free(_vmBuf.cast<ffi.Void>());
    _free(_countBuf.cast<ffi.Void>());
  }
}

typedef _FixtureSpec = ({
  String name,
  String category,
  String jsonPath,
  int totalFrames,
  List<int> frames,
});

List<_FixtureSpec> _parseManifest(String path, Set<String> filter) {
  final out = <_FixtureSpec>[];
  for (final line in File(path).readAsLinesSync()) {
    final t = line.trim();
    if (t.isEmpty || t.startsWith('#')) continue;
    final cols = t.split('\t');
    if (cols.length < 5) continue;
    if (filter.isNotEmpty && !filter.contains(cols[0])) continue;
    final totalFrames = math.max(1, int.parse(cols[3]));
    final maxOffset = math.max(0, totalFrames - 1);
    final consecCount = math.min(totalFrames, 25);
    final consecStart = totalFrames > 25 ? (totalFrames ~/ 4) : 0;
    final frames = [
      for (var i = 0; i < consecCount; i++)
        math.min(consecStart + i, maxOffset),
    ];
    out.add((
      name: cols[0],
      category: cols[1],
      jsonPath: cols[2],
      totalFrames: totalFrames,
      frames: frames,
    ));
  }
  return out;
}

int _fnv1a32(Uint32List words, int count) {
  var h = 0x811c9dc5;
  for (var i = 0; i < count; i++) {
    final w = words[i];
    h = ((h ^ (w & 0xff)) * 0x01000193) & 0xffffffff;
    h = ((h ^ ((w >>> 8) & 0xff)) * 0x01000193) & 0xffffffff;
    h = ((h ^ ((w >>> 16) & 0xff)) * 0x01000193) & 0xffffffff;
    h = ((h ^ ((w >>> 24) & 0xff)) * 0x01000193) & 0xffffffff;
  }
  return h;
}

int _countNonZero(Uint32List words, int count) {
  var nz = 0;
  for (var i = 0; i < count; i++) {
    if (words[i] != 0) nz++;
  }
  return nz;
}

void main(List<String> args) {
  var manifestPath = '';
  var size = 256;
  var rounds = 3;
  var copies = 1;
  var cycles = 1;
  var retainCoverage = true;
  var reuseDst = true;
  var baselineOnly = false;
  var filter = <String>{};

  for (final arg in args) {
    if (arg.startsWith('--manifest=')) {
      manifestPath = arg.substring('--manifest='.length);
    } else if (arg.startsWith('--size=')) {
      size = int.parse(arg.substring('--size='.length));
    } else if (arg.startsWith('--rounds=')) {
      rounds = int.parse(arg.substring('--rounds='.length));
    } else if (arg.startsWith('--cycles=')) {
      cycles = int.parse(arg.substring('--cycles='.length));
      if (cycles < 1) throw ArgumentError.value(cycles, 'cycles');
    } else if (arg.startsWith('--copies=')) {
      copies = int.parse(arg.substring('--copies='.length));
    } else if (arg.startsWith('--retain-coverage=')) {
      retainCoverage =
          int.parse(arg.substring('--retain-coverage='.length)) != 0;
    } else if (arg.startsWith('--reuse-dst=')) {
      reuseDst = int.parse(arg.substring('--reuse-dst='.length)) != 0;
    } else if (arg.startsWith('--baseline-only=')) {
      baselineOnly = int.parse(arg.substring('--baseline-only='.length)) != 0;
    } else if (arg.startsWith('--fixtures=')) {
      filter = arg
          .substring('--fixtures='.length)
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();
    }
  }

  if (manifestPath.isEmpty) exit(2);
  final fixtures = _parseManifest(manifestPath, filter);
  if (fixtures.isEmpty) exit(3);

  final engineName = reuseDst
      ? (retainCoverage ? 'fastlottie_session' : 'fastlottie_uncached')
      : 'fastlottie_workspace';

  final probe = _OsMemProbe();
  final payloads = <Uint8List>[
    for (final fx in fixtures) File(fx.jsonPath).readAsBytesSync(),
  ];

  final t0 = probe.sample();
  if (baselineOnly) {
    stdout.writeln(
      jsonEncode({
        'engine': engineName,
        'size': size,
        'rounds': rounds,
        'fixtures': fixtures.length,
        'copies': copies,
        'instances': fixtures.length * copies,
        'baseline_only': true,
        't0_phys': t0.phys,
        't1_phys': t0.phys,
        't2_phys': t0.phys,
        't3_phys': t0.phys,
        't0_rss': t0.rss,
        't1_rss': t0.rss,
        't2_rss': t0.rss,
        't3_rss': t0.rss,
        't0_c_in_use': t0.cInUse,
        't1_c_in_use': t0.cInUse,
        't2_c_in_use': t0.cInUse,
        't3_c_in_use': t0.cInUse,
        'max_rss_bytes': ProcessInfo.maxRss,
        'checksum': 0,
        'non_zero_pixels': 0,
      }),
    );
    probe.dispose();
    return;
  }

  // Repeat the complete lifecycle in one process, keeping input bytes
  // resident. Report the final cycle and the first post-dispose sample
  // without retaining a history that would itself affect the measurement.
  _MemSample? firstDisposed;
  int? firstChecksum;
  for (var cycle = 1; cycle <= cycles; cycle++) {
    final before = cycle == 1 ? t0 : probe.sample();
    // Phase 1 (T1): Compile all (fixtures * copies) scenes into RAM simultaneously.
    final loaded = <({RasterScene scene, int fxIndex})>[];
    for (var fi = 0; fi < fixtures.length; fi++) {
      for (var c = 0; c < copies; c++) {
        final scene = RasterScene.compileBytes(
          payloads[fi],
          const FastLottieOptions(),
        );
        loaded.add((scene: scene, fxIndex: fi));
      }
    }
    final t1 = probe.sample();

    // Phase 2 (T2): Render consecutive frames with 1 shared RasterWorkspace & output buffer.
    final pixelCount = size * size;
    final pixels = NativePixelBuffer(pixelCount);
    final ws = RasterWorkspace(
      initialHeight: size,
      preferNative: true,
      retainCoverage: retainCoverage,
      nativeStroke: true,
      temporalReuseDst: reuseDst,
    );

    var checksum = 0x811c9dc5;
    var totalNonZero = 0;
    for (final item in loaded) {
      final frames = fixtures[item.fxIndex].frames;
      final start = item.scene.start;
      for (var r = 0; r < rounds; r++) {
        for (final f in frames) {
          renderSceneSoftware(item.scene, start + f, pixels, size, size, ws);
        }
      }
      checksum ^= _fnv1a32(pixels.typedList, pixelCount);
      totalNonZero += _countNonZero(pixels.typedList, pixelCount);
    }
    final wsRetainedBytes = ws.retainedCoverageBytes;
    final wsScratchBytes = ws.scratchPixelBytes;
    final t2 = probe.sample();

    // Phase 3 (T3): Dispose everything and measure reclaim / leak.
    ws.dispose();
    pixels.dispose();
    for (final item in loaded) {
      item.scene.dispose();
    }
    loaded.clear();
    final t3 = probe.sample();

    firstDisposed ??= t3;
    firstChecksum ??= checksum;
    if (checksum != firstChecksum) {
      throw StateError('Checksum changed on cycle $cycle');
    }
    if (cycle != cycles) continue;
    stdout.writeln(
      jsonEncode({
        'engine': engineName,
        if (cycles > 1) ...{
          'cycles': cycles,
          'first_disposed_phys': firstDisposed.phys,
          'first_disposed_rss': firstDisposed.rss,
          'first_disposed_c_in_use': firstDisposed.cInUse,
        },
        'size': size,
        'rounds': rounds,
        'fixtures': fixtures.length,
        'copies': copies,
        'instances': fixtures.length * copies,
        'baseline_only': false,
        't0_phys': before.phys,
        't1_phys': t1.phys,
        't2_phys': t2.phys,
        't3_phys': t3.phys,
        't0_rss': before.rss,
        't1_rss': t1.rss,
        't2_rss': t2.rss,
        't3_rss': t3.rss,
        't0_c_in_use': before.cInUse,
        't1_c_in_use': t1.cInUse,
        't2_c_in_use': t2.cInUse,
        't3_c_in_use': t3.cInUse,
        'ws_retained_coverage_bytes': wsRetainedBytes,
        'ws_scratch_pixel_bytes': wsScratchBytes,
        'max_rss_bytes': ProcessInfo.maxRss,
        'checksum': checksum,
        'non_zero_pixels': totalNonZero,
      }),
    );
  }
  probe.dispose();
}
