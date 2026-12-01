import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/api_exception.dart';
import '../../services/auth_service.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/primary_button.dart';
import '../role_router.dart';
import 'terms_page.dart';
import 'verify_email_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  // String _role = AppUser.roleCustomer; // nilai awal Radio
  bool _agree = false; // nilai awal Checkbox
  bool _obscurePassword = true;
  bool _loading = false;

  // Pesan "email sudah terdaftar" dari server, ditampilkan di bawah kolom email
  // selama isi kolom masih sama dengan email yang ditolak.
  String? _emailError;
  String _emailErrorFor = '';

  // Tautan "Syarat & Ketentuan" di samping kotak persetujuan.
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = _openTerms;

  @override
  void dispose() {
    _termsTap.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // Buka isi Syarat & Ketentuan. Kalau pengguna menekan "Saya Mengerti &
  // Setuju", kotak persetujuan otomatis tercentang.
  Future<void> _openTerms() async {
    final accepted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TermsPage(showAccept: true)),
    );
    if (accepted == true && mounted) setState(() => _agree = true);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final loggedIn = await AuthService.instance.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: AppUser.roleCustomer,
      );
      if (!mounted) return;

      if (loggedIn) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) =>
                homeForUser(AuthService.instance.currentUser!),
          ),
              (route) => false,
        );
      } else {
        // Email wajib diverifikasi dulu: lanjut ke halaman input kode.
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                VerifyEmailPage(email: _emailController.text.trim()),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == ApiException.emailAlreadyRegistered) {
        setState(() {
          _emailError = 'Email sudah terdaftar';
          _emailErrorFor = _emailController.text.trim();
        });
        _formKey.currentState!.validate();
      }
      showMessage(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink.shade300,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Daftar Akun',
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
                    const AuthHeader(
                      title: 'Buat Akun Baru',
                      subtitle: 'Lengkapi data di bawah untuk mulai memakai PadelBook',
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      controller: _nameController,
                      label: 'Nama Lengkap',
                      icon: Icons.person_outline,
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          Validators.required(v, field: 'Nama lengkap'),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Nomor HP',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.phone,
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // Pesan error hilang sendiri begitu email diketik ulang.
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (v) {
                        if (_emailError != null &&
                            (v ?? '').trim() == _emailErrorFor) {
                          return _emailError;
                        }
                        return Validators.email(v);
                      },
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Kata Sandi',
                      icon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      validator: Validators.password,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _confirmController,
                      label: 'Ulangi Kata Sandi',
                      icon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      validator: (v) => v == _passwordController.text
                          ? null
                          : 'Kata sandi tidak sama',
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agree,
                          onChanged: (value) =>
                              setState(() => _agree = value ?? false),
                          activeColor: Colors.pink.shade300,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: GestureDetector(
                              onTap: () => setState(() => _agree = !_agree),
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade800),
                                  children: [
                                    const TextSpan(text: 'Saya setuju dengan '),
                                    TextSpan(
                                      text: 'Syarat & Ketentuan',
                                      recognizer: _termsTap,
                                      style: TextStyle(
                                        color: Colors.pink.shade400,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                    const TextSpan(text: ' PadelBook'),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 14),
                      child: Text(
                        'Ketuk tautan di atas untuk membaca isinya.',
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade500),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Tombol hanya aktif kalau checkbox sudah dicentang.
                    PrimaryButton(
                      label: 'Daftar',
                      loading: _loading,
                      onPressed: _agree ? _submit : null,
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