import 'package:flutter/material.dart';
import '../../models/review.dart';
import '../../widgets/reviews_section.dart';
import '../../widgets/star_rating.dart';
import 'admin_actions.dart';

class AdminReviewsTab extends StatefulWidget {
  final List<Review> reviews;
  final Future<void> Function() onRefresh;
  const AdminReviewsTab({super.key, required this.reviews, required this.onRefresh});

  @override
  State<AdminReviewsTab> createState() => _AdminReviewsTabState();
}

class _AdminReviewsTabState extends State<AdminReviewsTab> {
  static const String _allVenues = '*'; // nilai "semua tempat"

  String _venueId = _allVenues; // filter per lapangan / kelas
  int? _stars; // null = semua bintang

  @override
  Widget build(BuildContext context) {
    final all = widget.reviews;

    // Daftar tempat yang punya ulasan (untuk pilihan filter), urut abjad.
    final names = <String, String>{};
    final counts = <String, int>{};
    for (final r in all) {
      if (r.venueId.isEmpty) continue;
      names[r.venueId] = r.venueName.isEmpty ? '(tanpa nama)' : r.venueName;
      counts[r.venueId] = (counts[r.venueId] ?? 0) + 1;
    }
    final venueIds = names.keys.toList()
      ..sort((a, b) => names[a]!.toLowerCase().compareTo(names[b]!.toLowerCase()));

    // Kalau tempat yang dipilih sudah tidak ada setelah muat ulang -> semua.
    final selected = names.containsKey(_venueId) ? _venueId : _allVenues;

    // Ringkasan & grafik mengikuti filter tempat; daftar juga mengikuti bintang.
    final base = selected == _allVenues
        ? all
        : all.where((r) => r.venueId == selected).toList();
    final shown = _stars == null ? base : base.where((r) => r.rating == _stars).toList();
    final avg = base.isEmpty ? 0.0 : base.fold<int>(0, (s, r) => s + r.rating) / base.length;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildVenueFilter(selected, venueIds, names, counts, all.length),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(base.isEmpty ? '-' : avg.toStringAsFixed(1),
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 34, color: adminColor)),
                    StarRating(rating: avg, size: 16),
                    const SizedBox(height: 2),
                    Text('${base.length} ulasan',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      for (var s = 5; s >= 1; s--) _bar(s, base),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip('Semua', null),
                for (var s = 5; s >= 1; s--) _chip('$s ★', s),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada ulasan')),
            ),
          // Nama tempat disembunyikan kalau sudah difilter ke satu tempat.
          for (final r in shown)
            ReviewTile(review: r, showVenue: selected == _allVenues),
        ],
      ),
    );
  }

  // Pilihan tempat: "Semua lapangan & kelas" atau satu tempat tertentu.
  Widget _buildVenueFilter(
      String selected,
      List<String> venueIds,
      Map<String, String> names,
      Map<String, int> counts,
      int total,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected == _allVenues
              ? Colors.grey.shade300
              : adminColor.withOpacity(0.6),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.storefront_outlined, size: 20, color: adminColor),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selected,
                isExpanded: true,
                icon: Icon(Icons.expand_more, color: adminColor),
                style: const TextStyle(fontSize: 13.5, color: Colors.black87),
                items: [
                  DropdownMenuItem<String>(
                    value: _allVenues,
                    child: Text('Semua lapangan & kelas ($total)'),
                  ),
                  for (final id in venueIds)
                    DropdownMenuItem<String>(
                      value: id,
                      child: Text(
                        '${names[id]} (${counts[id]})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _venueId = v ?? _allVenues),
              ),
            ),
          ),
          if (selected != _allVenues)
            IconButton(
              tooltip: 'Tampilkan semua',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => setState(() => _venueId = _allVenues),
            ),
        ],
      ),
    );
  }

  Widget _chip(String label, int? value) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: _stars == value,
      selectedColor: adminColor.withOpacity(0.18),
      onSelected: (_) => setState(() => _stars = value),
    ),
  );

  Widget _bar(int stars, List<Review> all) {
    final count = all.where((r) => r.rating == stars).length;
    final fraction = all.isEmpty ? 0.0 : count / all.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 14, child: Text('$stars', style: const TextStyle(fontSize: 11))),
          const Icon(Icons.star, size: 11, color: Colors.orange),
          const SizedBox(width: 6),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: Colors.grey.shade200,
                color: Colors.orange,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 22,
            child: Text('$count',
                textAlign: TextAlign.right, style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}