import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ebike_customer/data/models/client_data_model.dart';
import 'package:ebike_customer/data/models/client_submission_data_model.dart';
import 'package:ebike_customer/data/models/message_data_model.dart';
import 'package:ebike_customer/data/models/payment_data_model.dart';
import 'package:ebike_customer/data/models/push_device_data_model.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/domain/entities/battery.dart';
import 'package:ebike_customer/domain/entities/rental_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('client DTO roundtrip preserves actual stored names and date', () {
    final date = Timestamp(12345, 987654321);
    final json = <String, dynamic>{
      'username': 'example',
      'fullName': 'Example',
      'showRentalAmount': true,
      'rentalAmount': '150',
      'status': 'pendingConfirmation',
      'nextPaymentDate': date,
      'infoSubmissionId': 'submit',
      'passportUrl': 'a',
      'recepisseUrl': 'b',
      'domicileUrl': 'c',
    };
    final dto = ClientDataModel.fromJson(json).copyWith(id: 'client');
    expect(dto.toJson(), json);
    expect(dto.toEntity().id, 'client');
    expect(dto.toEntity().status, ClientStatus.pendingConfirmation);
    expect(dto.toEntity().nextPaymentDate, date.toDate());
    expect(
      ClientDataModel.fromJson({'showRentalAmount': 'true'})
          .toEntity()
          .showRentalAmount,
      false,
    );
    expect(
      ClientDataModel.fromJson({}).toEntity().status,
      ClientStatus.pendingInfo,
    );
  });
  test(
    'absent new battery field decodes nonblank legacy slots as unmarked',
    () {
      final dto = ClientDataModel.fromJson({
        'battery1': 'B-1',
        'battery2': 'B-2',
      });
      expect(dto.toEntity().batteries, [
        const Battery(id: 'B-1'),
        const Battery(id: 'B-2'),
      ]);
      expect(dto.toJson()['battery1'], 'B-1');
      expect(dto.toJson()['battery2'], 'B-2');
      expect(dto.toJson().containsKey('batteries'), false);
      expect(
        ClientDataModel.fromJson({'battery1': '', 'battery2': 'B-2'})
            .toEntity()
            .batteries,
        [const Battery(id: 'B-2')],
      );
      expect(
        ClientDataModel.fromJson({'battery1': 'B-1', 'battery2': ''})
            .toEntity()
            .batteries,
        [const Battery(id: 'B-1')],
      );
      expect(
        ClientDataModel.fromJson({'battery1': '  '}).toEntity().batteries,
        isEmpty,
      );
      expect(
        () => dto.toEntity().batteries.add(const Battery(id: 'B-3')),
        throwsUnsupportedError,
      );
    },
  );
  test(
    'new battery list wins over stale slots including explicit empty list',
    () {
      final json = {
        'batteries': ['#B-1', 'B-2', '#B-3', 'B-4'],
        'battery1': 'old-1',
        'battery2': 'old-2',
        'showRentalAmount': false,
      };
      final dto = ClientDataModel.fromJson(json);
      expect(dto.toEntity().batteries, [
        const Battery(id: 'B-1', isMain: true),
        const Battery(id: 'B-2'),
        const Battery(id: 'B-3', isMain: true),
        const Battery(id: 'B-4'),
      ]);
      expect(dto.toJson(), json);
      expect(
        ClientDataModel.fromJson({
          'batteries': [],
          'battery1': 'old',
          'battery2': 42,
        }).toEntity().batteries,
        isEmpty,
      );
    },
  );
  test('malformed canonical batteries never fall back or hide the client', () {
    for (final invalid in [
      null,
      'BAT',
      [42],
      ['#'],
      [''],
      ['  '],
      ['##BAT'],
    ]) {
      final entity = ClientDataModel.fromJson({
        'batteries': invalid,
        'battery1': 'old',
      }).toEntity();
      expect(entity.batteries, isEmpty, reason: '$invalid');
      expect(entity.hasInvalidBatteryData, true);
    }
    final duplicate = ClientDataModel.fromJson({
      'batteries': ['#BAT', 'BAT', 42, '#GOOD'],
      'battery1': 'old',
    }).toEntity();
    expect(duplicate.batteries, [
      const Battery(id: 'BAT', isMain: true),
      const Battery(id: 'GOOD', isMain: true),
    ]);
    expect(duplicate.hasInvalidBatteryData, true);
    final old = ClientDataModel.fromJson({
      'battery1': '#old',
      'battery2': '#old',
    }).toEntity();
    expect(old.batteries, [
      const Battery(id: '#old'),
      const Battery(id: '#old'),
    ]);
    expect(old.hasInvalidBatteryData, true);
    final brokenLegacy = ClientDataModel.fromJson({
      'battery1': 1,
      'battery2': 'valid',
    }).toEntity();
    expect(brokenLegacy.batteries, [const Battery(id: 'valid')]);
    expect(brokenLegacy.hasInvalidBatteryData, true);
  });
  test('payment DTO roundtrip retains original Timestamp, decimal string and document ID stays external', () {
    final date = Timestamp(123, 456);
    final json = <String, dynamic>{
      'clientId': 'client',
      'username': 'example',
      'billingMonth': '2027-01',
      'amount': '150,50',
      'confirmedAt': date,
      'dueDate': date,
      'nextPaymentDate': date,
      'notificationId': 'msg',
    };
    final dto = PaymentDataModel.fromJson(json).copyWith(id: 'payment');
    expect(dto.toJson(), json);
    expect(dto.toEntity().id, 'payment');
    expect(dto.toEntity().amount, '150,50');
    expect(dto.clientId, 'client');
    expect(dto.username, 'example');
    expect(dto.nextPaymentDate, date);
  });
  test('message DTO preserves legacy receipt ID and canonical document ID without read field', () {
    final date = Timestamp(321, 987);
    final json = <String, dynamic>{
      'clientId': 'client',
      'title': 'Account update',
      'message': 'Example',
      'type': 'statusChange',
      'legacyNotificationId': 'old',
      'createdAt': date,
      'pushRequested': true,
    };
    final dto = MessageDataModel.fromJson({...json, 'read': true})
        .copyWith(id: 'new');
    expect(dto.toJson(), json);
    expect(dto.toEntity().id, 'old');
    expect(dto.id, 'new');
    expect(dto.toEntity().type, RentalMessageType.account);
    expect(
      MessageDataModel.fromJson({'type': 'account'}).toEntity().type,
      RentalMessageType.account,
    );
    final legacyDate = DateTime(2026, 12, 22);
    expect(
      MessageDataModel.fromJson({'createdAt': legacyDate}).toEntity().createdAt,
      legacyDate,
    );
  });
  test(
    'push DTO preserves token registration and disable sentinel semantics',
    () {
      final date = Timestamp(3, 4);
      final json = <String, dynamic>{
        'clientId': 'client',
        'token': 'test-token',
        'platform': 'android',
        'enabled': true,
        'updatedAt': date,
      };
      final dto = PushDeviceDataModel.fromJson(json).copyWith(id: 'device');
      expect(dto.toJson(), json);
      expect(dto.registrationPatch().keys, unorderedEquals(json.keys));
      expect(dto.registrationPatch()['updatedAt'], isA<FieldValue>());
      final disable = PushDeviceDataModel.disablePatch();
      expect(disable.keys, unorderedEquals(['enabled', 'token', 'updatedAt']));
      expect(disable['enabled'], false);
      expect(disable['token'], isA<FieldValue>());
    },
  );
  test('partial client submission writes only supplied fields and guards', () {
    final dto = ClientSubmissionDataModel.fromJson({
      'status': 'pendingInfo',
      'passportUrl': 'a',
      'recepisseUrl': 'b',
      'domicileUrl': 'c',
    });
    expect(dto.documentUrls, {
      'passportUrl': 'a',
      'recepisseUrl': 'b',
      'domicileUrl': 'c',
    });
    final patch = ClientSubmissionDataModel.submissionPatch({
      'fullName': 'Updated',
    }, 'version');
    expect(
      patch.keys,
      unorderedEquals([
        'fullName',
        'status',
        'infoUpdatedAt',
        'infoSubmissionId',
      ]),
    );
    expect(patch['status'], 'pendingConfirmation');
    expect(patch['infoUpdatedAt'], isA<FieldValue>());
    expect(patch['infoSubmissionId'], 'version');
  });
}
