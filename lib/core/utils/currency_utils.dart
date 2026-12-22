/// Formats the stored amount for display only; no parsing, rounding or
/// currency conversion. Historical records may already include € or EUR.
String? euroAmountLabel(String amount) {
  final value = amount
      .trim()
      .replaceFirst(RegExp(r'^(?:€|EUR)\s*', caseSensitive: false), '')
      .replaceFirst(RegExp(r'\s*(?:€|EUR)$', caseSensitive: false), '')
      .trim();
  return value.isEmpty ? null : '€$value';
}
