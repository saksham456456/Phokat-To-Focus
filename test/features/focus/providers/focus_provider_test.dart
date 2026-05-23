import 'package:flutter_test/flutter_test.dart';
import 'package:phokat_to_focus/features/focus/providers/focus_provider.dart';
import 'package:flutter/services.dart';
import 'package:fake_async/fake_async.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('com.example.phokat_to_focus/strict_mode');
  final List<MethodCall> log = <MethodCall>[];
  bool mockHasPermission = true;

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      log.add(methodCall);
      if (methodCall.method == 'requestOverlayPermission') {
        return mockHasPermission;
      }
      return null;
    });
    log.clear();
    mockHasPermission = true;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('FocusProvider Tests', () {
    test('Initial state should be idle with 25 minutes', () {
      final provider = FocusProvider();
      expect(provider.state, FocusState.idle);
      expect(provider.durationMinutes, 25);
      expect(provider.remainingSeconds, 25 * 60);
      expect(provider.formattedTime, '25:00');
      expect(provider.progress, 0.0);
      expect(provider.isStrictModeEnabled, false);
    });

    test('setDuration updates duration and remaining seconds in idle state', () {
      final provider = FocusProvider();
      provider.setDuration(10);
      expect(provider.durationMinutes, 10);
      expect(provider.remainingSeconds, 10 * 60);
      expect(provider.formattedTime, '10:00');
    });

    test('setDuration does not update duration when not in idle state', () {
      final provider = FocusProvider();
      provider.start();
      provider.setDuration(10);
      expect(provider.durationMinutes, 25);
      expect(provider.state, FocusState.running);
    });

    test('toggleStrictMode with permission enabled should update state', () async {
      final provider = FocusProvider();
      mockHasPermission = true;
      await provider.toggleStrictMode(true);
      expect(provider.isStrictModeEnabled, true);
      expect(log.first.method, 'requestOverlayPermission');
    });

    test('toggleStrictMode without permission should not update state', () async {
      final provider = FocusProvider();
      mockHasPermission = false;
      await provider.toggleStrictMode(true);
      expect(provider.isStrictModeEnabled, false);
    });

    test('start timer transitions state to running', () {
      final provider = FocusProvider();
      provider.start();
      expect(provider.state, FocusState.running);
    });

    test('start timer with strict mode calls startStrictMode', () async {
      final provider = FocusProvider();
      mockHasPermission = true;
      await provider.toggleStrictMode(true);
      log.clear();

      provider.start();
      expect(log.any((call) => call.method == 'startStrictMode'), true);
    });

    test('pause timer transitions state to paused and stops strict mode', () async {
      final provider = FocusProvider();
      await provider.toggleStrictMode(true);
      provider.start();
      log.clear();

      provider.pause();
      expect(provider.state, FocusState.paused);
      expect(log.any((call) => call.method == 'stopStrictMode'), true);
    });

    test('stop timer transitions state to idle and resets time', () {
      final provider = FocusProvider();
      provider.setDuration(10);
      provider.start();
      provider.stop();
      expect(provider.state, FocusState.idle);
      expect(provider.remainingSeconds, 10 * 60);
    });

    test('timer ticks and eventually finishes', () {
      fakeAsync((async) {
        final provider = FocusProvider();
        provider.setDuration(1); // 60 seconds
        provider.start();

        async.elapse(const Duration(seconds: 30));
        expect(provider.remainingSeconds, 30);
        expect(provider.state, FocusState.running);

        async.elapse(const Duration(seconds: 31));
        expect(provider.remainingSeconds, 0);
        expect(provider.state, FocusState.finished);
      });
    });

    test('timer handles large time jumps (suspended app scenario)', () {
      fakeAsync((async) {
        final provider = FocusProvider();
        provider.setDuration(25);
        provider.start();

        // Simulate app being suspended for 10 minutes
        async.elapse(const Duration(minutes: 10));

        // Next tick should account for the elapsed time
        // Note: FocusProvider's _tick is called by Timer.periodic(Duration(seconds: 1))
        // In fakeAsync, we need to let at least one periodic event fire.

        expect(provider.remainingSeconds, 15 * 60);
      });
    });

    test('reset calls stop', () {
      final provider = FocusProvider();
      provider.start();
      provider.reset();
      expect(provider.state, FocusState.idle);
    });
  });
}
