import 'package:flutter/material.dart';
import '../../data/terms_content.dart';
import '../../widgets/primary_button.dart';

// Halaman Syarat & Ketentuan. Dibuka dari halaman Daftar (showAccept = true):
// tombol "Saya Mengerti & Setuju" menutup halaman dan mengembalikan true,
// sehingga kotak persetujuan di halaman Daftar otomatis tercentang.
class TermsPage extends StatelessWidget {
  final bool showAccept;
  const TermsPage({super.key, this.showAccept = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.pink.shade300,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Syarat & Ketentuan',
            style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeader(),
                const SizedBox(height: 12),
                _buildNotice(),
                const SizedBox(height: 12),
                for (var i = 0; i < termsSections.length; i++)
                  _buildSection(i + 1, termsSections[i]),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: showAccept
          ? SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: PrimaryButton(
            label: 'Saya Mengerti & Setuju',
            onPressed: () => Navigator.pop(context, true),
          ),
        ),
      )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: Colors.pink.shade300),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('PadelBook · Syarat & Ketentuan',
                    style:
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(termsUpdated,
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
          const SizedBox(height: 10),
          Text(termsIntro,
              style: TextStyle(
                  fontSize: 13, height: 1.5, color: Colors.grey.shade800)),
        ],
      ),
    );
  }

  Widget _buildNotice() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.amber.shade800),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(termsNotice, style: TextStyle(fontSize: 12.5, height: 1.45)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(int number, TermsSection s) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: Colors.pink.shade50, shape: BoxShape.circle),
                child: Text('$number',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink.shade400)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(s.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14.5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final p in s.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p,
                  style: TextStyle(
                      fontSize: 13, height: 1.5, color: Colors.grey.shade800)),
            ),
          for (final b in s.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                          color: Colors.pink.shade300, shape: BoxShape.circle),
                    ),
                  ),
                  Expanded(
                    child: Text(b,
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Colors.grey.shade800)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}