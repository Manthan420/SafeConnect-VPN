import 'package:flutter_test/flutter_test.dart';
import 'package:vpn/services/speed_test_service.dart';

void main() {
  group('SpeedTestProgress & SpeedTestService', () {
    test('SpeedTestPhase contains all expected phases in order', () {
      expect(SpeedTestPhase.values, const [
        SpeedTestPhase.idle,
        SpeedTestPhase.ping,
        SpeedTestPhase.download,
        SpeedTestPhase.upload,
        SpeedTestPhase.done,
        SpeedTestPhase.error,
      ]);
    });

    test('SpeedTestProgress stores phase and optional metrics', () {
      const progress = SpeedTestProgress(
        phase: SpeedTestPhase.done,
        pingMs: 18,
        downloadMbps: 145.6,
        uploadMbps: 42.3,
      );

      expect(progress.phase, SpeedTestPhase.done);
      expect(progress.pingMs, 18);
      expect(progress.downloadMbps, 145.6);
      expect(progress.uploadMbps, 42.3);
      expect(progress.errorMessage, isNull);
    });

    test('SpeedTestProgress stores error message on error phase', () {
      const progress = SpeedTestProgress(
        phase: SpeedTestPhase.error,
        errorMessage: 'Speed test timed out. Please try again.',
      );

      expect(progress.phase, SpeedTestPhase.error);
      expect(progress.errorMessage, 'Speed test timed out. Please try again.');
    });

    test('cancel() can be called safely when no test is running', () {
      final service = SpeedTestService();
      expect(() => service.cancel(), returnsNormally);
    });
  });
}
