import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/supabase_config.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'auth_service.dart';

// Favorit disimpan di Supabase (tabel `favorites`) supaya ikut akun dan muncul
// di perangkat lain. Salinan lokal (SharedPreferences) tetap dipakai sebagai
// cache, jadi aplikasi tetap bisa dipakai saat offline:
//  - save() langsung tersimpan di cache, lalu dikirim ke server di belakang
//    layar. Kalau gagal (offline), ditandai "dirty" dan dicoba lagi pada
//    load()/save() berikutnya.
//  - load() menyamakan cache dengan server lalu mengembalikan daftar id.
//  - Favorit lama yang hanya ada di HP digabung dengan yang di server saat
//    pertama kali berhasil terhubung.
//  - Kalau tabel `favorites` belum dibuat, favorit tetap jalan secara lokal.
//
// Nama dan cara pemanggilan sama seperti versi lokal sebelumnya.

class _FavState {
  Set<String> ids;
  bool dirty; // ada perubahan lokal yang belum terkirim ke server
  bool migrated; // favorit lama di HP sudah digabung dengan server

  _FavState(this.ids, this.dirty, this.migrated);
}

class FavoriteStore {
  FavoriteStore._();

  static final Map<String, _FavState> _states = {};

  // Semua komunikasi ke server berjalan satu per satu supaya urutannya
  // tidak tertukar.
  static Future<void> _chain = Future.value();

  // Kunci id sama dengan versi lokal lama, jadi favorit lama otomatis terbaca.
  static String _kIds(String uid) => 'favorite_ids_$uid';
  static String _kDirty(String uid) => 'favorite_dirty_$uid';
  static String _kMigrated(String uid) => 'favorite_migrated_$uid';

  // ---------------------------------------------------------------
  // API untuk halaman
  // ---------------------------------------------------------------

  // Samakan dengan server lalu kembalikan id tempat favorit. Kalau offline,
  // yang dikembalikan adalah isi cache.
  static Future<Set<String>> load(String userId) async {
    final s = await _stateOf(userId);
    if (userId.isNotEmpty) {
      await _serial(() => _sync(userId, s));
    }
    return Set<String>.of(s.ids);
  }

  // Simpan seluruh daftar favorit. Cache langsung diperbarui, pengiriman ke
  // server berjalan di belakang layar.
  static Future<void> save(String userId, Set<String> ids) async {
    final s = await _stateOf(userId);
    if (!s.dirty && _sameSet(s.ids, ids)) return; // tidak ada yang berubah
    s.ids = Set<String>.of(ids);
    s.dirty = true;
    await _persist(userId, s);
    if (userId.isNotEmpty) {
      unawaited(_serial(() => _sync(userId, s)).catchError((_) {}));
    }
  }

  // ---------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------
  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  static Future<T> _serial<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    _chain = _chain.then((_) async {
      try {
        completer.complete(await job());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  static Future<_FavState> _stateOf(String uid) async {
    final existing = _states[uid];
    if (existing != null) return existing;

    final prefs = await SharedPreferences.getInstance();
    final st = _FavState(
      (prefs.getStringList(_kIds(uid)) ?? const <String>[]).toSet(),
      prefs.getBool(_kDirty(uid)) ?? false,
      prefs.getBool(_kMigrated(uid)) ?? false,
    );
    // Kalau pemanggil lain sudah membuat state lebih dulu, pakai yang itu.
    return _states.putIfAbsent(uid, () => st);
  }

  static Future<void> _persist(String uid, _FavState s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kIds(uid), s.ids.toList());
    await prefs.setBool(_kDirty(uid), s.dirty);
    await prefs.setBool(_kMigrated(uid), s.migrated);
  }

  static Future<Map<String, String>> _headers() async {
    final auth = AuthService.instance;
    final token = await auth.getValidToken();
    return auth.authHeaders(token);
  }

  static Future<Set<String>> _fetchRemote(
      String uid, Map<String, String> headers) async {
    final res = await ApiClient.send(() => http.get(
      Uri.parse(
          '${SupabaseConfig.restUrl}/favorites?user_id=eq.$uid&select=venue_id'),
      headers: headers,
    ));
    if (res.statusCode != 200) throw ApiClient.errorFrom(res);

    final list = jsonDecode(res.body) as List<dynamic>;
    return {
      for (final row in list) (row as Map<String, dynamic>)['venue_id'].toString(),
    };
  }

  // Samakan server dengan [desired]. true = semua berhasil diterapkan.
  // id yang ditolak karena tempatnya sudah tidak ada / formatnya tidak valid
  // dibuang dari [desired] dan cache.
  static Future<bool> _push(
      String uid,
      Map<String, String> headers,
      Set<String> desired,
      Set<String> remote,
      _FavState s,
      ) async {
    final toAdd = desired.difference(remote).toList();
    final toRemove = remote.difference(desired).toList();

    try {
      for (final id in toAdd) {
        try {
          final res = await ApiClient.send(() => http.post(
            Uri.parse(
                '${SupabaseConfig.restUrl}/favorites?on_conflict=user_id,venue_id'),
            headers: {
              ...headers,
              'Content-Type': 'application/json',
              'Prefer': 'resolution=ignore-duplicates,return=minimal',
            },
            body: jsonEncode({'venue_id': id}),
          ));
          if (res.statusCode < 200 || res.statusCode >= 300) {
            throw ApiClient.errorFrom(res);
          }
        } on ApiException catch (e) {
          if (e.isNetwork) return false; // offline: coba lagi nanti
          // 23503 = tempat sudah dihapus, 22P02 = id bukan uuid (data lama).
          if (e.code == '23503' || e.code == '22P02') {
            s.ids.remove(id);
            desired.remove(id);
            continue;
          }
          return false; // ditolak server (mis. SQL belum dijalankan)
        }
      }

      if (toRemove.isNotEmpty) {
        final list = toRemove.join(',');
        final res = await ApiClient.send(() => http.delete(
          Uri.parse(
              '${SupabaseConfig.restUrl}/favorites?user_id=eq.$uid&venue_id=in.($list)'),
          headers: headers,
        ));
        if (res.statusCode < 200 || res.statusCode >= 300) {
          throw ApiClient.errorFrom(res);
        }
      }
      return true;
    } on ApiException {
      return false;
    }
  }

  static Future<void> _sync(String uid, _FavState s) async {
    try {
      final headers = await _headers();
      final remote = await _fetchRemote(uid, headers);

      // Sinkron pertama: favorit lama di HP digabung dengan yang di server,
      // lalu yang hanya ada di HP ikut diunggah.
      if (!s.migrated) {
        s.ids = {...s.ids, ...remote};
        s.dirty = true;
        s.migrated = true;
      }

      if (s.dirty) {
        final snapshot = Set<String>.of(s.ids);
        final ok = await _push(uid, headers, snapshot, remote, s);
        // Kalau daftar berubah lagi selama pengiriman, tetap dirty supaya
        // versi terbarunya ikut terkirim.
        if (ok && _sameSet(s.ids, snapshot)) s.dirty = false;
      } else {
        // Tidak ada perubahan lokal: server adalah sumber kebenaran.
        s.ids = remote;
      }
    } catch (_) {
      // Offline / belum login / tabel belum dibuat: pakai cache saja.
    } finally {
      await _persist(uid, s);
    }
  }
}