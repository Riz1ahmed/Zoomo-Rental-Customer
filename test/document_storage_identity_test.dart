import 'package:ebike_customer/data/converters/document_storage_identity.dart';
import 'package:flutter_test/flutter_test.dart';

const bucket = 'test-bucket.example';
const riderId = 'rider1';

String firebaseUrl(
  String path, {
  String token = 'example',
  String store = bucket,
}) =>
    'https://firebasestorage.googleapis.com/v0/b/$store/o/${Uri.encodeComponent(path)}?alt=media&token=$token';

void main() {
  test(
    'Same object identity ignores download token and supported URL style',
    () {
      const path = 'clients/rider1/passport-123-abcd.jpg';
      final first = firebaseUrl(path, token: 'first');
      final second = firebaseUrl(path, token: 'second');
      expect(documentStorageIdentity(first), documentStorageIdentity(second));
      expect(
        documentStorageIdentity(first),
        documentStorageIdentity('gs://$bucket/$path'),
      );
      expect(
        documentStorageIdentity(first),
        documentStorageIdentity('https://storage.googleapis.com/$bucket/$path'),
      );
      expect(unreferencedDocumentUrls([first], [second]), isEmpty);
    },
  );

  test(
    'Only distinct unreferenced object gets cleanup, no duplicate deletes',
    () {
      final old = firebaseUrl('clients/rider1/passport.pdf');
      final alias = firebaseUrl('clients/rider1/passport.pdf', token: 'other');
      final next = firebaseUrl('clients/rider1/passport-123-abcd.jpg');
      expect(unreferencedDocumentUrls([old, alias], [next]), [old]);
      final shared = firebaseUrl('clients/rider1/passport.pdf', token: 'kept');
      expect(unreferencedDocumentUrls([old], [next, shared]), isEmpty);
    },
  );

  test('Deletion guard allows known legacy and new rider documents only', () {
    bool owns(String url) {
      final identity = documentStorageIdentity(url);
      return identity != null &&
          isOwnedDocumentObject(identity, riderId, bucket);
    }

    for (final path in [
      'clients/rider1/passport.pdf',
      'clients/rider1/recepisse.JPG',
      'clients/rider1/domicile.png',
      'clients/rider1/passport-123-abcd.jpg',
    ]) {
      expect(owns(firebaseUrl(path)), true, reason: path);
    }
    for (final path in [
      'clients/rider2/passport.pdf',
      'clients/rider11/passport.pdf',
      'clients/rider1/other.jpg',
      'clients/rider1/nested/passport.pdf',
      'clients/rider1/passport-abc.jpg',
      'clients/rider1/passport.pdf/child',
    ]) {
      expect(owns(firebaseUrl(path)), false, reason: path);
    }
    expect(
      owns(firebaseUrl('clients/rider1/passport.pdf', store: 'other-bucket')),
      false,
    );
    expect(
      owns(
        'https://example.com/v0/b/$bucket/o/clients%2Frider1%2Fpassport.pdf',
      ),
      false,
    );
  });
}
