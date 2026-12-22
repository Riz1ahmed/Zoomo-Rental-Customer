class InfoSubmissionClosedException implements Exception {
  @override
  String toString() => 'Your information has already been approved.';
}

class InfoSubmissionUnconfirmedException implements Exception {
  @override
  String toString() =>
      'Could not confirm the save. Check your internet connection and try again.';
}

class InfoSubmissionConflictException implements Exception {
  @override
  String toString() =>
      'Your saved information has changed. Review it and try again.';
}

class InfoSubmissionResult {
  final String submissionId;
  final Map<String, String> documentUrls;
  final List<String> replacedUrls;

  const InfoSubmissionResult({
    required this.submissionId,
    required this.documentUrls,
    required this.replacedUrls,
  });
}
