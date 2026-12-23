import 'dart:async';

import '../../core/utils/image_util.dart';
import '../../domain/entities/info_submission.dart';

const informationSaveFailed =
    "Couldn't save your information. Please try again.";

/// Only allow known, intentionally user-facing messages. Unexpected server,
/// plugin or file errors never expose raw exception details.
String informationFailureMessage(Object error) {
  if (error is InfoSubmissionClosedException) {
    return 'Your information has already been approved.';
  }
  if (error is InfoSubmissionConflictException) {
    return 'Your saved information has changed. Review it and try again.';
  }
  if (error is InfoSubmissionUnconfirmedException) {
    return 'Could not confirm the save. Check your internet connection and try again.';
  }
  if (error is TimeoutException) {
    return 'This is taking longer than expected. Check your internet connection and try again.';
  }
  if (error is FormatException) {
    final message = error.message;
    if (const {
      ImageUtil.unreadablePhoto,
      ImageUtil.unopenedPhoto,
      ImageUtil.smallerPhoto,
    }.contains(message)) {
      return message;
    }
    // Phone format validation normally appears inline; these fixed messages
    // cover the independent use-case validation without showing exceptions.
    for (final label in ['Phone number', 'Referrer phone number']) {
      if (const {
        'Required',
        'Use digits only, optionally starting with +',
        'Phone number must have at least 10 digits',
        'Phone number must have at most 15 digits',
      }.any((hint) => message == '$label: $hint')) {
        return message;
      }
    }
  }
  return informationSaveFailed;
}
