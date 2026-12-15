import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';
import '../employees/employees_page.dart';
import 'register_page.dart';
import 'forgot_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _hide = true;
  bool _remember = true;
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final id = _id.text.trim();
    final pw = _pw.text;
    if (id.isEmpty || pw.isEmpty) {
      setState(() => _err = 'Isi ID karyawan dan kata sandi.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final emp = await AppDb.login(id, pw);
      await Session.set(emp, persist: _remember);
    } catch (e) {
      if (mounted) {
        setState(() => _err = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _help() => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Bantuan HR',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: const Text(
              'Hubungi HR untuk reset kata sandi atau pendaftaran akun.\n\nSenin–Jumat · 08:00–17:00 WIB'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'))
          ],
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // hero
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kDark, kDark2]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(11)),
                          child: const Icon(Icons.face_unlock_rounded,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 10),
                        const Text('hadirin',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.5)),
                      ]),
                      const SizedBox(height: 26),
                      const Text('Hadir lebih mudah.\nKerja lebih tenang.',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.5)),
                      const SizedBox(height: 12),
                      const Text(
                          'Absensi, jadwal, dan kebutuhan kerja Anda dalam satu tempat.',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 18),
                      Divider(
                          color: Colors.white.withValues(alpha: .15),
                          height: 1),
                      const SizedBox(height: 12),
                      const Row(children: [
                        Icon(Icons.shield_outlined,
                            color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text('KHUSUS KARYAWAN PERUSAHAAN',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: .5)),
                      ]),
                    ]),
              ),
              const SizedBox(height: 26),
              const Text('Selamat datang kembali',
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5)),
              const SizedBox(height: 4),
              const Text('Masuk dengan akun karyawan Anda.',
                  style: TextStyle(color: kMuted, fontSize: 13)),
              const SizedBox(height: 18),
              _label('Email kantor / ID karyawan'),
              TextField(
                controller: _id,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: dec('', Icons.person_outline_rounded)
                    .copyWith(hintText: 'EMP-0248'),
              ),
              const SizedBox(height: 14),
              _label('Kata sandi'),
              TextField(
                controller: _pw,
                obscureText: _hide,
                onSubmitted: (_) => _submit(),
                decoration: dec('', Icons.lock_outline_rounded,
                    suffix: IconButton(
                      icon: Icon(_hide
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () => setState(() => _hide = !_hide),
                    )),
              ),
              const SizedBox(height: 8),
              Row(children: [
                InkWell(
                  onTap: () => setState(() => _remember = !_remember),
                  child: Row(children: [
                    SizedBox(
                      width: 24,
                      child: Checkbox(
                        value: _remember,
                        activeColor: kAccent,
                        visualDensity: VisualDensity.compact,
                        onChanged: (v) =>
                            setState(() => _remember = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Ingat saya',
                        style: TextStyle(color: kMuted, fontSize: 12)),
                  ]),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ForgotPage())),
                  child: const Text('Lupa kata sandi?',
                      style: TextStyle(
                          color: kAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
              if (_err != null) ...[
                const SizedBox(height: 10),
                Text(_err!,
                    style: const TextStyle(
                        color: Color(0xFFB42318), fontSize: 12)),
              ],
              const SizedBox(height: 16),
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
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Text('Masuk',
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700)),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 18),
                            ]),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Belum punya akun? ',
                          style: TextStyle(color: kMuted, fontSize: 12)),
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const RegisterPage())),
                        child: const Text('Buat akun',
                            style: TextStyle(
                                color: kAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ),
                    ]),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: _help,
                borderRadius: BorderRadius.circular(16),
                child: Box(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const Icon(Icons.headset_mic_outlined, color: kAccent),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Butuh bantuan HR?',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                            Text('Senin–Jumat · 08:00–17:00 WIB',
                                style: TextStyle(color: kMuted, fontSize: 11)),
                          ]),
                    ),
                    const Icon(Icons.north_east_rounded,
                        color: kAccent, size: 18),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                    'Akses absensi tersedia setelah akun divalidasi HR dan pendaftaran wajah selesai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kMuted, fontSize: 10)),
              ),
            ]),
          ),
        ),
      );
}
