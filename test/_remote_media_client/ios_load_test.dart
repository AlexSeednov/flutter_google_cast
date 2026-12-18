import 'package:flutter/services.dart';
import 'package:flutter_chrome_cast/entities/media_information.dart';
import 'package:flutter_chrome_cast/media.dart';
import 'package:flutter_test/flutter_test.dart';

///
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'iOS keeps request and media metadata separate and propagates a failed load',
    () async {
      const channel = MethodChannel('google_cast.remote_media_client');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final client = GoogleCastRemoteMediaClientIOSMethodChannel();
      MethodCall? sent;
      messenger.setMockMethodCallHandler(channel, (call) async {
        sent = call;
        throw PlatformException(code: 'LOAD_FAILED');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      const media = {'scope': 'media'};
      const request = {'scope': 'load'};
      final info = GoogleCastMediaInformation(
        contentId: 'item',
        streamType: CastMediaStreamType.buffered,
        contentType: 'application/dash+xml',
        customData: media,
      );
      await expectLater(
        client.loadMedia(info, customData: request),
        throwsA(isA<PlatformException>()),
      );
      expect(sent!.arguments['mediaCustomData'], media);
      expect(sent!.arguments['customData'], request);
    },
  );
}
