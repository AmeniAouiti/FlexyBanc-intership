extension StringExtensions on String {
  bool get isValidEmail {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return emailRegex.hasMatch(trim());
  }

  bool get isValidPhone {
    final phoneRegex = RegExp(r'^\d{8,}$');
    return phoneRegex.hasMatch(trim());
  }
}