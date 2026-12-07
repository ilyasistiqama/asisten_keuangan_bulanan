import 'package:local_auth/local_auth.dart';

/// Fingerprint / device PIN lock.
class AppLock {
  final _auth = LocalAuthentication();

  Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Buka Asisten Keuangan Bulanan',
        persistAcrossBackgrounding: true,
      );
    } catch (_) {
      return false;
    }
  }
}
