import 'dart:async';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastlottie_core/src/network/network_io.dart';
import 'package:test/test.dart';

import '../../../test/fixture_support.dart' show bytes, fixture;
import 'dotlottie_fixtures.dart' show twoAnimations;

class _PassthroughHttpOverrides extends HttpOverrides {}

void main() {
  final loader = LottieScene.networkLoader();
  setUp(() {
    final previous = HttpOverrides.current;
    HttpOverrides.global = _PassthroughHttpOverrides();
    addTearDown(() => HttpOverrides.global = previous);
  });

  test(
    'dotLottie shares raw cache but distinguishes animation choices',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'fastlottie_bundle_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final bytes = twoAnimations();
      var hits = 0;
      server.listen((request) async {
        hits++;
        request.response.add(bytes);
        await request.response.close();
      });
      final uri = Uri.parse('http://127.0.0.1:${server.port}/bundle');
      Future<LottieScene> load(String id) => loader.loadNetwork(
        uri,
        sourceCacheDirectory: directory.path,
        options: FastLottieOptions(animationId: id),
      );
      final first = await load('first');
      addTearDown(first.dispose);
      final cached = await Future.wait([load('first'), load('second')]);
      for (final scene in cached) {
        addTearDown(scene.dispose);
      }
      expect(cached.map((scene) => scene.width), [32, 64]);
      await expectLater(load('missing'), throwsArgumentError);
      expect(hits, 1);
    },
  );

  test('rejecting a large response closes only its connection', () async {
    final previous = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previous);
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final rejectedConnection = Completer<void>();
    var connections = 0;
    server.listen((socket) {
      addTearDown(socket.destroy);
      final reject = connections++ == 0;
      socket.listen(
        (_) {
          socket.write(
            reject
                ? 'HTTP/1.1 200 OK\r\nContent-Length: 4096\r\n\r\n'
                : 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n'
                      'Connection: close\r\n\r\n{}',
          );
          if (!reject) unawaited(socket.close());
        },
        onDone: () {
          if (reject) rejectedConnection.complete();
          socket.destroy();
        },
      );
    });
    final uri = Uri.parse('http://127.0.0.1:${server.port}/');
    await expectLater(
      loader.fetchNetworkBytes(uri, maximumBytes: 64),
      throwsA(isA<FastLottieNetworkException>()),
    );
    await rejectedConnection.future.timeout(const Duration(seconds: 2));
    expect((await loader.fetchNetworkBytes(uri)).bytes, [123, 125]);
  });

  test('stalled headers and a stalled response body both time out', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      if (request.uri.path == '/body') {
        final response = request.response..contentLength = 5;
        response.write('a');
        await response.flush();
      }
    });
    for (final (path, phase) in [('/headers', 'headers'), ('/body', 'data')]) {
      await expectLater(
        platformFetchLottieBytes(
          Uri.parse('http://127.0.0.1:${server.port}$path'),
          responseTimeout: const Duration(milliseconds: 150),
        ),
        throwsA(
          isA<FastLottieNetworkException>().having(
            (error) => error.message,
            'message',
            contains(phase),
          ),
        ),
      );
    }
  });

  test(
    'redirects close their response body and protect request headers',
    () async {
      final first = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final second = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => first.close(force: true));
      addTearDown(() => second.close(force: true));
      first.listen((request) async {
        final response = request.response;
        if (request.uri.path == '/same-origin') {
          response.write(
            request.headers.value(HttpHeaders.authorizationHeader),
          );
          await response.close();
          return;
        }
        response.statusCode = HttpStatus.found;
        response.headers.set(
          HttpHeaders.locationHeader,
          request.uri.path == '/relative'
              ? '/same-origin'
              : 'http://127.0.0.1:${second.port}/target',
        );
        response.contentLength = 4096;
        response.write('x');
        await response.flush();
      });
      second.listen((request) async {
        expect(request.headers.value(HttpHeaders.authorizationHeader), isNull);
        request.response.write('ok');
        await request.response.close();
      });
      for (final (path, body) in [
        ('/relative', 'Bearer test'),
        ('/cross', 'ok'),
      ]) {
        final result = await loader
            .fetchNetworkBytes(
              Uri.parse('http://127.0.0.1:${first.port}$path'),
              headers: {HttpHeaders.authorizationHeader: 'Bearer test'},
            )
            .timeout(const Duration(seconds: 3));
        expect(String.fromCharCodes(result.bytes), body);
      }
    },
  );

  test(
    'loadNetwork skips or replaces a raw cache entry that cannot compile',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'fastlottie_bad_source_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var valid = false;
      var hits = 0;
      server.listen((request) async {
        hits++;
        request.response.add(
          valid ? bytes(fixture('icon')) : '<html>'.codeUnits,
        );
        await request.response.close();
      });
      final uri = Uri.parse('http://127.0.0.1:${server.port}/');
      Future<LottieScene> load() =>
          loader.loadNetwork(uri, sourceCacheDirectory: directory.path);

      await expectLater(load(), throwsFormatException);
      expect(directory.listSync(), isEmpty);
      await loader.fetchNetworkBytes(uri, sourceCacheDirectory: directory.path);
      expect(directory.listSync(), hasLength(1));
      valid = true;
      final composition = await load();
      expect((await load()).contentKey, composition.contentKey);
      expect(hits, 3);
    },
  );

  test(
    'loadNetwork honours cancellation during cached compilation and header snapshot',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'fastlottie_cancel_cached_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      String? seenHeader;
      server.listen((request) async {
        seenHeader = request.headers.value('x-token');
        request.response.add(bytes(fixture('many_shapes')));
        await request.response.close();
      });
      final uri = Uri.parse('http://127.0.0.1:${server.port}/');
      final headers = {'X-Token': 'initial'};
      final fetchFuture = loader.fetchNetworkBytes(
        uri,
        headers: headers,
        sourceCacheDirectory: directory.path,
      );
      headers['X-Token'] = 'mutated';
      await fetchFuture;
      expect(seenHeader, 'initial');

      final token = FastLottieCancelToken();
      final loadFuture = loader.loadNetwork(
        uri,
        headers: const {'X-Token': 'initial'},
        sourceCacheDirectory: directory.path,
        cancelToken: token,
      );
      unawaited(Future<void>.microtask(token.cancel));
      await expectLater(
        loadFuture,
        throwsA(isA<FastLottieNetworkCancelledException>()),
      );
    },
  );

  test(
    'fragment redirect loops and disallowed redirect schemes are rejected',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var loopHits = 0;
      server.listen((request) async {
        final response = request.response..statusCode = HttpStatus.found;
        if (request.uri.path == '/loop') {
          loopHits++;
          response.headers.set(
            HttpHeaders.locationHeader,
            '/loop#hop$loopHits',
          );
        } else {
          response.headers.set(
            HttpHeaders.locationHeader,
            'ftp://127.0.0.1/bad.tgs',
          );
        }
        await response.close();
      });

      await expectLater(
        loader.fetchNetworkBytes(
          Uri.parse('http://127.0.0.1:${server.port}/loop'),
        ),
        throwsA(
          isA<FastLottieNetworkException>().having(
            (error) => error.message,
            'message',
            contains('Redirect limit exceeded'),
          ),
        ),
      );
      expect(loopHits, 1);

      await expectLater(
        loader.fetchNetworkBytes(
          Uri.parse('http://127.0.0.1:${server.port}/scheme'),
        ),
        throwsA(
          isA<FastLottieNetworkException>().having(
            (error) => error.message,
            'message',
            contains('Disallowed redirect scheme'),
          ),
        ),
      );
    },
  );

  test(
    'LottieNetworkLoader.loadNetwork fetches TGS, caches raw payload on disk, and cancels sockets cleanly',
    () async {
      final previous = HttpOverrides.current;
      HttpOverrides.global = _PassthroughHttpOverrides();
      addTearDown(() => HttpOverrides.global = previous);

      final tgsBytes = const GZipEncoder().encode(bytes(fixture('icon')));

      var httpHits = 0;
      Completer<void>? releaseSlowRequest;
      var serverSawSlowHit = Completer<void>();

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((request) async {
        httpHits++;
        if (request.uri.path == '/sticker.tgs') {
          request.response.headers.contentType = ContentType(
            'application',
            'x-tgsticker',
          );
          request.response.contentLength = tgsBytes.length;
          request.response.add(tgsBytes);
          await request.response.close();
        } else if (request.uri.path == '/slow.tgs') {
          if (!serverSawSlowHit.isCompleted) serverSawSlowHit.complete();
          final gate = releaseSlowRequest;
          if (gate != null) {
            await gate.future.timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
          }
          try {
            request.response.add(tgsBytes);
            await request.response.close();
          } catch (_) {
            // Expected when client aborts socket early.
          }
        } else {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
        }
      });

      final tempDir = Directory.systemTemp.createTempSync('fastlottie_net_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final uri = Uri.parse(
        'http://${server.address.address}:${server.port}/sticker.tgs',
      );
      final comp = await loader.loadNetwork(
        uri,
        sourceCacheDirectory: tempDir.path,
      );
      expect(comp.isStatic, isFalse);
      expect(comp.end - comp.start, greaterThan(0));
      expect(httpHits, 1);

      // Second load hits raw URL disk cache without touching HTTP server.
      final cachedComp = await loader.loadNetwork(
        uri,
        sourceCacheDirectory: tempDir.path,
      );
      expect(cachedComp.contentKey, comp.contentKey);
      expect(httpHits, 1);

      // Clearing URL disk cache forces a fresh HTTP download next time.
      await loader.clearNetworkDiskCache(tempDir.path);
      await loader.loadNetwork(uri, sourceCacheDirectory: tempDir.path);
      expect(httpHits, 2);

      // HTTP 404 propagates descriptive FastLottieNetworkException.
      final missingUri = Uri.parse(
        'http://${server.address.address}:${server.port}/missing.tgs',
      );
      await expectLater(
        loader.loadNetwork(missingUri),
        throwsA(
          isA<FastLottieNetworkException>().having(
            (e) => e.statusCode,
            'statusCode',
            HttpStatus.notFound,
          ),
        ),
      );

      // In-flight cancelToken aborts active HTTP socket cleanly.
      releaseSlowRequest = Completer<void>();
      final token = FastLottieCancelToken();
      final slowUri = Uri.parse(
        'http://${server.address.address}:${server.port}/slow.tgs',
      );
      final slowFuture = loader.loadNetwork(slowUri, cancelToken: token);
      await serverSawSlowHit.future;
      token.cancel();
      await expectLater(
        slowFuture,
        throwsA(isA<FastLottieNetworkCancelledException>()),
      );
      releaseSlowRequest.complete();
    },
  );

  test(
    'cancelling after the first response chunk completes the fetch',
    () async {
      final previous = HttpOverrides.current;
      HttpOverrides.global = _PassthroughHttpOverrides();
      addTearDown(() => HttpOverrides.global = previous);

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final firstChunk = Completer<void>();
      final finish = Completer<void>();
      addTearDown(() async {
        finish.complete();
        await server.close(force: true);
      });
      server.listen((request) async {
        final response = request.response..contentLength = 8193;
        response.add(List<int>.filled(8192, 0));
        await response.flush();
        firstChunk.complete();
        await finish.future;
        try {
          response.add([0]);
          await response.close();
        } catch (_) {
          // The client may have closed the connection during cancellation.
        }
      });

      final token = FastLottieCancelToken();
      final uri = Uri.parse('http://127.0.0.1:${server.port}/emoji.tgs');
      final fetch = loader.fetchNetworkBytes(uri, cancelToken: token);
      final cancelled = expectLater(
        fetch.timeout(const Duration(seconds: 2)),
        throwsA(isA<FastLottieNetworkCancelledException>()),
      );
      await firstChunk.future;
      // Give the loopback client time to subscribe to the partial body.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      token.cancel();
      await cancelled;
    },
  );

  test(
    'async source cache recreates deleted cache dir and ignores oversized entries',
    () async {
      final previous = HttpOverrides.current;
      HttpOverrides.global = _PassthroughHttpOverrides();
      addTearDown(() => HttpOverrides.global = previous);

      final tgsBytes = const GZipEncoder().encode(bytes(fixture('icon')));
      var httpHits = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        httpHits++;
        request.response.contentLength = tgsBytes.length;
        request.response.add(tgsBytes);
        await request.response.close();
      });

      final tempDir = Directory.systemTemp.createTempSync('fastlottie_net_io_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final cachePath = '${tempDir.path}/nested_cache';
      final uri = Uri.parse(
        'http://${server.address.address}:${server.port}/recreate.tgs',
      );

      final first = await loader.fetchNetworkBytes(
        uri,
        sourceCacheDirectory: cachePath,
      );
      expect(first.fromDiskCache, isFalse);
      expect(httpHits, 1);

      final second = await loader.fetchNetworkBytes(
        uri,
        sourceCacheDirectory: cachePath,
      );
      expect(second.fromDiskCache, isTrue);
      expect(second.bytes, tgsBytes);
      expect(httpHits, 1);

      // Externally deleting the cache directory must not break subsequent writes.
      Directory(cachePath).deleteSync(recursive: true);
      final third = await loader.fetchNetworkBytes(
        uri,
        sourceCacheDirectory: cachePath,
      );
      expect(third.fromDiskCache, isFalse);
      expect(httpHits, 2);
      expect(
        (await loader.fetchNetworkBytes(
          uri,
          sourceCacheDirectory: cachePath,
        )).fromDiskCache,
        isTrue,
      );

      // An oversized cached file falls back to network and fails maximumBytes check.
      await expectLater(
        loader.fetchNetworkBytes(
          uri,
          sourceCacheDirectory: cachePath,
          maximumBytes: tgsBytes.length - 1,
        ),
        throwsA(isA<FastLottieNetworkException>()),
      );
    },
  );
}
