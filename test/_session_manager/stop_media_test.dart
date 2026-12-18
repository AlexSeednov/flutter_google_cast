import 'dart:async';

import 'package:flutter_chrome_cast/entities/cast_media_status.dart';
import 'package:flutter_chrome_cast/entities/cast_session.dart';
import 'package:flutter_chrome_cast/entities/media_information.dart';
import 'package:flutter_chrome_cast/enums/player_state.dart';
import 'package:flutter_chrome_cast/enums/repeat_mode.dart';
import 'package:flutter_chrome_cast/media.dart';
import 'package:flutter_chrome_cast/session.dart';
import 'package:flutter_test/flutter_test.dart';

///
void main() {
  late _Session session;
  late _Client client;

  ///
  Future<bool> finish({Duration timeout = const Duration(seconds: 1)}) =>
      session.endSessionAfterStop(
        client: client,
        ownsMedia: (item) => item.contentId == 'ours',
        timeout: timeout,
      );

  setUp(() {
    session = _Session();
    client = _Client();
    addTearDown(client.events.close);
  });

  test(
    'STOP waits for receiver confirmation before ending the session',
    () async {
      final pending = finish();
      await client.command.future;
      expect(session.commands, isEmpty);
      client.events.add(null);
      expect(await pending, isTrue);
      expect(session.commands, ['endAndStop']);
      expect(client.events.hasListener, isFalse);
    },
  );

  test('A different sender is detached without sending STOP', () async {
    client.mediaStatus = _status('someone else');
    expect(await finish(), isTrue);
    expect(client.command.isCompleted, isFalse);
    expect(session.commands, ['end']);
  });

  test(
    'Receiver takeover while waiting does not end the new playback',
    () async {
      final pending = finish();
      await client.command.future;
      client.mediaStatus = _status('new', id: 2);
      client.events.add(client.mediaStatus);
      await pending;
      expect(session.commands, ['end']);
    },
  );

  test(
    'Receiver silence is bounded and the subscription is released',
    () async {
      await finish(timeout: Duration.zero);
      expect(session.commands, ['endAndStop']);
      expect(client.events.hasListener, isFalse);
    },
  );
}

///
GoggleCastMediaStatus _status(String owner, {int id = 1}) =>
    GoggleCastMediaStatus(
      mediaSessionID: id,
      playerState: CastMediaPlayerState.playing,
      mediaInformation: GoogleCastMediaInformation(
        contentId: owner,
        streamType: CastMediaStreamType.buffered,
        contentType: 'video/mp4',
      ),
      playbackRate: 1,
      volume: 1,
      isMuted: false,
      repeatMode: GoogleCastMediaRepeatMode.off,
    );

///
class _Session extends Fake
    implements GoogleCastSessionManagerPlatformInterface {
  ///
  final commands = <String>[];

  @override
  bool get hasConnectedSession => true;

  @override
  GoogleCastSession? get currentSession => null;

  @override
  Future<bool> endSession() async {
    commands.add('end');
    return true;
  }

  @override
  Future<bool> endSessionAndStopCasting() async {
    commands.add('endAndStop');
    return true;
  }
}

///
class _Client extends Fake
    implements GoogleCastRemoteMediaClientPlatformInterface {
  ///
  final command = Completer<void>();

  ///
  final events = StreamController<GoggleCastMediaStatus?>.broadcast();

  @override
  GoggleCastMediaStatus? mediaStatus = _status('ours');

  @override
  Stream<GoggleCastMediaStatus?> get mediaStatusStream => events.stream;

  @override
  Future<void> stop() async => command.complete();
}
