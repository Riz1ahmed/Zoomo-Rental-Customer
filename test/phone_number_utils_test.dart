import 'package:ebike_customer/core/utils/phone_number_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'phone regex accepts only optional leading plus and 10–15 ASCII digits',
    () {
      for (final value in [
        '123456789012345',
        '+123456789012345',
        '0301234567',
        '+1234567890',
        '12345678901',
      ]) {
        expect(phoneNumberError(value), isNull, reason: value);
      }
      expect(phoneNumberError('+1234567890123456'), contains('15 digits'));
      expect(phoneNumberError('123456789'), contains('10 digits'));
      expect(phoneNumberError('+123456789'), contains('10 digits'));
      expect(phoneNumberError('1'), contains('10 digits'));
      expect(phoneNumberError('1234567890123456'), contains('15 digits'));
    },
  );
  test('required and optional phone validation, sign, separators and strict full match', () {
    expect(phoneNumberError('', isRequired: true), 'Required');
    expect(phoneNumberError(''), isNull);
    for (final value in [
      'abc',
      '12abc',
      '12+34',
      '++123',
      '+',
      '() -',
      ' 123',
      '123 ',
      '123\n',
      '١٢٣',
      '123 456',
      '123-456',
      '(030)123456',
      ' ',
    ]) {
      expect(phoneNumberError(value), isNotNull, reason: value);
    }
  });
  test(
    'unchanged invalid legacy numbers can be kept, but changes must validate',
    () {
      expect(
        phoneNumberError('old-number', unchangedLegacyValue: 'old-number'),
        isNull,
      );
      expect(isUnchangedInvalidPhone('old-number', 'old-number'), true);
      expect(
        phoneNumberError('123456789', unchangedLegacyValue: '123456789'),
        isNull,
      );
      expect(isUnchangedInvalidPhone('123456789', '123456789'), true);
      expect(
        phoneNumberError('123456788', unchangedLegacyValue: '123456789'),
        contains('10 digits'),
      );
      expect(
        phoneNumberError('old-number2', unchangedLegacyValue: 'old-number'),
        isNotNull,
      );
      expect(isUnchangedInvalidPhone(' 123', '123'), false);
      expect(
        phoneNumberError('', isRequired: true, unchangedLegacyValue: ''),
        'Required',
      );
    },
  );
}
