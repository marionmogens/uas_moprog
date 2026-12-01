import 'package:flutter/material.dart';
import '../../models/stats_period.dart';
import '../../models/venue_stats.dart';
import '../../services/api_exception.dart';
import '../../services/booking_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/period_chips.dart';
import '../../widgets/stat_tile.dart';
import '../venue_bookings_page.dart';
import 'admin_actions.dart';

// Tab "Pesanan" admin: total pesanan & pendapatan setiap lapangan/kelas.
// Ketuk satu baris untuk melihat daftar pesanannya.
//
// Pilihan periode (Semua, 7 hari terakhir, ...) berada DI LUAR bagian yang
// dimuat ulang, jadi chip tidak ikut hilang saat data dimuat atau gagal dimuat.
class AdminBookingsTab extends StatefulWidget {
  const AdminBookingsTab({super.key});

  @override
  State<AdminBookingsTab> createState() => _AdminBookingsTabState();
}

class _AdminBookingsTabState extends State<AdminBookingsTab> {
  final TextEditingController _searchController = TextEditingController();
  StatsPeriod _period = StatsPeriod.all;
  String? _category; // null = semua
  String _sort = 'revenue'; // revenue | orders | name
  String _query = '';

  List<VenueStats> _all = [];
  bool _loading = true;
  String? _error;
  int _requestId = 0; // jawaban lama diabaikan kalau chip diketuk beruntun

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await BookingService.instance
          .fetchVenueStats(from: _period.from, to: _period.to);
      if (!mounted || id != _requestId) return;
      setState(() {
        _all = data;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = 'Gagal memuat statistik.';
        _loading = false;
      });
    }
  }

  // Chip langsung berubah terpilih, lalu data dimuat ulang.
  void _setPeriod(StatsPeriod p) {
    if (p == _period) return;
    setState(() => _period = p);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          PeriodChips(
            selected: _period,
            color: adminColor,
            onChanged: _setPeriod,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 3,
            child: (_loading && _all.isNotEmpty)
                ? LinearProgressIndicator(
              color: adminColor,
              backgroundColor: adminColor.withOpacity(0.12),
            )
                : null,
          ),
          const SizedBox(height: 8),
          ..._buildBody(),
        ],
      ),
    );
  }

  List<Widget> _buildBody() {
    if (_error != null) return [_buildError()];
    if (_loading && _all.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    return _buildContent(_all);
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(_error ?? 'Gagal memuat statistik.', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildContent(List<VenueStats> all) {
    final q = _query.trim().toLowerCase();
    final list = all.where((s) {
      if (_category != null && s.category != _category) return false;
      if (q.isEmpty) return true;
      return s.venueName.toLowerCase().contains(q) ||
          s.city.toLowerCase().contains(q);
    }).toList();

    switch (_sort) {
      case 'orders':
        list.sort((a, b) => b.totalBookings.compareTo(a.totalBookings));
        break;
      case 'name':
        list.sort((a, b) =>
            a.venueName.toLowerCase().compareTo(b.venueName.toLowerCase()));
        break;
      default:
        list.sort((a, b) => b.revenue.compareTo(a.revenue));
    }

    final totalBookings = list.fold<int>(0, (s, v) => s + v.totalBookings);
    final revenue = list.fold<int>(0, (s, v) => s + v.revenue);
    final cancelled = list.fold<int>(0, (s, v) => s + v.cancelledBookings);

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        selectedColor: adminColor.withOpacity(0.18),
        onSelected: (_) => onTap(),
      ),
    );

    return [
      Row(
        children: [
          Expanded(
            child: StatTile(
              label: 'Total pesanan',
              value: '$totalBookings',
              icon: Icons.receipt_long_outlined,
              color: adminColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              label: 'Total pendapatan',
              value: formatRupiah(revenue),
              icon: Icons.payments_outlined,
              color: Colors.green.shade600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      Text('$cancelled pesanan dibatalkan • periode berdasarkan tanggal main',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
      const SizedBox(height: 12),
      TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Cari nama tempat atau kota...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip('Semua', _category == null,
                    () => setState(() => _category = null)),
            chip('Lapangan', _category == 'Lapangan',
                    () => setState(() => _category = 'Lapangan')),
            chip('Kelas', _category == 'Kelas',
                    () => setState(() => _category = 'Kelas')),
          ],
        ),
      ),
      const SizedBox(height: 4),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip('Urut: pendapatan', _sort == 'revenue',
                    () => setState(() => _sort = 'revenue')),
            chip('Urut: pesanan', _sort == 'orders',
                    () => setState(() => _sort = 'orders')),
            chip('Urut: nama', _sort == 'name',
                    () => setState(() => _sort = 'name')),
          ],
        ),
      ),
      const SizedBox(height: 8),
      if (list.isEmpty)
        const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('Tidak ada tempat')),
        ),
      for (final s in list) _buildRow(s),
    ];
  }

  Widget _buildRow(VenueStats s) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VenueBookingsPage(
            venueId: s.venueId,
            venueName: s.venueName,
            accent: adminColor,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.venueName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13.5)),
                  const SizedBox(height: 2),
                  Text('${s.category} • ${s.city}',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                  const SizedBox(height: 6),
                  Text(
                    '${s.totalBookings} pesanan'
                        '${s.cancelledBookings > 0 ? ' • ${s.cancelledBookings} batal' : ''}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatRupiah(s.revenue),
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                        fontSize: 14)),
                const SizedBox(height: 2),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ],
        ),
      ),
    );
  }
}