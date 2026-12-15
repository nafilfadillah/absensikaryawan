import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';

class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});
  @override
  State<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends State<ForgotPage> {
  final _email = TextEditingController();
  bool _busy = false, _sent = false;
  String? _err;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final em = _email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(em)) {
      setState(() => _err = 'Masukkan email kantor yang valid.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppDb.forgot(em);
      if (mounted) setState(() => _sent = true);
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Bantuan HR',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: const Text('Senin–Jumat · 08:00–17:00 WIB'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'))
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Pemulihan akun',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                    color: kSoft, borderRadius: BorderRadius.circular(20)),
                child: Center(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Container(
                      width: 96,
                      height: 72,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.mail_outline_rounded,
                          color: kAccent, size: 36),
                    ),
                    Positioned(
                      right: -14,
                      bottom: -14,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: kAccent,
                            borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.vpn_key_outlined,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 22),
              const Text('Lupa kata sandi?',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              const SizedBox(height: 6),
              const Text(
                  'Tidak apa-apa. Masukkan email kantor yang terhubung dengan akun Hadirin Anda.',
                  style: TextStyle(color: kMuted, fontSize: 12)),
              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Email kantor',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                onSubmitted: (_) => _send(),
                decoration: dec('', Icons.mail_outline_rounded)
                    .copyWith(hintText: 'nama@hadirin.id'),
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
                  onPressed: _busy ? null : _send,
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
                          Text('Kirim permintaan reset',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                          SizedBox(width: 8),
                          Icon(Icons.send_outlined, size: 18),
                        ]),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                  _sent
                      ? 'Permintaan terkirim. HR akan menghubungi Anda untuk mengatur ulang kata sandi.'
                      : 'Permintaan reset akan diteruskan ke HR, yang akan membantu mengatur ulang kata sandi Anda.',
                  style: TextStyle(
                      color: _sent ? kAccent : kMuted,
                      fontSize: 11,
                      fontWeight: _sent ? FontWeight.w700 : FontWeight.w400)),
              const SizedBox(height: 14),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 16, color: kAccent),
                  label: const Text('Kembali ke login',
                      style: TextStyle(
                          color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 10),
              Box(
                padding: const EdgeInsets.all(14),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.shield_outlined, color: kText, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Jaga akun tetap aman',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      SizedBox(height: 4),
                      Text(
                          'Jangan bagikan kata sandi kepada siapa pun, termasuk pihak yang mengatasnamakan HR.',
                          style: TextStyle(color: kMuted, fontSize: 11)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _help,
                borderRadius: BorderRadius.circular(16),
                child: Box(
                  padding: const EdgeInsets.all(14),
                  child: const Row(children: [
                    Icon(Icons.headset_mic_outlined, color: kAccent),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Butuh bantuan HR?',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        Text('Senin–Jumat · 08:00–17:00 WIB',
                            style: TextStyle(color: kMuted, fontSize: 11)),
                      ]),
                    ),
                    Icon(Icons.north_east_rounded, color: kAccent, size: 18),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
}
