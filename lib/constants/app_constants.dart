class AppConstants {
  // Auth Constants
  static const String countryPrefix = "+237"; // Cameroon
  static const String validOtpCode = "123456";
  static const int otpLength = 6;
  static const int phoneNumberLength = 9;
  static const Duration otpResendDuration = Duration(seconds: 60);

  // Call Constants
  static const int maxCallDuration = 60; // seconds
  static const Duration callCheckInterval = Duration(milliseconds: 100);

  // Status Constants
  static const Duration statusExpiryDuration = Duration(hours: 48);

  // UI Constants
  static const double borderRadiusSM = 8.0;
  static const double borderRadiusMD = 10.0;
  static const double borderRadiusLG = 14.0;
  static const double borderRadiusXL = 16.0;

  static const double paddingSM = 8.0;
  static const double paddingMD = 12.0;
  static const double paddingLG = 16.0;
  static const double paddingXL = 20.0;

  static const double avatarSizeSM = 34.0;
  static const double avatarSizeMD = 42.0;
  static const double avatarSizeLG = 100.0;
  static const double avatarSizeXL = 110.0;

  // Animation Durations
  static const Duration animationDuration = Duration(milliseconds: 200);
  static const Duration splashDuration = Duration(milliseconds: 1600);
  static const Duration swipeAnimDuration = Duration(milliseconds: 280);
  static const Duration pulseAnimDuration = Duration(seconds: 2);

  // Phone Validation
  static const String phoneRegex = r'^[236789]\d{8}$';

  // Limits
  static const int maxGroupNameLength = 30;
  static const int maxMessageLength = 4096;
  static const int maxStatusCaption = 100;

  // App Info
  static const String appName = "CHATENSPY";
  static const String appEmoji = "⚡";
  static const String appVersion = "1.0.0";

  // Screen Names
  static const String splashScreen = "splash";
  static const String phoneScreen = "phone";
  static const String otpScreen = "otp";
  static const String homeScreen = "home";
  static const String chatScreen = "chat";
  static const String groupChatScreen = "groupChat";
  static const String callScreen = "call";
  static const String profileScreen = "profile";

  // Tab IDs
  static const String messagesTabId = "messages";
  static const String statusesTabId = "statuses";
  static const String friendsTabId = "friends";
  static const String callsTabId = "calls";

  // Group Creation Defaults
  static const List<String> groupAvatarEmojis = ["👥", "🎯", "⭐", "🔥"];

  // Storage Keys
  static const String userStorageKey = "user";
  static const String authTokenKey = "authToken";
  static const String friendsStorageKey = "friends";
  static const String conversationsStorageKey = "conversations";
}

// Regex Patterns
class ValidationPatterns {
  static const String cameroonPhonePattern = r'^[236789]\d{8}$';
  static const String emailPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
}
