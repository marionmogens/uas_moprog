import 'package:geolocator/geolocator.dart';

class UserLocation {
  final double latitude;
  final double longitude;
  const UserLocation(this.latitude, this.longitude);
}

class LocationException implements Exception {
  final String message;
  final bool openAppSettings;
  final bool openLocationSettings;
  const LocationException(this.message,
      {this.openAppSettings = false, this.openLocationSettings = false});

  @override
  String toString() => message;
}

class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  // Lokasi terakhir yang didapat (dipakai bersama oleh Beranda dan form tempat).
  UserLocation? last;
  DateTime? _lastAt;

  // Cek GPS menyala dan izin lokasi (meminta izin bila belum ada).
  Future<void> _ensureReady() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationException(
        'Layanan lokasi di perangkat sedang mati. Aktifkan GPS lalu coba lagi.',
        openLocationSettings: true,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
          'Izin lokasi ditolak, jadi lapangan terdekat tidak bisa ditampilkan.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Izin lokasi diblokir. Izinkan lokasi lewat pengaturan aplikasi.',
        openAppSettings: true,
      );
    }
  }

  UserLocation _remember(Position p, {DateTime? at}) {
    last = UserLocation(p.latitude, p.longitude);
    _lastAt = at ?? DateTime.now();
    return last!;
  }

  // Lokasi terakhir yang diketahui sistem Android (langsung ada, tanpa
  // menunggu GPS). Dipakai hanya kalau masih baru.
  Future<Position?> _lastKnown(Duration maxAge) async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      if (p == null) return null;
      final DateTime? ts = p.timestamp;
      if (ts == null || DateTime.now().difference(ts) > maxAge) return null;
      return p;
    } catch (_) {
      return null;
    }
  }

  // CEPAT. Urutannya dari yang paling cepat:
  //  1) lokasi yang baru didapat aplikasi (kurang dari 2 menit lalu),
  //  2) lokasi terakhir dari sistem (kurang dari 5 menit),
  //  3) satu pembacaan akurasi rendah (jaringan/Wi-Fi), biasanya 1-3 detik,
  //     batas tunggu 10 detik.
  // Untuk hasil yang lebih teliti, lanjutkan dengan [refine].
  Future<UserLocation> getCurrent() async {
    final cached = last;
    final at = _lastAt;
    if (cached != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 2)) {
      return cached;
    }

    await _ensureReady();

    final known = await _lastKnown(const Duration(minutes: 5));
    if (known != null) return _remember(known, at: known.timestamp);

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return _remember(pos);
    } catch (_) {
      throw const LocationException(
          'Gagal mendapatkan lokasimu. Coba lagi di tempat yang sinyalnya lebih baik.');
    }
  }

  // TELITI (lebih lambat, memakai GPS). Dijalankan di latar belakang setelah
  // [getCurrent]. Mengembalikan null kalau gagal; tidak melempar error.
  Future<UserLocation?> refine() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return _remember(pos);
    } catch (_) {
      return null;
    }
  }

  double distanceKm(UserLocation from, double lat, double lng) {
    return Geolocator.distanceBetween(
        from.latitude, from.longitude, lat, lng) /
        1000;
  }

  Future<void> openAppSettings() => Geolocator.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}