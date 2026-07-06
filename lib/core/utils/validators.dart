class Validators {
  Validators._();

  static final _emailPattern = RegExp(
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@'
    r'((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|'
    r'(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );

  static String? email(String? value) {
    if (value == null || !_emailPattern.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length <= 7) {
      return 'Please enter password 8+ characters';
    }
    return null;
  }

  static String? repeatPassword(String? value, String original) {
    if (value != original) {
      return 'The passwords do not match';
    }
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Please enter a valid full name';
    }
    return null;
  }
}
