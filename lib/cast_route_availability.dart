import 'dart:async';

import 'package:flutter_chrome_cast/entities/cast_device.dart';
import 'package:flutter_chrome_cast/models/android/cast_device.dart';

/// MediaRouter может сначала показать устройство без возможностей приёмника.
/// Сразу принимаем подтверждение поддержки, а отрицательный ответ должен
/// оставаться актуальным в течение короткого интервала.
final class CastRouteAvailability {
  ///
  CastRouteAvailability(
    this._onChange, {
    this.settle = const Duration(seconds: 1),
  });

  ///
  final void Function() _onChange;

  ///
  final Duration settle;

  /// Несколько маршрутов одного устройства могут иметь разные возможности.
  final _routes = <(String, String?), _RouteCheck>{};

  ///
  (String, String?) _key(GoogleCastDevice device) => (
    device.deviceID,
    device is GoogleCastAndroidDevice ? device.routeId : null,
  );

  ///
  void update(List<GoogleCastDevice> devices) {
    final current = devices.map(_key).toSet();
    for (final key in _routes.keys.toList()) {
      if (!current.contains(key)) _routes.remove(key)!.cancel();
    }
    for (final device in devices) {
      final check = _routes.putIfAbsent(_key(device), _RouteCheck.new)
        ..device = device;
      if (device.canConnect) {
        check.confirm(supported: true);
      } else if (check.pending == null && !check.checked) {
        check
          ..pending = Completer<GoogleCastDevice?>()
          ..timer = Timer(settle, () {
            check.confirm(supported: check.device.canConnect);
            _onChange();
          });
      }
    }
  }

  ///
  bool enabled(GoogleCastDevice device) {
    final check = _routes[_key(device)];
    return check != null && (!check.checked || !isUnavailable(check.device));
  }

  /// A selector mismatch alone can be corrected while discovery is running.
  bool isUnavailable(GoogleCastDevice device) =>
      !device.canConnect &&
      !(device is GoogleCastAndroidDevice &&
          device.routeEnabled == true &&
          device.matchesSelector == false);

  /// Нажатие во время проверки сохраняется только пока маршрут есть в списке.
  Future<GoogleCastDevice?> resolve(GoogleCastDevice device) async {
    final check = _routes[_key(device)];
    if (check == null) return null;
    final pending = check.pending;
    if (pending != null) return pending.future;
    return check.device;
  }

  ///
  void clear() => update(const []);
}

///
final class _RouteCheck {
  ///
  late GoogleCastDevice device;

  ///
  bool checked = false;

  ///
  Timer? timer;

  ///
  Completer<GoogleCastDevice?>? pending;

  ///
  void confirm({required bool supported}) {
    checked = !supported;
    timer?.cancel();
    timer = null;
    pending?.complete(device);
    pending = null;
  }

  ///
  void cancel() {
    timer?.cancel();
    pending?.complete(null);
  }
}
