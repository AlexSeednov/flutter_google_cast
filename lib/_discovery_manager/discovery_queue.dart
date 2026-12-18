import 'package:flutter/services.dart';

/// Coalesce adjacent identical requests, preserving START → STOP → START.
/// A failed operation must not poison the queue or suppress a later retry.
final class DiscoveryQueue {
  ///
  DiscoveryQueue(this._channel);

  ///
  final MethodChannel _channel;

  ///
  Future<void> _tail = Future.value();

  ///
  ({bool running, bool activeScan})? _target;

  ///
  Future<void>? _request;

  ///
  Future<void> setScanning({required bool running, bool activeScan = false}) {
    final target = (running: running, activeScan: activeScan);
    if (_target == target) return _request!;
    _target = target;
    final request = _tail.then((_) async {
      await _channel.invokeMethod<Object?>(
        running ? 'startDiscovery' : 'stopDiscovery',
        activeScan ? {'activeScan': true} : null,
      );
    });
    _request = request;
    _tail = request.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_request, request)) _target = null;
      },
    );
    return request;
  }
}
