import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  bool _hide = true, _hide2 = true, _agree = false, _busy = false;
  String? _err;

  @override
  void dispose() {
    for (final c in [_name, _code, _email, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final pw = _pw.text;
    String? e;
    if (_name.text.trim().isEmpty ||
        _code.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        pw.isEmpty) {
      e = 'Lengkapi semua data.';
    } else if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim())) {
      e = 'Format email tidak valid.';
    } else if (pw.length < 8 ||
        !RegExp(r'[A-Za-z]').hasMatch(pw) ||
        !RegExp(r'\d').hasMatch(pw)) {
      e = 'Kata sandi minimal 8 karakter, kombinasi huruf dan angka.';
    } else if (pw != _pw2.text) {
      e = 'Konfirmasi kata sandi tidak sama.';
    } else if (!_agree) {
      e = 'Setujui Kebijakan Privasi untuk melanjutkan.';
    }
    if (e != null) {
      setState(() => _err = e);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppDb.register(
          name: _name.text.trim(),
          code: _code.text.trim(),
          email: _email.text.trim(),
          password: pw);
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Akun berhasil dibuat',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: const Text(
              'Silakan masuk dengan ID karyawan atau email dan kata sandi Anda. Setelah masuk, Anda akan diminta mendaftarkan wajah.'),
          actions: [
            FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kDark),
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'))
          ],
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _err = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _field(String label, TextEditingController c, IconData icon,
          {String? hint,
          bool obscure = false,
          Widget? suffix,
          TextInputType? type}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _label(label),
        TextField(
          controller: c,
          obscureText: obscure,
          keyboardType: type,
          decoration: dec('', icon, suffix: suffix).copyWith(hintText: hint),
        ),
      ]);

  Widget _steps() {
    Widget s(String n, String t, bool on) => Text('$n $t',
        style: TextStyle(
            fontSize: 11,
            fontWeight: on ? FontWeight.w800 : FontWeight.w500,
            color: on ? kAccent : kMuted));
    const arrow = Icon(Icons.chevron_right_rounded, size: 16, color: kMuted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        s('1', 'Data diri', true),
        arrow,
        s('2', 'Wajah', false),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Buat akun',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('AKUN KARYAWAN',
                  style: TextStyle(
                      color: kAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .6)),
              const SizedBox(height: 6),
              const Text('Mulai langkah pertama',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              const SizedBox(height: 6),
              const Text('Isi data diri Anda untuk membuat akun absensi.',
                  style: TextStyle(color: kMuted, fontSize: 12)),
              const SizedBox(height: 14),
              _steps(),
              const SizedBox(height: 16),
              _field('Nama lengkap', _name, Icons.person_outline_rounded,
                  hint: 'Nama lengkap Anda'),
              const SizedBox(height: 12),
              _field('ID karyawan', _code, Icons.badge_outlined,
                  hint: 'mis. EMP-0001'),
              const SizedBox(height: 12),
              _field('Email', _email, Icons.mail_outline_rounded,
                  hint: 'nama@email.com', type: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _field('Kata sandi', _pw, Icons.lock_outline_rounded,
                  obscure: _hide,
                  suffix: IconButton(
                    icon: Icon(_hide
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => _hide = !_hide),
                  )),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('Minimal 8 karakter, kombinasi huruf dan angka.',
                    style: TextStyle(color: kMuted, fontSize: 10)),
              ),
              const SizedBox(height: 12),
              _field('Konfirmasi kata sandi', _pw2, Icons.lock_outline_rounded,
                  obscure: _hide2,
                  suffix: IconButton(
                    icon: Icon(_hide2
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => _hide2 = !_hide2),
                  )),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => setState(() => _agree = !_agree),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 24,
                    child: Checkbox(
                      value: _agree,
                      activeColor: kAccent,
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) => setState(() => _agree = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Text(
                          'Saya menyetujui Kebijakan Privasi dan penggunaan data diri untuk absensi.',
                          style: TextStyle(color: kMuted, fontSize: 11)),
                    ),
                  ),
                ]),
              ),
              if (_err != null) ...[
                const SizedBox(height: 10),
                Text(_err!,
                    style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                      backgroundColor: kAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('Daftar',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ]),
                ),
              ),
            ]),
          ),
        ),
      );
}