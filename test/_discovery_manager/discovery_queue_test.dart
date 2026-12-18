import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_chrome_cast/discovery.dart';
import 'package:flutter_test/flutter_test.dart';

///
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  for (final android in [false, true]) {
    final channel = MethodChannel(
      android
          ? 'com.felnanuke.google_cast.discovery_manager'
          : 'google_cast.discovery_manager',
    );
    late GoogleCastDiscoveryManagerPlatformInterface manager;
    setUp(() {
      manager = android
          ? GoogleCastDiscoveryManagerMethodChannelAndroid()
          : GoogleCastDiscoveryManagerMethodChannelIOS();
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });

    test('${channel.name} serializes a rapid open, close and reopen', () async {
      final calls = <String>[];
      final first = Completer<bool>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (calls.length == 1) return first.future;
        return true;
      });
      final done = Future.wait([
        manager.startDiscovery(),
        manager.stopDiscovery(),
        manager.stopDiscovery(),
        manager.startDiscovery(),
      ]);
      await pumpEventQueue();
      expect(calls, ['startDiscovery']);
      first.complete(true);
      await done;
      expect(calls, ['startDiscovery', 'stopDiscovery', 'startDiscovery']);
    });

    test('${channel.name} propagates failure and allows retry', () async {
      var attempts = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (++attempts == 1) throw PlatformException(code: 'unavailable');
        return true;
      });
      await expectLater(
        manager.startDiscovery(),
        throwsA(isA<PlatformException>()),
      );
      await manager.startDiscovery();
      expect(attempts, 2);
    });
  }
}
