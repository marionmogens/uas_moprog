import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'auth_service.dart';

// Hasil unggah: [path] disimpan di kolom image_path (untuk menghapus file
// lama), [url] disimpan di image_url (untuk menampilkan foto).
class UploadedImage {
  final String path;
  final String url;
  const UploadedImage({required this.path, required this.url});
}

// Unggah foto tempat ke Supabase Storage (bucket publik `venue-images`).
// File disimpan di folder milik pengguna: <user_id>/<waktu>.<ekstensi>.
class ImageUploadService {
  ImageUploadService._();
  static final ImageUploadService instance = ImageUploadService._();

  static const String bucket = 'venue-images';
  static const int maxBytes = 5 * 1024 * 1024; // 5 MB, sama dengan bucket
  // Unggah memakai batas waktu sendiri, lebih longgar dari ApiClient (15 dtk).
  static const Duration _uploadTimeout = Duration(seconds: 60);

  static const Map<String, String> _mimeByExt = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  final AuthService _auth = AuthService.instance;

  static String extOf(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  static bool isAllowedExt(String ext) => _mimeByExt.containsKey(ext);

  static String publicUrl(String path) =>
      '${SupabaseConfig.url}/storage/v1/object/public/$bucket/$path';

  Future<UploadedImage> upload({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final ext = extOf(fileName);
    final mime = _mimeByExt[ext];
    if (mime == null) {
      throw const ApiException('Format foto harus JPG, PNG, atau WebP.');
    }
    if (bytes.length > maxBytes) {
      throw const ApiException('Ukuran foto terlalu besar (maksimal 5 MB).');
    }
    final uid = _auth.currentUser?.id;
    if (uid == null) {
      throw const ApiException('Silakan masuk dulu untuk mengunggah foto.');
    }

    final token = await _auth.getValidToken();
    final path = '$uid/${DateTime.now().microsecondsSinceEpoch}.$ext';
    final headers = {
      ..._auth.authHeaders(token),
      'Content-Type': mime,
      'Cache-Control': 'max-age=31536000', // nama file unik, aman di-cache lama
      'x-upsert': 'false',
    };

    final res = await _post(
      Uri.parse('${SupabaseConfig.url}/storage/v1/object/$bucket/$path'),
      headers,
      bytes,
    );
    if (res.statusCode != 200 && res.statusCode != 201) {
      if (res.statusCode == 413) {
        throw const ApiException(
          'Ukuran foto terlalu besar (maksimal 5 MB).',
          statusCode: 413,
        );
      }
      throw ApiClient.errorFrom(res);
    }
    return UploadedImage(path: path, url: publicUrl(path));
  }

  Future<http.Response> _post(
      Uri uri,
      Map<String, String> headers,
      Uint8List bytes,
      ) async {
    try {
      return await http
          .post(uri, headers: headers, body: bytes)
          .timeout(_uploadTimeout);
    } on TimeoutException {
      throw const ApiException(
        'Unggah foto terlalu lama. Coba lagi dengan foto yang lebih kecil.',
        isNetwork: true,
      );
    } catch (_) {
      throw const ApiException(
        'Tidak bisa terhubung ke internet. Periksa koneksimu.',
        isNetwork: true,
      );
    }
  }

  // Hapus file lama. Gagal dihapus tidak mengganggu pengguna, jadi diam saja.
  Future<void> delete(String path) async {
    if (path.isEmpty) return;
    try {
      final token = await _auth.getValidToken();
      await http
          .delete(
        Uri.parse('${SupabaseConfig.url}/storage/v1/object/$bucket/$path'),
        headers: _auth.authHeaders(token),
      )
          .timeout(ApiClient.timeout);
    } catch (_) {}
  }
}