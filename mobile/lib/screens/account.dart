import 'dart:async';

import 'package:flutter/material.dart';

import '../demo_data.dart';
import '../ui.dart';
import '../services/api_client.dart';
import 'ukms.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.signIn,
    required this.onSignIn,
    required this.demoMode,
    this.initialError,
  });
  final FutureOr<Student> Function(String email, String password) signIn;
  final bool demoMode;
  final String? initialError;
  final ValueChanged<Student> onSignIn;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool reveal = false;
  late String? error = widget.initialError;
  bool submitting = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (submitting || !form.currentState!.validate()) return;
    setState(() {
      submitting = true;
      error = null;
    });
    try {
      final student = await widget.signIn(email.text, password.text);
      if (mounted) widget.onSignIn(student);
    } on ApiException catch (failure) {
      if (mounted) setState(() => error = failure.message);
    } catch (_) {
      if (mounted) setState(() => error = 'Login gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AutofillGroup(
            child: Form(
              key: form,
              child: PageBody(
                children: [
                  const Align(alignment: Alignment.centerLeft, child: Brand()),
                  const CampusBanner(
                    title: 'Ruang kegiatan\nmahasiswa',
                    subtitle:
                        'Jelajahi UKM, ikuti kegiatan, dan buka tiketmu dalam satu aplikasi.',
                  ),
                  PageHeading(
                    'Masuk',
                    widget.demoMode
                        ? 'Akses portal mahasiswa dengan akun demo.'
                        : 'Masuk dengan email dan kata sandi akun mahasiswa SIP UKM.',
                  ),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (value) => (value ?? '').trim().contains('@')
                        ? null
                        : 'Masukkan email yang valid.',
                  ),
                  TextFormField(
                    controller: password,
                    obscureText: !reveal,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: reveal
                            ? 'Sembunyikan kata sandi'
                            : 'Tampilkan kata sandi',
                        icon: Icon(
                          reveal
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(() => reveal = !reveal),
                      ),
                    ),
                    validator: (value) =>
                        (value ?? '').isEmpty ? 'Masukkan kata sandi.' : null,
                  ),
                  if (error != null)
                    Text(error!, style: const TextStyle(color: red)),
                  FilledButton(
                    onPressed: submitting ? null : submit,
                    child: Text(submitting ? 'Sedang masuk…' : 'Masuk'),
                  ),
                  if (widget.demoMode)
                    OutlinedButton.icon(
                      onPressed: () {
                        email.text = DemoData.student.email;
                        password.text = DemoData.password;
                        setState(() => error = null);
                      },
                      icon: const Icon(Icons.auto_fix_high_outlined),
                      label: const Text('Isi akun demo'),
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

class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    this.data,
    required this.student,
    required this.onSignOut,
    this.onApplications,
  });
  final DemoData? data;
  final Student student;
  final VoidCallback onSignOut;
  final VoidCallback? onApplications;

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const PageHeading(
        'Akun',
        'Profil mahasiswa Politeknik Negeri Banyuwangi.',
      ),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const IconTile(Icons.person_outline, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const StatusBadge('Mahasiswa'),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            MetaLine(Icons.badge_outlined, 'NIM ${student.nim}'),
            const SizedBox(height: 9),
            MetaLine(Icons.alternate_email, student.email),
          ],
        ),
      ),
      if (data != null || onApplications != null)
        Panel(
          onTap: onApplications ?? () => openApplications(context, data!),
          child: const Row(
            children: [
              IconTile(Icons.history),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Riwayat pengajuan UKM',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      if (data != null)
        const Panel(
          child: MetaLine(
            Icons.info_outline,
            'Mode demo. Perubahan berlaku selama aplikasi berjalan.',
          ),
        ),
      OutlinedButton.icon(
        onPressed: () async {
          final logout = await confirm(
            context,
            'Keluar dari akun?',
            'Kamu akan kembali ke halaman masuk.',
            'Keluar',
          );
          if (context.mounted && logout) onSignOut();
        },
        icon: const Icon(Icons.logout),
        label: const Text('Keluar'),
      ),
    ],
  );
}
