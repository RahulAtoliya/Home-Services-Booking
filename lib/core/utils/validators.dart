class Validators {
  static String? required(String? value, [String label = 'Field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return ok ? null : 'Enter a valid email address';
  }

  static String? mobile(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required';
    final ok = RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value.trim());
    return ok ? null : 'Enter a valid mobile number';
  }

  static String? positiveNumber(String? value, [String label = 'Value']) {
    final parsed = num.tryParse(value ?? '');
    if (parsed == null || parsed <= 0) return '$label must be greater than zero';
    return null;
  }
}
