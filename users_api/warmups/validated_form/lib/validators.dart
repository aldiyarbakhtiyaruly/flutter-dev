String? validateName(String? value) =>
    (value?.trim().length ?? 0) >= 2 ? null : 'Enter at least two characters';

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
      ? null
      : 'Enter a valid email address';
}
