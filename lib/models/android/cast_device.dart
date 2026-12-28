import 'package:flutter_chrome_cast/lib.dart';

/// Extension for creating a list of [GoogleCastAndroidDevice] from a map.
extension GoogleCastAndroidDevices on GoogleCastAndroidDevice {
  /// Creates a list of [GoogleCastAndroidDevice] from a list of maps.
  static List<GoogleCastAndroidDevice> fromMap(List maps) {
    final devices = maps
        .map((e) => GoogleCastAndroidDevice.fromMap(e))
        .toList();
    return devices;
  }
}

/// Android-specific device representation.
class GoogleCastAndroidDevice extends GoogleCastDevice {
  /// MediaRouter route ID, available on devices returned by discovery.
  final String? routeId;

  /// MediaRouter explicitly enabled this route.
  final bool? routeEnabled;

  /// The current receiver selector matches the route at discovery time.
  final bool? matchesSelector;

  /// Video output capability advertised by the receiver.
  final bool? videoOut;

  /// Creates a new [GoogleCastAndroidDevice] instance.
  GoogleCastAndroidDevice({
    required super.deviceID,
    required super.friendlyName,
    required super.modelName,
    required super.statusText,
    required super.deviceVersion,
    required super.isOnLocalNetwork,
    required super.category,
    required super.uniqueID,
    super.canConnect,
    this.routeId,
    this.routeEnabled,
    this.matchesSelector,
    this.videoOut,
  });

  /// Creates a [GoogleCastAndroidDevice] from a map.
  factory GoogleCastAndroidDevice.fromMap(Map<String, dynamic> map) {
    return GoogleCastAndroidDevice(
      deviceID: map['id'],
      friendlyName: map['name'],
      modelName: map['model_name'],
      deviceVersion: map['device_version'],
      category: '',
      isOnLocalNetwork: map['is_on_local_network'],
      statusText: null,
      uniqueID: map['id'],
      routeId: map['route_id'] as String?,
      routeEnabled: map['route_enabled'] as bool?,
      matchesSelector: map['matches_selector'] as bool?,
      videoOut: map['video_out'] as bool?,
      canConnect: map['can_connect'] as bool? ?? true,
    );
  }
}
