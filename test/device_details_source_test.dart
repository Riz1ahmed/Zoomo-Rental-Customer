import 'package:ebike_customer/data/datasources/local/device_details_source.dart';
import 'package:ebike_customer/data/models/push_device_data_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const empty = (deviceModel: null, osVersion: null, appVersion: null);
  tearDown(() {
    messenger.setMockMethodCallHandler(DeviceDetailsSource.channel, null);
    debugDefaultTargetPlatformOverride = null;
  });
  test('Android device diagnostics are optional, cached, and exactly the three authorized fields', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    var calls = 0;
    messenger.setMockMethodCallHandler(DeviceDetailsSource.channel, (
      call,
    ) async {
      expect(call.method, 'getDeviceDetails');
      calls++;
      return {
        'deviceModel': ' samsung SM-S911B ',
        'osVersion': '15',
        'appVersion': '3.0.0',
        'serial': 'ignored',
      };
    });
    final source = DeviceDetailsSource();
    final details = await source.getDetails();
    expect(details, (
      deviceModel: 'samsung SM-S911B',
      osVersion: '15',
      appVersion: '3.0.0',
    ));
    expect(await source.getDetails(), details);
    expect(calls, 1);
    final model = PushDeviceDataModel(
      clientId: 'client',
      token: 'token',
      enabled: true,
      platform: 'android',
      deviceModel: details.deviceModel,
      osVersion: details.osVersion,
      appVersion: details.appVersion,
    );
    expect(model.registrationPatch()['deviceModel'], 'samsung SM-S911B');
    expect(model.registrationPatch()['osVersion'], '15');
    expect(model.registrationPatch()['appVersion'], '3.0.0');
    expect(
      model.registrationPatch().keys,
      unorderedEquals([
        'clientId',
        'token',
        'enabled',
        'platform',
        'deviceModel',
        'osVersion',
        'appVersion',
        'updatedAt',
      ]),
    );
    expect(PushDeviceDataModel.fromJson(model.toJson()), model);
  });
  test(
    'unavailable plugin or unknown values are omitted, no exception',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final source = DeviceDetailsSource();
      expect(await source.getDetails(), empty);
      messenger.setMockMethodCallHandler(
        DeviceDetailsSource.channel,
        (_) async => {
          'deviceModel': 'unknown',
          'osVersion': '',
          'appVersion': null,
        },
      );
      expect(await source.getDetails(), empty);
      messenger.setMockMethodCallHandler(
        DeviceDetailsSource.channel,
        (_) async => throw PlatformException(code: 'unavailable'),
      );
      expect(await source.getDetails(), empty);
      final legacy = PushDeviceDataModel.fromJson({
        'clientId': 'client',
        'platform': 'android',
      });
      expect(legacy.deviceModel, isNull);
      expect(legacy.osVersion, isNull);
      expect(legacy.appVersion, isNull);
      final patch = legacy.registrationPatch();
      for (final key in ['deviceModel', 'osVersion', 'appVersion']) {
        expect(patch.containsKey(key), false);
      }
    },
  );
  test('partially available diagnostics are independently accepted', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(
      DeviceDetailsSource.channel,
      (_) async => {'appVersion': ' 3.0.0 ', 'osVersion': 123},
    );
    expect(await DeviceDetailsSource().getDetails(), (
      deviceModel: null,
      osVersion: null,
      appVersion: '3.0.0',
    ));
  });
  test('non-Android platform does not call native channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    messenger.setMockMethodCallHandler(
      DeviceDetailsSource.channel,
      (_) async => fail('Must not call device details channel'),
    );
    expect(await DeviceDetailsSource().getDetails(), empty);
  });
}
