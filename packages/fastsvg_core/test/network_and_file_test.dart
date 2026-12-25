import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

const _redSquareSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">'
    '<rect id="box" width="16" height="16" fill="#FF0000"/>'
    '</svg>';

const _blueSquareSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">'
    '<rect id="box" width="16" height="16" fill="#0000FF"/>'
    '</svg>';

void main() {
  group('SvgCompileOptions and SvgLimits equality', () {
    test('equal instances compare equal and share hashCode', () {
      const a = SvgCompileOptions(
        mode: SvgDiagnosticMode.strict,
        limits: SvgLimits(maxSourceBytes: 1024, maxDepth: 16),
        allowExternalImageRefs: true,
        systemLanguage: 'vi-VN',
      );
      final b = SvgCompileOptions(
        mode: SvgDiagnosticMode.strict,
        limits: SvgLimits(maxSourceBytes: 1024, maxDepth: 16),
        allowExternalImageRefs: true,
        systemLanguage: 'vi-VN',
      );
      const c = SvgCompileOptions(
        mode: SvgDiagnosticMode.tolerant,
        limits: SvgLimits(maxSourceBytes: 1024, maxDepth: 16),
        allowExternalImageRefs: true,
        systemLanguage: 'vi-VN',
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('FastSvgDocument.loadNetwork', () {
    late HttpServer server;
    late Uri baseUri;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUri = Uri.parse('http://127.0.0.1:${server.port}');
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('fetches and compiles a valid SVG over HTTP', () async {
      String? acceptHeader;
      server.listen((req) async {
        acceptHeader = req.headers.value(HttpHeaders.acceptHeader);
        req.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType('image', 'svg+xml')
          ..write(_redSquareSvg);
        await req.response.close();
      });

      final scene = await FastSvgDocument.loadNetwork(
        baseUri.resolve('/icon.svg'),
      );
      expect(scene.width, 16);
      expect(scene.height, 16);
      expect(acceptHeader, contains('image/svg+xml'));

      final backend = SoftwareVectorBackend();
      final surface = scene.renderToSurface(backend, 4, 4);
      try {
        final px = surface.copyBgraBytes();
        expect(px[0], 0); // B
        expect(px[1], 0); // G
        expect(px[2], 255); // R
        expect(px[3], 255); // A
      } finally {
        surface.dispose();
        backend.dispose();
      }
    });

    test('rejects non-HTTP(S) schemes before hitting network', () async {
      await expectLater(
        FastSvgDocument.loadNetwork(Uri.parse('file:///etc/passwd')),
        throwsA(isA<FastSvgNetworkException>()),
      );
      await expectLater(
        FastSvgDocument.loadNetwork(Uri.parse('data:image/svg+xml,<svg/>')),
        throwsA(isA<FastSvgNetworkException>()),
      );
    });

    test('throws FastSvgNetworkException with statusCode on 404', () async {
      server.listen((req) async {
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
      });

      await expectLater(
        FastSvgDocument.loadNetwork(baseUri.resolve('/missing.svg')),
        throwsA(
          isA<FastSvgNetworkException>().having(
            (e) => e.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test(
      'strips sensitive headers on cross-origin redirect and blocks loops',
      () async {
        final server2 = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server2.close(force: true));

        String? forwardedAuth;
        String? forwardedCookie;
        String? forwardedCustom;
        server2.listen((req) async {
          forwardedAuth = req.headers.value(HttpHeaders.authorizationHeader);
          forwardedCookie = req.headers.value(HttpHeaders.cookieHeader);
          forwardedCustom = req.headers.value('x-trace');
          req.response
            ..statusCode = HttpStatus.ok
            ..write(_blueSquareSvg);
          await req.response.close();
        });

        server.listen((req) async {
          if (req.uri.path == '/redirect') {
            req.response
              ..statusCode = HttpStatus.found
              ..headers.set(
                HttpHeaders.locationHeader,
                'http://127.0.0.1:${server2.port}/final.svg',
              );
            await req.response.close();
          } else if (req.uri.path == '/loop') {
            req.response
              ..statusCode = HttpStatus.found
              ..headers.set(HttpHeaders.locationHeader, '/loop');
            await req.response.close();
          }
        });

        final scene = await FastSvgDocument.loadNetwork(
          baseUri.resolve('/redirect'),
          headers: const {
            'Authorization': 'Bearer secret',
            'Cookie': 'sid=abc',
            'X-Trace': 'ok',
          },
        );
        expect(scene.width, 16);
        expect(forwardedAuth, isNull);
        expect(forwardedCookie, isNull);
        expect(forwardedCustom, 'ok');

        await expectLater(
          FastSvgDocument.loadNetwork(baseUri.resolve('/loop')),
          throwsA(isA<FastSvgNetworkException>()),
        );
      },
    );

    test(
      'enforces maximumBytes on both Content-Length and streamed chunks',
      () async {
        server.listen((req) async {
          if (req.uri.path == '/known-large') {
            final payload = utf8.encode(_redSquareSvg + (' ' * 2048));
            req.response
              ..statusCode = HttpStatus.ok
              ..contentLength = payload.length
              ..add(payload);
            await req.response.close();
          } else {
            // Chunked transfer with unknown Content-Length (-1).
            req.response.statusCode = HttpStatus.ok;
            for (var i = 0; i < 10; i++) {
              req.response.add(Uint8List(256));
              await req.response.flush();
            }
            await req.response.close();
          }
        });

        await expectLater(
          FastSvgDocument.loadNetwork(
            baseUri.resolve('/known-large'),
            maximumBytes: 512,
          ),
          throwsA(isA<FastSvgNetworkException>()),
        );
        await expectLater(
          FastSvgDocument.loadNetwork(
            baseUri.resolve('/chunked-large'),
            maximumBytes: 512,
          ),
          throwsA(isA<FastSvgNetworkException>()),
        );
      },
    );

    test(
      'coalesces concurrent requests with reference-counted cancellation',
      () async {
        var hits = 0;
        final release = Completer<void>();
        server.listen((req) async {
          hits++;
          await release.future;
          req.response
            ..statusCode = HttpStatus.ok
            ..write(_redSquareSvg);
          await req.response.close();
        });

        final token1 = FastSvgCancelToken();
        final token2 = FastSvgCancelToken();
        final token3 = FastSvgCancelToken();
        final uri = baseUri.resolve('/shared.svg');

        final f1 = FastSvgDocument.loadNetwork(uri, cancelToken: token1);
        final f2 = FastSvgDocument.loadNetwork(uri, cancelToken: token2);
        final f3 = FastSvgDocument.loadNetwork(uri, cancelToken: token3);

        // Cancel one waiter; the shared request must remain alive for f2 & f3.
        token1.cancel();
        await expectLater(f1, throwsA(isA<FastSvgNetworkCancelledException>()));

        release.complete();
        final scenes = await Future.wait([f2, f3]);
        expect(hits, 1);
        expect(identical(scenes[0], scenes[1]), isTrue);
      },
    );

    test(
      'caches only validated SVGs on disk, recovers corruption, and evicts LRU',
      () async {
        final tmpDir = await Directory.systemTemp.createTemp(
          'fastsvg_net_test_',
        );
        addTearDown(() async {
          if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
        });

        var hits = 0;
        var serveInvalid = false;
        server.listen((req) async {
          hits++;
          req.response.statusCode = HttpStatus.ok;
          if (serveInvalid) {
            req.response.write('<html>not svg</html>');
          } else if (req.uri.path == '/a.svg') {
            req.response.write(_redSquareSvg);
          } else {
            req.response.write(_blueSquareSvg);
          }
          await req.response.close();
        });

        // Invalid XML must fail and NOT be written to disk cache.
        serveInvalid = true;
        await expectLater(
          FastSvgDocument.loadNetwork(
            baseUri.resolve('/a.svg'),
            sourceCacheDirectory: tmpDir.path,
          ),
          throwsA(isA<SvgParseException>()),
        );
        expect(tmpDir.listSync(), isEmpty);

        // Valid SVG is fetched once, cached, and reused on second load without HTTP.
        serveInvalid = false;
        hits = 0;
        final first = await FastSvgDocument.loadNetwork(
          baseUri.resolve('/a.svg'),
          sourceCacheDirectory: tmpDir.path,
        );
        expect(hits, 1);
        expect(first.width, 16);

        final second = await FastSvgDocument.loadNetwork(
          baseUri.resolve('/a.svg'),
          sourceCacheDirectory: tmpDir.path,
        );
        expect(hits, 1); // Served from disk cache.
        expect(second.width, 16);

        // Corrupt the cached file on disk; loader must evict & recover from network.
        final cacheFiles = tmpDir.listSync().whereType<File>().toList();
        expect(cacheFiles.length, 1);
        await cacheFiles.first.writeAsString('<broken');

        final recovered = await FastSvgDocument.loadNetwork(
          baseUri.resolve('/a.svg'),
          sourceCacheDirectory: tmpDir.path,
        );
        expect(hits, 2);
        expect(recovered.width, 16);

        // Budget tight enough for only 1 SVG triggers LRU eviction of older file.
        await FastSvgDocument.loadNetwork(
          baseUri.resolve('/b.svg'),
          sourceCacheDirectory: tmpDir.path,
          maximumSourceCacheBytes: _blueSquareSvg.length + 16,
        );
        final remaining = tmpDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.fsvgcache'))
            .toList();
        expect(remaining.length, 1);

        await FastSvgDocument.clearNetworkDiskCache(tmpDir.path);
        final afterClear = tmpDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.fsvgcache'))
            .toList();
        expect(afterClear, isEmpty);
      },
    );

    test('supports custom network byte loader hook', () async {
      var calls = 0;
      final scene = await FastSvgDocument.loadNetwork(
        Uri.parse('https://example.invalid/custom.svg'),
        loader: (uri, {headers, cancelToken}) async {
          calls++;
          return Uint8List.fromList(utf8.encode(_blueSquareSvg));
        },
      );
      expect(calls, 1);
      expect(scene.width, 16);
    });
  });

  group('FastSvgDocument.loadFile', () {
    late Directory tmpDir;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('fastsvg_file_test_');
    });

    tearDown(() async {
      if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
    });

    test('reads and compiles a valid local SVG file', () async {
      final file = File('${tmpDir.path}/sample.svg');
      await file.writeAsString(_redSquareSvg);

      final stat = await FastSvgDocument.statFile(file.path);
      expect(stat.size, _redSquareSvg.length);

      final scene = await FastSvgDocument.loadFile(file.path);
      expect(scene.width, 16);
      expect(scene.height, 16);
    });

    test('rejects missing files, directories, and oversize files', () async {
      await expectLater(
        FastSvgDocument.loadFile('${tmpDir.path}/does_not_exist.svg'),
        throwsA(isA<FastSvgFileException>()),
      );
      await expectLater(
        FastSvgDocument.loadFile(tmpDir.path),
        throwsA(isA<FastSvgFileException>()),
      );

      final bigFile = File('${tmpDir.path}/big.svg');
      await bigFile.writeAsString(_redSquareSvg + (' ' * 1024));
      await expectLater(
        FastSvgDocument.loadFile(bigFile.path, maximumBytes: 64),
        throwsA(isA<FastSvgFileException>()),
      );
    });

    test('honors pre-cancelled FastSvgCancelToken', () async {
      final file = File('${tmpDir.path}/cancel.svg');
      await file.writeAsString(_redSquareSvg);
      final token = FastSvgCancelToken()..cancel();

      await expectLater(
        FastSvgDocument.loadFile(file.path, cancelToken: token),
        throwsA(isA<FastSvgNetworkCancelledException>()),
      );
    });
  });
}
