/// All form validation rules in one place so they can be unit-tested.
/// Each validator returns an error String when invalid, or null when valid.
class Validators {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  static String? guestName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Guest name is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? checkIn(DateTime? checkIn) {
    if (checkIn == null) return 'Please select a check-in date';
    return null;
  }

  static String? checkOut(DateTime? checkIn, DateTime? checkOut) {
    if (checkOut == null) return 'Please select a check-out date';
    if (checkIn != null && !checkOut.isAfter(checkIn)) {
      return 'Check-out must be after check-in';
    }
    return null;
  }
}
