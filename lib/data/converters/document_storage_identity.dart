/// Canonical identity independent of download tokens. Recognize only
/// supported Firebase/GCS object URLs; external URLs are never deleted.
typedef DocumentStorageIdentity = ({String bucket, String path});

DocumentStorageIdentity? documentStorageIdentity(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.userInfo.isNotEmpty || uri.hasPort) return null;
  final parts = uri.pathSegments;
  String? bucket;
  String? path;
  if (uri.scheme == 'gs' && parts.isNotEmpty) {
    bucket = uri.host;
    path = parts.join('/');
  } else if (uri.scheme == 'https' &&
      uri.host == 'firebasestorage.googleapis.com' &&
      parts.length == 5 &&
      parts[0] == 'v0' &&
      parts[1] == 'b' &&
      parts[3] == 'o') {
    bucket = parts[2];
    path = parts[4];
  } else if (uri.scheme == 'https' &&
      const {
        'storage.googleapis.com',
        'storage.cloud.google.com',
      }.contains(uri.host) &&
      parts.length >= 2) {
    bucket = parts.first;
    path = parts.skip(1).join('/');
  }
  if (bucket == null || bucket.isEmpty || path == null || path.isEmpty) {
    return null;
  }
  return (bucket: bucket, path: path);
}

final _documentFilename = RegExp(
  r'^(?:passport|recepisse|domicile)(?:\.(?:pdf|jpg|jpeg|png|webp)|-[0-9]+-[0-9a-f]{1,8}\.jpg)$',
  caseSensitive: false,
);

/// Only a known document filename directly inside that rider's own folder
/// is eligible: current unique JPEGs and verified historic fixed filenames.
bool isOwnedDocumentObject(
  DocumentStorageIdentity identity,
  String clientId,
  String bucket,
) {
  if (identity.bucket != bucket || clientId.isEmpty || clientId.contains('/')) {
    return false;
  }
  final parts = identity.path.split('/');
  return parts.length == 3 &&
      parts[0] == 'clients' &&
      parts[1] == clientId &&
      _documentFilename.firstMatch(parts[2])?.end == parts[2].length;
}

/// Replaced objects are eligible only if no retained document references the
/// same bucket/path, even with a different token or supported URL format.
List<String> unreferencedDocumentUrls(
  Iterable<String> replacedUrls,
  Iterable<String> retainedUrls,
) {
  final retained = retainedUrls.map(documentStorageIdentity).toSet();
  final seen = <DocumentStorageIdentity>{};
  return [
    for (final url in replacedUrls)
      if (documentStorageIdentity(url) case final identity?)
        if (!retained.contains(identity) && seen.add(identity)) url,
  ];
}
