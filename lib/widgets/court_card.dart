import 'package:flutter/material.dart';
import '../models/padel_court.dart';
import '../utils/formatters.dart';

// Kartu lapangan padel, dipakai berulang di daftar halaman Home.
// Dijadikan StatelessWidget terpisah (bukan method _buildX di dalam State)
// supaya benar-benar reusable dan tidak menggemukkan class halaman Home.
//
// Gesture yang diterapkan (materi Pertemuan 4):
// - onTap        -> buka halaman detail (lewat callback onTap), pakai
//                   InkWell supaya ada efek ripple khas Material
// - onDoubleTap  -> toggle favorite cepat ala "double tap to like"
// - onLongPress  -> tampilkan preview cepat (bottom sheet) dari Home
// Ikon hati punya InkWell SENDIRI di dalam, sengaja dipisah dari
// InkWell luar supaya tap di ikon hati HANYA toggle favorite
// dan tidak ikut membuka halaman detail.
//
// Kartu TIDAK punya tinggi tetap: tingginya mengikuti isi, jadi aman di
// semua ukuran layar dan ukuran font. Teks dibuat satu baris (ellipsis) dan
// harga mengecil otomatis kalau tempatnya sempit.
class CourtCard extends StatelessWidget {
  final PadelCourt court;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleFavorite;

  const CourtCard({
    super.key,
    required this.court,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.network(
                    court.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(Icons.sports_tennis,
                            color: Colors.grey, size: 36),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: _StatusBadge(isAvailable: court.isAvailable),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: onToggleFavorite,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        court.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: court.isFavorite ? Colors.red : Colors.grey,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    court.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          court.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      if (court.distanceKm != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          formatDistance(court.distanceKm!),
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: Colors.pink.shade400,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.orange),
                      const SizedBox(width: 2),
                      Text(
                        court.reviewCount == 0 ? 'Baru' : '${court.rating}',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Harga mengecil otomatis kalau kartu sempit (HP kecil,
                      // 2 kolom) supaya tidak overflow ke samping.
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${formatRupiah(court.pricePerHour)}/jam',
                              style: TextStyle(
                                color: Colors.pink.shade300,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isAvailable;
  const _StatusBadge({required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.green : Colors.redAccent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isAvailable ? 'Tersedia' : 'Penuh',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}