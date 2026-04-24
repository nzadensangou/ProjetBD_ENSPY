/// Utilitaires de validation pour l'app
class Validators {
  // ─── Phone Validation ────────────────────────────────────────────
  /// Valide un numéro de téléphone camerounais (9 chiffres)
  static bool isValidCameroonPhone(String phone) {
    final regex = RegExp(r'^[236789]\d{8}$');
    return regex.hasMatch(phone);
  }

  /// Valide un numéro de téléphone international
  static bool isValidPhoneNumber(String phone) {
    // Format général: +XXX XXXXXXXXX
    final regex = RegExp(r'^\+?[1-9]\d{1,14}$');
    return regex.hasMatch(phone.replaceAll(RegExp(r'[\s\-()]'), ''));
  }

  // ─── Email Validation ────────────────────────────────────────────
  /// Valide un email
  static bool isValidEmail(String email) {
    final regex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return regex.hasMatch(email);
  }

  // ─── Name Validation ─────────────────────────────────────────────
  /// Valide un nom (au moins 2 caractères, pas de nombres)
  static bool isValidName(String name) {
    if (name.length < 2) return false;
    // Permet les lettres, espaces, tirets et apostrophes
    final regex = RegExp(r"^[a-zA-Z\s\-']+$");
    return regex.hasMatch(name);
  }

  /// Valide un nom complet (prénom + nom)
  static bool isValidFullName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length >= 2 && parts.every((p) => isValidName(p));
  }

  // ─── Password Validation ────────────────────────────────────────
  /// Valide un mot de passe
  /// - Au moins 8 caractères
  /// - Au moins 1 majuscule
  /// - Au moins 1 minuscule
  /// - Au moins 1 chiffre
  static bool isValidPassword(String password) {
    if (password.length < 8) return false;
    if (!RegExp(r'[A-Z]').hasMatch(password)) return false;
    if (!RegExp(r'[a-z]').hasMatch(password)) return false;
    if (!RegExp(r'[0-9]').hasMatch(password)) return false;
    return true;
  }

  /// Retourne un message d'erreur pour le mot de passe
  static String? validatePasswordStrength(String password) {
    if (password.isEmpty) return 'Le mot de passe est requis';
    if (password.length < 8) return 'Au moins 8 caractères';
    if (!RegExp(r'[A-Z]').hasMatch(password)) return 'Au moins 1 majuscule';
    if (!RegExp(r'[a-z]').hasMatch(password)) return 'Au moins 1 minuscule';
    if (!RegExp(r'[0-9]').hasMatch(password)) return 'Au moins 1 chiffre';
    return null;
  }

  // ─── OTP Validation ─────────────────────────────────────────────
  /// Valide un code OTP (6 chiffres)
  static bool isValidOtp(String otp) {
    final regex = RegExp(r'^\d{6}$');
    return regex.hasMatch(otp);
  }

  // ─── URL Validation ─────────────────────────────────────────────
  /// Valide une URL
  static bool isValidUrl(String url) {
    try {
      Uri.parse(url);
      return url.startsWith('http://') || url.startsWith('https://');
    } catch (e) {
      return false;
    }
  }

  // ─── String Validation ────────────────────────────────────────
  /// Valide qu'une chaîne n'est pas vide ou seulement des espaces
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  /// Valide la longueur d'une chaîne
  static bool isValidLength(String value, {int min = 0, int max = 1000}) {
    return value.length >= min && value.length <= max;
  }

  /// Valide qu'une chaîne contient seulement des chiffres
  static bool isNumeric(String value) {
    return RegExp(r'^[0-9]+$').hasMatch(value);
  }

  /// Valide qu'une chaîne contient seulement des lettres
  static bool isAlphabetic(String value) {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(value);
  }

  /// Valide qu'une chaîne contient seulement des caractères alphanumériques
  static bool isAlphaNumeric(String value) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value);
  }

  // ─── Date Validation ─────────────────────────────────────────────
  /// Valide qu'une date n'est pas dans le passé
  static bool isFutureDate(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  /// Valide qu'une date n'est pas dans le futur
  static bool isPastDate(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Valide qu'une personne est majeure
  static bool isAdult(DateTime birthDate) {
    final today = DateTime.now();
    final age = today.year - birthDate.year;
    final monthDiff = today.month - birthDate.month;
    final dayDiff = today.day - birthDate.day;

    if (monthDiff < 0 || (monthDiff == 0 && dayDiff < 0)) {
      return age - 1 >= 18;
    }
    return age >= 18;
  }

  // ─── Custom Validators ────────────────────────────────────────
  /// Validateur personnalisé avec fonction personnalisée
  static String? customValidator(
    String? value,
    bool Function(String) validator,
    String errorMessage,
  ) {
    if (value == null || value.isEmpty) return 'Ce champ est requis';
    return validator(value) ? null : errorMessage;
  }

  /// Validateur avec expression régulière
  static String? regexValidator(
    String? value,
    String pattern,
    String errorMessage,
  ) {
    if (value == null || value.isEmpty) return 'Ce champ est requis';
    return RegExp(pattern).hasMatch(value) ? null : errorMessage;
  }
}
