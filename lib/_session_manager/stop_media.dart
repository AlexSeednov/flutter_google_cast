import 'dart:async';

import 'package:flutter_chrome_cast/_remote_media_client/remote_media_client_platform.dart';
import 'package:flutter_chrome_cast/entities/media_information.dart';
import 'package:flutter_chrome_cast/enums/player_state.dart';

import 'cast_session_manager_platform.dart';

/// Stops the current sender's item before ending the receiver session.
extension GoogleCastStopMedia on GoogleCastSessionManagerPlatformInterface {
  /// The host supplies its own ownership convention. If another sender takes
  /// over during STOP, detach locally and leave that sender playing.
  Future<bool> endSessionAfterStop({
    required GoogleCastRemoteMediaClientPlatformInterface client,
    required bool Function(GoogleCastMediaInformation) ownsMedia,
    Duration timeout = const Duration(seconds: 2),
    void Function(Object)? onStopError,
  }) async {
    final session = currentSession;
    final initial = client.mediaStatus;
    if (!hasConnectedSession || initial == null) {
      return endSessionAndStopCasting();
    }
    final info = initial.mediaInformation;
    if (info == null || !ownsMedia(info)) return endSession();
    if (initial.playerState != CastMediaPlayerState.idle) {
      final stopped = Completer<void>();
      final listener = client.mediaStatusStream.listen((next) {
        if (!stopped.isCompleted &&
            (next == null ||
                next.mediaSessionID != initial.mediaSessionID ||
                next.playerState == CastMediaPlayerState.idle)) {
          stopped.complete();
        }
      });
      try {
        await Future.wait<void>([
          client.stop(),
          stopped.future,
        ], eagerError: true).timeout(timeout);
      } catch (error) {
        onStopError?.call(error);
      } finally {
        await listener.cancel();
      }
    }
    if (!hasConnectedSession ||
        currentSession?.sessionID != session?.sessionID ||
        currentSession?.device?.deviceID != session?.device?.deviceID) {
      return true;
    }
    final current = client.mediaStatus;
    if (current != null &&
        (current.mediaSessionID != initial.mediaSessionID ||
            (current.mediaInformation != null &&
                !ownsMedia(current.mediaInformation!)))) {
      return endSession();
    }
    return endSessionAndStopCasting();
  }
}
