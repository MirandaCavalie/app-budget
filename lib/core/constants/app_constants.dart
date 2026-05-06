class AppConstants {
  static const String appName = 'Finanzas';
  static const String appVersion = '1.0.0';

  // API
  static const String baseUrl = 'https://api.finanzas.app';
  static const String devBaseUrl = 'http://localhost:8000';

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  static const String primaryCurrencyKey = 'primary_currency';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String lastSyncKey = 'last_sync';

  // Defaults
  static const String defaultCurrency = 'PEN';
  static const String defaultCountry = 'PE';
  static const int autoLockMinutes = 5;
  static const int syncIntervalHours = 6;

  // Pagination
  static const int pageSize = 20;

  // Budget thresholds
  static const double budgetWarningThreshold = 0.8;
  static const double budgetDangerThreshold = 1.0;

  // URL Schemes
  static const String urlScheme = 'finanzas';
  static const String parseDeepLink = 'finanzas://parse';
}
