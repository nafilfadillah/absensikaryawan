import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';

class EnrollPage extends StatefulWidget {
  const EnrollPage({super.key});
  @override
  State<EnrollPage> createState() => _EnrollPageState();
}

class _EnrollPageState extends State<EnrollPage> {
  int _step = 0; // 0 persiapan, 1 rekam, 2 verifikasi
  bool _agree = false, _busy = false;
  String? _err;
  CameraController? _cam;
  Uint8List? _bytes;
  final List<Uint8List> _shots = [];
  String? _progress;
  static const int _shotCount = 5;

  @override
  void dispose() {
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!_agree) {
      setState(() =>
          _err = 'Setujui Kebijakan Privasi Biometrik untuk melanjutkan.');
      return;
    }
    if (cameras.isEmpty)
      await initCameras(); // coba lagi, izin mungkin baru diberikan
    if (cameras.isEmpty) {
      setState(() => _err = 'Kamera tidak ditemukan. ${cameraError ?? ''}');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final d = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first);
      final c =
          CameraController(d, ResolutionPreset.medium, enableAudio: false);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _cam = c;
        _step = 1;
      });
    } catch (_) {
      if (mounted)
        setState(() => _err = 'Kamera tidak bisa dibuka. Periksa izin kamera.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _capture() async {
    final c = _cam;
    if (c == null) return;
    setState(() {
      _busy = true;
      _err = null;
      _shots.clear();
    });
    try {
      for (var i = 1; i <= _shotCount; i++) {
        if (!mounted) return;
        setState(() => _progress =
            'Foto $i dari $_shotCount · tetap tatap kamera, boleh sedikit menoleh');
        final f = await c.takePicture();
        _shots.add(await f.readAsBytes());
        await Future.delayed(const Duration(milliseconds: 600));
      }
      if (mounted) {
        setState(() {
          _bytes = _shots.last;
          _step = 2;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _err = 'Gagal mengambil foto. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _save() async {
    final me = Session.me.value;
    if (me == null || _shots.isEmpty) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppDb.enroll(me['id'] as int, _shots);
      await Session.set({...me, 'face_enrolled': true});
    } catch (e) {
      if (mounted) {
        setState(() {
          _err = e.toString().replaceFirst('Exception: ', '');
          _busy = false;
        });
      }
    }
  }

  Widget _tip(IconData icon, String title, String sub) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: kAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 13)),
              Text(sub, style: const TextStyle(color: kMuted, fontSize: 11)),
            ]),
          ),
        ]),
      );

  Widget _bar(String label, int i) {
    final on = _step >= i;
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            height: 3,
            margin: const EdgeInsets.only(right: 4),
            color: on ? kAccent : kBorder),
        const SizedBox(height: 6),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                fontWeight: _step == i ? FontWeight.w800 : FontWeight.w500,
                color: on ? kAccent : kMuted)),
      ]),
    );
  }

  Widget _hero() {
    Widget inner;
    if (_step == 1 && _cam != null) {
      inner = Center(
          child: AspectRatio(
              aspectRatio: _cam!.value.aspectRatio,
              child: CameraPreview(_cam!)));
    } else if (_step == 2 && _bytes != null) {
      inner = Image.memory(_bytes!, fit: BoxFit.cover, width: double.infinity);
    } else {
      inner = const Center(
          child: Icon(Icons.center_focus_strong_outlined,
              color: Colors.white, size: 96));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 260,
        width: double.infinity,
        color: kDark,
        child: Stack(fit: StackFit.expand, children: [
          inner,
          if (_step == 0)
            const Positioned(
              bottom: 12,
              left: 16,
              child: Row(children: [
                Icon(Icons.videocam_off_outlined,
                    color: Colors.white70, size: 14),
                SizedBox(width: 6),
                Text('Panduan pendaftaran · kamera belum aktif',
                    style: TextStyle(color: Colors.white70, fontSize: 10)),
              ]),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = _step == 0
        ? 'Mulai pendaftaran'
        : _step == 1
            ? 'Ambil 5 foto'
            : 'Simpan wajah';
    final action = _step == 0 ? _start : (_step == 1 ? _capture : _save);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Pill('Akun terverifikasi HR', bg: kGreenBg, fg: kGreenFg),
              const SizedBox(width: 10),
              const Text('Langkah 3 dari 3',
                  style: TextStyle(color: kMuted, fontSize: 12)),
              const Spacer(),
              TextButton(
                  onPressed: () => Session.set(null),
                  child: const Text('Keluar', style: TextStyle(fontSize: 12))),
            ]),
            const SizedBox(height: 12),
            const Text('Kenalkan wajah Anda',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5)),
            const SizedBox(height: 6),
            const Text(
                'Daftarkan wajah satu kali untuk mengaktifkan absensi. Ini bukan pemindaian tap in harian.',
                style: TextStyle(color: kMuted, fontSize: 12)),
            const SizedBox(height: 16),
            _hero(),
            const SizedBox(height: 14),
            Row(children: [
              _bar('Persiapan', 0),
              _bar('Rekam wajah', 1),
              _bar('Verifikasi', 2)
            ]),
            const SizedBox(height: 14),
            Box(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(children: [
                _tip(
                    Icons.center_focus_weak_rounded,
                    'Posisikan wajah di tengah',
                    'Tatap kamera dan ikuti arahan di layar.'),
                _tip(Icons.wb_sunny_outlined, 'Cari cahaya yang cukup',
                    'Hindari cahaya kuat dari belakang.'),
                _tip(
                    Icons.sentiment_satisfied_alt_outlined,
                    'Pastikan wajah terlihat',
                    'Lepas masker dan kacamata gelap.'),
              ]),
            ),
            if (_step == 0) ...[
              const SizedBox(height: 12),
              const Row(children: [
                Icon(Icons.photo_camera_outlined, size: 18),
                SizedBox(width: 10),
                Text('Akses kamera diperlukan',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ]),
              const Padding(
                padding: EdgeInsets.only(left: 28, top: 2),
                child: Text('Pilih "Izinkan" saat diminta perangkat.',
                    style: TextStyle(color: kMuted, fontSize: 11)),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _agree = !_agree),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                              'Saya menyetujui penggunaan data wajah untuk verifikasi identitas dan absensi karyawan sesuai Kebijakan Privasi Biometrik.',
                              style: TextStyle(color: kMuted, fontSize: 11)),
                        ),
                      ),
                    ]),
              ),
            ],
            if (_progress != null) ...[
              const SizedBox(height: 10),
              Text(_progress!,
                  style: const TextStyle(color: kMuted, fontSize: 12)),
            ],
            if (_err != null) ...[
              const SizedBox(height: 10),
              Text(_err!,
                  style:
                      const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _busy ? null : action,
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
                    : Text(label,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
            if (_step == 2)
              Center(
                child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                              _bytes = null;
                              _shots.clear();
                              _step = 1;
                            }),
                    child: const Text('Ulangi foto')),
              ),
          ]),
        ),
      ),
    );
  }
}
