/// Checks used by the forms of the app.
///
/// INDIAN MOBILE NUMBER: 10 digits, the first one is 6, 7, 8 or 9.
/// It may be typed with +91, 91 or 0 in front, for example
///   9876543210    09876543210    +91 9876543210    +91-98765 43210
/// The backend has the same rule (Validation.INDIAN_PHONE), so a number that passes
/// here is also accepted there.
final RegExp _indianPhone = RegExp(r'^(\+91|91|0)?[ -]?[6-9][0-9]{4}[ -]?[0-9]{5}$');

/// Returns an error text for the form field, or null when the number is fine.
/// [required] = false lets the field stay empty.
String? validateIndianPhone(String? value, {bool required = true, String what = 'phone number'}) {
  final String text = (value ?? '').trim();
  if (text.isEmpty) {
    return required ? 'Please enter your $what' : null;
  }
  if (_indianPhone.hasMatch(text)) {
    return null;
  }

  // Not valid: say what is wrong
  if (RegExp(r'[^0-9+ -]').hasMatch(text)) {
    return 'Use digits only (for example 9876543210)';
  }
  String digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length > 10 && digits.startsWith('91')) {
    digits = digits.substring(2);
  } else if (digits.length > 10 && digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  if (digits.length < 10) {
    return 'Too short: an Indian mobile number has 10 digits';
  }
  if (digits.length > 10) {
    return 'Too long: an Indian mobile number has 10 digits';
  }
  if (!RegExp(r'^[6-9]').hasMatch(digits)) {
    return 'An Indian mobile number starts with 6, 7, 8 or 9';
  }
  return 'Enter a valid 10-digit Indian mobile number';
}

/// "+919876543210" (how the backend saves it) -> "9876543210" (what the user types).
String tenDigits(String? phone) {
  final String digits = (phone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length > 10 ? digits.substring(digits.length - 10) : digits;
}
