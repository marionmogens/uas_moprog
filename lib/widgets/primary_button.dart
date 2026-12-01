import 'package:flutter/material.dart';

// Tombol utama selebar layar (pink bawaan, bisa diganti lewat [color]), dengan keadaan "loading":
// saat loading = true tombol nonaktif dan menampilkan indikator putar,
// sehingga user tidak bisa menekan dua kali saat menunggu server.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  // Warna tombol. null = pink bawaan aplikasi.
  final Color? color;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final custom = color;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: custom ?? Colors.pink.shade300,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
          custom?.withOpacity(0.45) ?? Colors.pink.shade100,
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Text(label, style: const TextStyle(fontSize: 15)),
      ),
    );
  }
}