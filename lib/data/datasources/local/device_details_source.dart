import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Best-effort, non-unique Android product/software details. No permission or
/// hardware identifier is needed, and unavailable metadata never blocks push.
typedef DeviceDetails = ({
  String? deviceModel,
  String? osVersion,
  String? appVersion,
});

class DeviceDetailsSource {
  static const channel = MethodChannel(
    'com.tricodelab.ebike_customer/device_details',
  );
  static const DeviceDetails _unavailable = (
    deviceModel: null,
    osVersion: null,
    appVersion: null,
  );
  DeviceDetails? _cached;

  Future<DeviceDetails> getDetails() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return _unavailable;
    }
    if (_cached != null) return _cached!;
    try {
      final result = await channel
          .invokeMapMethod<String, Object?>('getDeviceDetails')
          .timeout(const Duration(seconds: 1));
      final details = (
        deviceModel: _clean(result?['deviceModel']),
        osVersion: _clean(result?['osVersion']),
        appVersion: _clean(result?['appVersion']),
      );
      if (details != _unavailable) _cached = details;
      return details;
    } catch (_) {
      return _unavailable;
    }
  }

  static String? _clean(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty || text.toLowerCase() == 'unknown' ? null : text;
  }
}
