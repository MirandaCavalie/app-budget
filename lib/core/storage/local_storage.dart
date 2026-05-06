import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

class LocalStorageService {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<bool> isOnboardingComplete() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.onboardingCompleteKey) ?? false;
  }

  Future<void> setOnboardingComplete() async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.onboardingCompleteKey, true);
  }

  Future<String> getPrimaryCurrency() async {
    final prefs = await _preferences;
    return prefs.getString(AppConstants.primaryCurrencyKey) ??
        AppConstants.defaultCurrency;
  }

  Future<void> setPrimaryCurrency(String currency) async {
    final prefs = await _preferences;
    await prefs.setString(AppConstants.primaryCurrencyKey, currency);
  }

  Future<bool> isBiometricEnabled() async {
    final prefs = await _preferences;
    return prefs.getBool(AppConstants.biometricEnabledKey) ?? false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await _preferences;
    await prefs.setBool(AppConstants.biometricEnabledKey, enabled);
  }

  Future<DateTime?> getLastSync() async {
    final prefs = await _preferences;
    final ms = prefs.getInt(AppConstants.lastSyncKey);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  Future<void> setLastSync(DateTime time) async {
    final prefs = await _preferences;
    await prefs.setInt(AppConstants.lastSyncKey, time.millisecondsSinceEpoch);
  }
}
