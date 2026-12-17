import '../variant.dart';

String? validatePatientName(String? v) {
  return (v ?? '').trim().isEmpty ? 'Enter the patient name' : null;
}

String? validatePhone(String? v) {
  final phone = (v ?? '').trim();

  if (phone.isEmpty) {
    return 'Enter a phone number';
  }

  if (!RegExp(r'^[0-9]{11}$').hasMatch(phone)) {
    return 'Phone number must be 11 digits';
  }

  if (!phone.startsWith(phonePrefix)) {
    return 'Phone number must start with $phonePrefix';
  }

  return null;
}

String? validateDate(String? v) {
  return (v ?? '').trim().isEmpty ? 'Choose a date' : null;
}

String? validateTime(String? v) {
  return (v ?? '').trim().isEmpty ? 'Choose a time' : null;
}