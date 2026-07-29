import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists lightweight user preferences on device (biometric toggle, etc.).
class SettingsService {
  SettingsService._internal();
  static final SettingsService instance = SettingsService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _biometricKey = 'biometric_enabled';

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricKey);
    return value == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricKey, value: enabled.toString());
  }
}
