**English** | [Русский](README.ru.md)

# flutter_chrome_cast

Fork of [flutter_chrome_cast 2.0.0](https://pub.dev/packages/flutter_chrome_cast/versions/2.0.0) for Android and iOS. See the [upstream guide](UPSTREAM.md) and the [example sender](example/). The original BSD license is in [LICENSE](LICENSE).

## Installation

```yaml
dependencies:
  flutter_chrome_cast:
    git:
      url: https://github.com/AlexSeednov/flutter_google_cast
      tag_pattern: v{{version}}
    version: 2.0.0+4
```

The plugin requires Flutter 3.44 and Dart 3.12 or later. The Android example uses AGP 9 and requires Flutter 3.47 or later. The optional [Linux sender](UPSTREAM.md#linux-sender) uses a separate Dart API. Use it only on trusted local networks.

## Changes

Discovery requests are serialized and await platform replies. A stale device selection fails if the receiver disappeared. iOS resolves the device ID against the live list. Keep discovery active until the session is connected, then stop it before loading media. Stop discovery on cancellation and failure too.

The media and LOAD request carry separate custom data. Load errors reach the sender. Plugin logs omit raw media status, URLs and credentials. Configure the SDK log level before creating the Cast context. The unused permission dependency has been removed.

Android discovery reports all Cast routes. Check `device.canConnect` for compatibility with the current receiver. Selection rechecks the route against the Cast context selector. For a web-only receiver, pass `androidReceiverCompatible: false` to `GoogleCastOptionsAndroid`. The default is `true` for compatibility with Android TV apps using Cast Connect.

Use `CastRouteAvailability` to wait for discovery updates during selection. Android exposes `routeEnabled`, `matchesSelector` and `videoOut` separately. A selector mismatch alone leaves the route unconfirmed. The Android session manager publishes SDK status and reason codes through `startFailures`.

## Ending a session

```dart
await sessions.endSessionAfterStop(
  client: remoteMediaClient,
  ownsMedia: (info) => info.contentId == currentContentId,
);
```

Import `package:flutter_chrome_cast/session.dart`. Supply your own ownership rule. The helper waits up to two seconds by default for STOP and the receiver status. If another sender has taken over it detaches locally. A changed Cast session is left alone. Use `onStopError` to report a timeout.

## Checks

```bash
fvm flutter pub get
fvm flutter analyze
fvm flutter test
```
