import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';

// ─── Auth State ───────────────────────────────────────────────────
class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final String? error;
  final bool isLoading;

  AuthState({
    this.isAuthenticated = false,
    this.user,
    this.error,
    this.isLoading = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    String? error,
    bool? isLoading,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      error: error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── Auth Notifier ────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState());

  // Simulate splash screen duration
  Future<void> initSplash() async {
    await Future.delayed(const Duration(milliseconds: 1600));
  }

  // Validate phone number
  bool validatePhone(String digits) {
    final regex = RegExp(AppConstants.phoneRegex);
    return regex.hasMatch(digits);
  }

  // Send OTP (simulate)
  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Erreur lors de l\'envoi du code',
      );
    }
  }

  // Verify OTP
  Future<bool> verifyOtp(String code, String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await Future.delayed(const Duration(seconds: 1));

      // Simulate OTP verification
      if (code == AppConstants.validOtpCode) {
        // Extract initials from last 4 digits of phone
        final initials = phone.substring(phone.length - 4, phone.length - 2);

        final user = UserModel(
          id: 'me',
          name: 'Mon Compte',
          phone: phone,
          avatar: initials,
          online: true,
        );

        state = state.copyWith(
          isAuthenticated: true,
          user: user,
          isLoading: false,
        );
        return true;
      } else {
        state = state.copyWith(isLoading: false, error: 'Code incorrect');
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Erreur de vérification');
      return false;
    }
  }

  // Logout
  void logout() {
    state = AuthState();
  }

  // Reset auth state (used when going back from OTP screen)
  void resetState() {
    state = state.copyWith(error: null, isLoading: false);
  }

  // Update user profile
  void updateUserProfile({
    required String name,
    required String phone,
    String? photo,
    int? age,
    String? email,
    String? location,
  }) {
    if (state.user != null) {
      final initials = name
          .split(' ')
          .map((w) => w[0].toUpperCase())
          .join()
          .substring(0, 2);

      state = state.copyWith(
        user: state.user!.copyWith(
          name: name,
          phone: phone,
          avatar: initials,
          photo: photo,
          age: age,
          email: email,
          location: location,
        ),
      );
    }
  }

  // Update user online status
  void setUserOnline(bool online) {
    if (state.user != null) {
      state = state.copyWith(user: state.user!.copyWith(online: online));
    }
  }
}

// ─── Providers ────────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// Get current user
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});

// Check if authenticated
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

// Check if loading
final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoading;
});

// Get auth error
final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).error;
});
