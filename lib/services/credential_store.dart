import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Email + kata sandi yang diingat di perangkat supaya halaman Masuk terisi
// otomatis setelah pengguna keluar (Keluar). Disimpan di penyimpanan aman
// (Android Keystore), BUKAN di SharedPreferences yang berupa teks biasa.
//
// Aturannya:
//  - Diisi hanya jika kotak "Ingat saya" dicentang saat masuk.
//  - Tetap ada setelah Keluar (itulah gunanya), dan dihapus lewat tombol
//    "Hapus" di halaman Masuk, atau saat "Ingat saya" tidak dicentang.
//  - Semua fungsi aman dipanggil: kalau penyimpanan gagal (mis. beberapa
//    perangkat bermasalah), login tidak ikut gagal.
class SavedCredentials {
  final String email;
  final String password;
  const SavedCredentials(this.email, this.password);
}

class CredentialStore {
  CredentialStore._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _emailKey = 'saved_email';
  static const String _passwordKey = 'saved_password';

  static Future<void> save(String email, String password) async {
    try {
      await _storage.write(key: _emailKey, value: email);
      await _storage.write(key: _passwordKey, value: password);
    } catch (_) {}
  }

  static Future<SavedCredentials?> load() async {
    try {
      final email = await _storage.read(key: _emailKey);
      final password = await _storage.read(key: _passwordKey);
      if (email == null || email.isEmpty || password == null) return null;
      return SavedCredentials(email, password);
    } catch (_) {
      return null;
    }
  }

  // Dipanggil saat kata sandi berubah, supaya data tersimpan tidak basi.
  // Hanya memperbarui jika memang ada data tersimpan untuk email itu.
  static Future<void> updatePasswordIfSaved(
      String email, String newPassword) async {
    final saved = await load();
    if (saved == null) return;
    if (saved.email.toLowerCase() != email.toLowerCase()) return;
    await save(saved.email, newPassword);
  }

  static Future<void> clear() async {
    try {
      await _storage.delete(key: _emailKey);
      await _storage.delete(key: _passwordKey);
    } catch (_) {}
  }
}