// lib/utils/input_validator.dart
class InputValidator {
  static String? validateEmail(String email) {
    final emailRegex = RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  static String? validateConfirmPassword(String password, String confirmPassword) {
    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  // For sign up
  static String? validateInputsForSignUp(String email, String password, String confirmPassword) {
    final emailError = validateEmail(email);
    if (emailError != null) return emailError;

    final passwordError = validatePassword(password);
    if (passwordError != null) return passwordError;

    return validateConfirmPassword(password, confirmPassword);
  }

  // For sign in
  static String? validateInputsForSignIn(String email, String password) {
    final emailError = validateEmail(email);
    if (emailError != null) return emailError;

    return validatePassword(password);
  }
}
