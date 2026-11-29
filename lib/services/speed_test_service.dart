import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

enum SpeedTestPhase { idle, ping, download, upload, done, error }

// Holds the latest numbers and current step so the UI can update live.
class SpeedTestProgress {
  const SpeedTestProgress({
    required this.phase,
    this.pingMs,
    this.downloadMbps,
    this.uploadMbps,
    this.errorMessage,
  });

  final SpeedTestPhase phase;
  final int? pingMs;
  final double? downloadMbps;
  final double? uploadMbps;
  final String? errorMessage;
}

// Runs a 3-step speed test (ping -> download -> upload) using Cloudflare's
// public test endpoints. Because VPN traffic goes through our server first,
// this measures the real end-to-end speed of the active connection.
class SpeedTestService {
  static const _baseUrl = 'https://speed.cloudflare.com';
  static const _downloadBytes = 10 * 1024 * 1024; // 10 MB test file
  static const _uploadBytes = 2 * 1024 * 1024; // 2 MB dummy payload
  static const _timeout = Duration(seconds: 25);

  http.Client? _client;
  bool _cancelled = false;

  // Closing the HTTP client immediately aborts any in-flight request.
  void cancel() {
    _cancelled = true;
    _client?.close();
    _client = null;
  }

  Future<void> run(void Function(SpeedTestProgress) onProgress) async {
    cancel();
    _cancelled = false;
    final client = http.Client();
    _client = client;

    int? pingMs;
    double? downloadMbps;
    double? uploadMbps;

    void emit(SpeedTestPhase phase, [String? error]) {
      onProgress(
        SpeedTestProgress(
          phase: phase,
          pingMs: pingMs,
          downloadMbps: downloadMbps,
          uploadMbps: uploadMbps,
          errorMessage: error,
        ),
      );
    }

    try {
      // 1. Ping
      emit(SpeedTestPhase.ping);
      pingMs = await _measurePing(client);
      if (_cancelled) return;

      // 2. Download
      emit(SpeedTestPhase.download);
      downloadMbps = await _measureDownload(client, (mbps) {
        if (_cancelled) return;
        downloadMbps = mbps;
        emit(SpeedTestPhase.download);
      });
      if (_cancelled) return;

      // 3. Upload
      emit(SpeedTestPhase.upload);
      uploadMbps = await _measureUpload(client);
      if (_cancelled) return;

      emit(SpeedTestPhase.done);
    } on TimeoutException {
      if (!_cancelled) {
        emit(SpeedTestPhase.error, 'Speed test timed out. Please try again.');
      }
    } catch (_) {
      if (!_cancelled) {
        emit(SpeedTestPhase.error, 'Speed test failed. Check your network.');
      }
    } finally {
      client.close();
      if (_client == client) _client = null;
    }
  }

  Future<int> _measurePing(http.Client client) async {
    final uri = Uri.parse('$_baseUrl/__down?bytes=0');

    // Warmup call so DNS/TLS setup doesn't inflate the ping number.
    await client.get(uri).timeout(_timeout);

    var totalMs = 0;
    const runs = 4;
    for (var i = 0; i < runs; i++) {
      if (_cancelled) return 0;
      final watch = Stopwatch()..start();
      await client.get(uri).timeout(_timeout);
      watch.stop();
      totalMs += watch.elapsedMilliseconds;
    }
    return (totalMs / runs).round();
  }

  Future<double> _measureDownload(
    http.Client client,
    void Function(double mbps) onUpdate,
  ) async {
    final uri = Uri.parse('$_baseUrl/__down?bytes=$_downloadBytes');
    final response = await client
        .send(http.Request('GET', uri))
        .timeout(_timeout);

    if (response.statusCode >= 400) {
      throw Exception('Download failed (${response.statusCode})');
    }

    var bytes = 0;
    var lastUpdateMs = 0;
    final watch = Stopwatch()..start();

    // Stream chunks as they arrive so the UI updates live instead of waiting.
    await for (final chunk in response.stream.timeout(_timeout)) {
      if (_cancelled) break;
      bytes += chunk.length;

      final ms = watch.elapsedMilliseconds;
      if (ms - lastUpdateMs >= 200 && ms > 0) {
        lastUpdateMs = ms;
        onUpdate(_toMbps(bytes, ms));
      }
    }
    watch.stop();

    return _toMbps(bytes, watch.elapsedMilliseconds);
  }

  Future<double> _measureUpload(http.Client client) async {
    final uri = Uri.parse('$_baseUrl/__up');
    // technologiaaa
    // i was able to use list , but i search the data lists in darts , for make it efficent we can use this , because we know how much data is moving around
    final payload = Uint8List(_uploadBytes); // zero-filled dummy bytes

    final watch = Stopwatch()..start();
    final response = await client.post(uri, body: payload).timeout(_timeout);
    watch.stop();

    if (response.statusCode >= 400) {
      throw Exception('Upload failed (${response.statusCode})');
    }

    return _toMbps(_uploadBytes, watch.elapsedMilliseconds);
  }

  // Convert bytes / milliseconds into Megabits per second (Mbps).
  double _toMbps(int bytes, int ms) {
    if (ms <= 0) return 0;
    return (bytes * 8) / (ms * 1000);
  }
}
