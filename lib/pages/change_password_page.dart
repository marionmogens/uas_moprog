import 'package:flutter/material.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../utils/ui_helpers.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

// Halaman "Ubah Kata Sandi": kata sandi lama -> kata sandi baru -> ulangi.
// Kata sandi lama diverifikasi ke server dulu, jadi orang yang meminjam HP
// yang sedang login tidak bisa mengganti kata sandi begitu saja.
class ChangePasswordPage extends StatefulWidget {
  // Warna aksen halaman akun: pink (pelanggan/pemilik) atau indigo (admin).
  final Color accent;
  const ChangePasswordPage({super.key, required this.accent});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideOld = true;
  bool _hideNew = true; // berlaku untuk kolom baru dan ulangi
  bool _saving = false;

  // Pesan "kata sandi lama salah", tampil selama isi kolom masih sama dengan
  // yang ditolak, lalu hilang sendiri begitu diketik ulang.
  String? _oldError;
  String _oldErrorFor = '';

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _saving = true);
    try {
      await AuthService.instance.changePassword(
        oldPassword: _oldController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      showMessage(context, 'Kata sandi berhasil diubah');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == ApiException.wrongOldPassword) {
        setState(() {
          _oldError = e.message;
          _oldErrorFor = _oldController.text;
        });
        _formKey.currentState!.validate();
      } else {
        showMessage(context, e.message, isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _eye(bool hidden, VoidCallback onTap) => IconButton(
    icon: Icon(
      hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
    ),
    onPressed: onTap,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.accent,
        foregroundColor: Colors.white,
        title: const Text('Ubah Kata Sandi',
            style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Demi keamanan, masukkan kata sandi lamamu dulu, lalu '
                          'tentukan kata sandi baru (minimal 6 karakter).',
                      style: TextStyle(
                          color: Colors.grey.shade700, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      controller: _oldController,
                      label: 'Kata Sandi Lama',
                      icon: Icons.lock_outline,
                      obscureText: _hideOld,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (v) {
                        if (_oldError != null && v == _oldErrorFor) {
                          return _oldError;
                        }
                        if (v == null || v.isEmpty) {
                          return 'Kata sandi lama wajib diisi';
                        }
                        return null;
                      },
                      suffix: _eye(
                          _hideOld, () => setState(() => _hideOld = !_hideOld)),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _newController,
                      label: 'Kata Sandi Baru',
                      icon: Icons.lock_reset_outlined,
                      obscureText: _hideNew,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final base = Validators.password(v);
                        if (base != null) return base;
                        if (v == _oldController.text) {
                          return 'Kata sandi baru harus berbeda dari yang lama';
                        }
                        return null;
                      },
                      suffix: _eye(
                          _hideNew, () => setState(() => _hideNew = !_hideNew)),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _confirmController,
                      label: 'Ulangi Kata Sandi Baru',
                      icon: Icons.lock_reset_outlined,
                      obscureText: _hideNew,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (!_saving) _submit();
                      },
                      validator: (v) => v == _newController.text
                          ? null
                          : 'Kata sandi tidak sama',
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Simpan Kata Sandi',
                      color: widget.accent,
                      loading: _saving,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}