import '../constants/app_constants.dart';
import '../models/user_model.dart';
import 'storage_service.dart';

/// Service d'authentification
/// Gère la validation du téléphone, OTP, et la session utilisateur
class AuthService {
  static final AuthService _instance = AuthService._internal();
  final _storage = StorageService();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  // ─── Phone Validation ─────────────────────────────────────────────
  bool validateCameroonPhone(String digits) {
    final regex = RegExp(AppConstants.phoneRegex);
    return regex.hasMatch(digits);
  }

  String formatPhoneNumber(String digits) {
    return AppConstants.countryPrefix + digits;
  }

  // ─── OTP Handling ─────────────────────────────────────────────────
  /// Simule l'envoi d'un OTP
  /// En production, cela appellerait une API
  Future<bool> sendOtp(String phone) async {
    try {
      // Simuler un délai réseau
      await Future.delayed(const Duration(seconds: 1));

      // En production:
      // final response = await http.post(
      //   Uri.parse('${API_URL}/auth/send-otp'),
      //   body: {'phone': phone},
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Vérifie le code OTP
  Future<bool> verifyOtp(String phone, String code) async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      // Validation basique pour la démo
      if (code != AppConstants.validOtpCode) {
        return false;
      }

      // En production:
      // final response = await http.post(
      //   Uri.parse('${API_URL}/auth/verify-otp'),
      //   body: {'phone': phone, 'code': code},
      // );

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Session Management ───────────────────────────────────────────
  Future<void> saveAuthToken(String token) async {
    await _storage.saveAuthToken(token);
  }

  Future<String?> getAuthToken() async {
    return await _storage.getAuthToken();
  }

  Future<void> saveUser(UserModel user) async {
    await _storage.saveUser(user);
  }

  Future<UserModel?> getUser() async {
    return await _storage.getUser();
  }

  Future<void> logout() async {
    await _storage.clearUser();
    await _storage.clearAuthToken();
  }

  // ─── Profile Update ───────────────────────────────────────────────
  /// Met à jour le profil utilisateur
  /// Pourrait appeler une API en production
  Future<bool> updateProfile(UserModel user) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));

      // En production:
      // final response = await http.put(
      //   Uri.parse('${API_URL}/user/profile'),
      //   headers: {'Authorization': 'Bearer $token'},
      //   body: jsonEncode(user.toJson()),
      // );

      await _storage.saveUser(user);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─── Session Check ────────────────────────────────────────────────
  Future<bool> isAuthenticated() async {
    final token = await _storage.getAuthToken();
    final user = await _storage.getUser();
    return token != null && user != null;
  }

  // ─── Password/Pin Management (future) ──────────────────────────────
  /// À implémenter pour ajouter une sécurité supplémentaire
  Future<bool> validatePin(String pin) async {
    // TODO: Implémenter la validation du PIN
    return true;
  }
}
