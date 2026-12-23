/// Basic international phone validation: optional leading + and 10–15
/// ASCII digits (E.164 maximum). Do not trim or normalize entered values.
final _phonePattern = RegExp(r'^\+?[0-9]{10,15}$');
final _digitPattern = RegExp(r'^\+?[0-9]+$');

bool _fullMatch(RegExp pattern, String value) =>
    pattern.firstMatch(value)?.end == value.length;

String? phoneNumberError(
  String? value, {
  bool isRequired = false,
  String? unchangedLegacyValue,
}) {
  final text = value ?? '';
  if (text.isEmpty) return isRequired ? 'Required' : null;
  if (unchangedLegacyValue != null && text == unchangedLegacyValue) {
    return null;
  }
  if (_fullMatch(_phonePattern, text)) return null;
  if (_fullMatch(_digitPattern, text)) {
    final digits = text.length - (text.startsWith('+') ? 1 : 0);
    if (digits < 10) return 'Phone number must have at least 10 digits';
    if (digits > 15) return 'Phone number must have at most 15 digits';
  }
  return 'Use digits only, optionally starting with +';
}

/// Legacy values are never silently rewritten when editing other fields.
/// Required empty values remain invalid, just as before.
bool isUnchangedInvalidPhone(
  String? value,
  String? legacyValue, {
  bool isRequired = false,
}) {
  final text = value ?? '';
  return text.isNotEmpty &&
      legacyValue != null &&
      text == legacyValue &&
      phoneNumberError(text, isRequired: isRequired) != null;
}
