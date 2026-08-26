/// Form checks.
///
/// Each message names what is wrong and what to do about it, in the same
/// voice as the rest of the interface.
class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  /// Indian mobile numbers: ten digits, first one 6–9.
  static String? mobile(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your mobile number';
    if (v.length != 10) return 'A mobile number has 10 digits';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(v)) {
      return 'That is not a valid mobile number';
    }
    return null;
  }

  /// A name to call out at a counter. Nothing clever: people have one-word
  /// names, names with initials, and names this app has no business
  /// rejecting. It only checks that somebody typed something.
  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your name';
    if (v.length < 2) return 'That is too short to be a name';
    return null;
  }

  static String? pin(String? value, {int length = 4}) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your $length-digit PIN';
    if (v.length != length) return 'Your PIN has $length digits';
    return null;
  }

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your work email';
    if (!_email.hasMatch(v)) return 'Check the email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter your password';
    if (v.length < 6) return 'Passwords are at least 6 characters';
    return null;
  }
}
