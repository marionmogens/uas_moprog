// Isi Syarat & Ketentuan PadelBook. Dipisah dari tampilan supaya mudah
// diubah tanpa menyentuh kode halaman.
class TermsSection {
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;
  const TermsSection({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });
}

const String termsUpdated = 'Terakhir diperbarui: 1 Desember 2026';

const String termsIntro =
    'Selamat datang di PadelBook. Mohon baca syarat dan ketentuan berikut '
    'sebelum membuat akun. Dengan mendaftar dan memakai aplikasi, kamu '
    'menyatakan telah membaca, memahami, dan menyetujuinya.';

const String termsNotice =
    'PadelBook dikembangkan sebagai proyek pembelajaran (tugas kuliah). '
    'Pembayaran di aplikasi adalah simulasi: tidak ada uang yang dipotong '
    'dan tidak ada transfer sungguhan.';

const List<TermsSection> termsSections = [
  TermsSection(
    title: 'Persetujuan dan Layanan',
    paragraphs: [
      'PadelBook adalah aplikasi untuk mencari dan memesan lapangan atau '
          'kelas padel, mengajukan dan mengelola tempat bagi pemilik, serta '
          'mencatat skor turnamen lewat fitur Kompetisi.',
      'Jika kamu tidak setuju dengan ketentuan ini, mohon tidak mendaftar '
          'atau memakai aplikasi.',
    ],
  ),
  TermsSection(
    title: 'Akun dan Keamanan',
    bullets: [
      'Isi data yang benar: nama lengkap, nomor HP aktif, dan email aktif. '
          'Satu email hanya untuk satu akun.',
      'Email wajib diverifikasi dengan kode yang dikirim ke emailmu. Akun '
          'yang belum diverifikasi belum bisa dipakai masuk.',
      'Kata sandi minimal 6 karakter. Jaga kerahasiaan kata sandi dan kode '
          'verifikasi, dan jangan membagikannya kepada siapa pun. Aktivitas '
          'dari akunmu dianggap dilakukan olehmu.',
      'Fitur Ingat saya menyimpan email dan kata sandi secara terenkripsi di '
          'perangkatmu agar kolom masuk terisi otomatis setelah keluar. '
          'Jangan mengaktifkannya di perangkat milik bersama, dan kamu bisa '
          'menghapus data tersimpan kapan saja dari halaman Masuk.',
      'Mode Tamu hanya untuk melihat lapangan, kelas, dan ulasan. Memesan, '
          'menyimpan favorit, melihat aktivitas, dan memakai Kompetisi '
          'membutuhkan akun.',
    ],
  ),
  TermsSection(
    title: 'Pemesanan',
    bullets: [
      'Pilih durasi, tambahan, dan jadwal. Jam yang berlabel Penuh sudah '
          'dipesan pengguna lain dan tidak bisa dipilih.',
      'Pemesanan bisa dilakukan sampai 30 hari ke depan. Jumlah jam yang '
          'dipilih harus sama dengan durasi dan berurutan.',
      'Pesanan dinyatakan berhasil setelah pembayaran selesai dan kode '
          'booking diterbitkan. Simpan kode itu sebagai bukti pesanan.',
      'Pemilik tempat dapat menutup pemesanan sementara. Pesanan yang sudah '
          'dibayar sebelumnya tetap berlaku.',
      'Catatan untuk penyedia bersifat permintaan, bukan jaminan. Datanglah '
          'tepat waktu sesuai jadwal yang dipesan.',
    ],
  ),
  TermsSection(
    title: 'Pembayaran',
    paragraphs: [
      'Total pembayaran terdiri dari sewa lapangan atau kelas ditambah '
          'tambahan yang kamu pilih, dan selalu ditampilkan sebelum kamu '
          'membayar.',
      'Pembayaran di aplikasi ini bersifat simulasi untuk keperluan '
          'demonstrasi. Metode Transfer Bank dan E-Wallet hanya tampilan; '
          'angka total, pendapatan, dan refund adalah pencatatan data '
          'tanpa perpindahan uang sungguhan.',
    ],
  ),
  TermsSection(
    title: 'Pembatalan dan Refund',
    bullets: [
      'Reservasi bisa dibatalkan paling lambat H-1 sebelum tanggal main. '
          'Pada hari H, reservasi tidak bisa dibatalkan.',
      'Refund sebesar 50% dari total bayar, dicatat pada reservasi yang '
          'dibatalkan.',
      'Setelah dibatalkan, jam tersebut dibuka kembali untuk pengguna lain '
          'dan pembatalan tidak bisa dibatalkan lagi.',
    ],
  ),
  TermsSection(
    title: 'Ulasan dan Konten Pengguna',
    paragraphs: [
      'Ulasan hanya bisa diberikan oleh pengguna yang pernah memesan di '
          'tempat tersebut (pesanan tidak dibatalkan). Satu pengguna satu '
          'ulasan per tempat, dan bisa diubah dengan memberi ulasan lagi.',
      'Tulislah ulasan yang jujur dan sopan. Dilarang memuat:',
    ],
    bullets: [
      'ujaran kebencian, penghinaan, atau hal yang menyinggung SARA;',
      'kata-kata kasar, konten dewasa, atau ancaman;',
      'data pribadi orang lain, iklan, atau spam;',
      'informasi palsu atau menyesatkan.',
    ],
  ),
  TermsSection(
    title: 'Ketentuan untuk Pemilik Tempat',
    bullets: [
      'Akun pelangganmu otomatis menjadi Pemilik Tempat setelah pengajuan '
          'tempat pertama disetujui admin.',
      'Data tempat (alamat, harga, jam buka-tutup, fasilitas, dan foto) '
          'harus benar. Gunakan foto milikmu sendiri atau yang kamu punya '
          'izinnya.',
      'Admin berhak menyetujui, menolak (disertai alasan), atau menangguhkan '
          'tempat yang tidak sesuai ketentuan.',
      'Dari setiap pesanan yang sudah dibayar, 80% menjadi pendapatan bersih '
          'pemilik tempat dan 20% adalah komisi PadelBook.',
      'Pemilik bertanggung jawab atas ketersediaan dan kualitas layanan, '
          'dan perlu menutup pemesanan bila tidak bisa melayani.',
      'Pemilik dapat menghapus ulasan yang tidak pantas, hanya pada tempat '
          'miliknya sendiri. Rating dihitung ulang otomatis.',
    ],
  ),
  TermsSection(
    title: 'Fitur Kompetisi',
    paragraphs: [
      'Kompetisi membantu mencatat skor turnamen (Americano, Mexicano, dan '
          'Knockout). Jadwal dan peringkat dihitung otomatis dari skor yang '
          'kamu masukkan, jadi pastikan skor yang diisi benar.',
      'Data turnamen disimpan di perangkatmu dan terpisah untuk tiap akun. '
          'Data ini tidak dicadangkan ke server dan dapat hilang bila data '
          'aplikasi dihapus atau perangkat diganti.',
    ],
  ),
  TermsSection(
    title: 'Data Pribadi dan Privasi',
    bullets: [
      'Data yang kami simpan: nama, nomor HP, email, riwayat pesanan, '
          'ulasan, dan data tempat bagi pemilik.',
      'Nama dan nomor HP pemesan dapat dilihat Pemilik Tempat dan Admin '
          'untuk keperluan pesanan yang bersangkutan.',
      'Lokasi bersifat opsional dan hanya dipakai di perangkatmu untuk '
          'menghitung jarak (fitur Dekat saya). Lokasimu tidak disimpan di '
          'server. Pemilik yang mengisi titik koordinat tempat menyimpan '
          'koordinat tempat itu.',
      'Data disimpan pada layanan basis data cloud (Supabase) dan tidak '
          'dijual kepada pihak ketiga.',
      'Kamu dapat mengubah nama dan nomor HP lewat tab Akun. Untuk '
          'penghapusan akun, hubungi pengelola aplikasi.',
    ],
  ),
  TermsSection(
    title: 'Larangan',
    paragraphs: ['Kamu setuju untuk tidak:'],
    bullets: [
      'memakai akun orang lain atau memberikan data palsu;',
      'membuat pesanan palsu atau berulang untuk menghalangi pengguna lain '
          'mendapatkan jam;',
      'mengakali sistem pembatalan, refund, ulasan, atau pendapatan;',
      'mengganggu, meretas, atau mencoba mengakses data yang bukan '
          'milikmu.',
    ],
  ),
  TermsSection(
    title: 'Batasan Tanggung Jawab',
    paragraphs: [
      'Layanan diberikan sebagaimana adanya dan kami tidak menjamin '
          'aplikasi selalu bebas gangguan. Pengembang tidak bertanggung '
          'jawab atas cedera atau kerusakan yang terjadi saat bermain di '
          'lokasi, perbedaan antara informasi tempat dan kondisi sebenarnya, '
          'maupun hilangnya data turnamen yang tersimpan di perangkat.',
      'Pelanggaran terhadap ketentuan ini dapat berakibat penangguhan atau '
          'penghapusan akun.',
    ],
  ),
  TermsSection(
    title: 'Perubahan Ketentuan dan Kontak',
    paragraphs: [
      'Ketentuan ini dapat diperbarui sewaktu-waktu. Dengan terus memakai '
          'aplikasi setelah pembaruan, kamu dianggap menyetujui versi '
          'terbaru. Ketentuan ini tunduk pada hukum yang berlaku di '
          'Republik Indonesia.',
      'Pertanyaan tentang ketentuan ini dapat disampaikan kepada pengelola '
          'aplikasi PadelBook.',
    ],
  ),
];