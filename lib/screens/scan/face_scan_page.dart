import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';

class FaceScanPage extends StatefulWidget {
  final Map<String, Object?> me;
  final String next, pin;
  const FaceScanPage(
      {super.key, required this.me, required this.next, required this.pin});
  @override
  State<FaceScanPage> createState() => _FaceScanPageState();
}

class _FaceScanPageState extends State<FaceScanPage>
    with SingleTickerProviderStateMixin {
  CameraController? _cam;
  late final AnimationController _line = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
    ..repeat(reverse: true);
  double _p = 0;
  String _label = 'Menyiapkan kamera...';
  String _pill = 'Menyiapkan kamera';
  bool _sending = false, _cancel = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _cancel = true;
    _line.dispose();
    _cam?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (cameras.isEmpty) {
      setState(() => _label = 'Kamera tidak ditemukan');
      return;
    }
    // tolak kamera virtual (penghalang ringan; nama kamera masih bisa diubah)
    const virtual = [
      'virtual',
      'obs',
      'manycam',
      'droidcam',
      'xsplit',
      'snap camera',
      'iriun'
    ];
    final real = cameras
        .where((x) => !virtual.any((v) => x.name.toLowerCase().contains(v)))
        .toList();
    if (real.isEmpty) {
      setState(() => _label = 'Kamera virtual tidak diizinkan');
      return;
    }
    try {
      final d = real.firstWhere(
          (x) => x.lensDirection == CameraLensDirection.front,
          orElse: () => real.first);
      final c =
          CameraController(d, ResolutionPreset.medium, enableAudio: false);
      await c.initialize();
      if (!mounted || _cancel) {
        await c.dispose();
        return;
      }
      setState(() {
        _cam = c;
        _label = 'Tahan posisi sejenak...';
        _pill = 'Kamera siap';
      });
    } catch (_) {
      if (mounted) setState(() => _label = 'Kamera gagal dibuka');
      return;
    }
    try {
      var res = await AppDb.liveStart(widget.me['id'] as int, widget.pin);
      final session = res['session'] as String;
      while (mounted && !_cancel) {
        final total = res['total'] as int;
        final step = res['step'] as int;
        final (label, pill) = _text(res['action'] as String);
        setState(() {
          _sending = false;
          _label = label;
          _pill = '$step/$total  $pill';
          _p = (step - 1) / total;
        });
        // beri waktu membaca perintah dan bersiap, lalu ambil beberapa foto
        final sw = Stopwatch()..start();
        await Future.delayed(const Duration(milliseconds: 1500));
        final frames = <List<int>>[];
        for (var i = 0; i < 4; i++) {
          if (!mounted || _cancel) return;
          final shot = await _cam!.takePicture();
          frames.add(await shot.readAsBytes());
          await Future.delayed(const Duration(milliseconds: 100));
        }
        debugPrint('[waktu] foto selesai: ${sw.elapsedMilliseconds} ms');
        if (!mounted || _cancel) return;
        setState(() {
          _sending = true;
          _label = 'Memeriksa...';
          _p = (step - .5) / total;
        });
        res = await AppDb.liveStep(session, frames);
        debugPrint(
            '[waktu] kirim+proses selesai: ${sw.elapsedMilliseconds} ms');
        if (!mounted) return;
        if (res['done'] == true) {
          setState(() {
            _p = 1;
            _label = 'Selesai';
          });
          await Future.delayed(const Duration(milliseconds: 400));
          if (mounted) Navigator.of(context).pop(res);
          return;
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context)
            .pop({'error': e.toString().replaceFirst('Exception: ', '')});
      }
    }
  }

  (String, String) _text(String action) => switch (action) {
        'kiri' => ('Toleh ke kiri layar, lalu tahan', 'Toleh kiri'),
        'kanan' => ('Toleh ke kanan layar, lalu tahan', 'Toleh kanan'),
        'mulut' => ('Buka mulut lebar, lalu tahan', 'Buka mulut'),
        'pejam' => ('Pejamkan mata sampai tulisan berganti', 'Pejamkan mata'),
        _ => ('Tatap lurus ke kamera', 'Tatap lurus'),
      };

  void _doCancel() {
    _cancel = true;
    Navigator.of(context).pop();
  }

  void _help() => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Bantuan'),
          content: const Text(
              'Pastikan wajah terlihat jelas dan pencahayaan cukup. Ikuti perintah di layar satu per satu (urutannya acak setiap absen) dan tahan posisinya. Wajah harus tetap terlihat saat menoleh.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'))
          ],
        ),
      );

  Widget _tag(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(20)),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final masuk = widget.next == 'masuk';
    final ready = _cam?.value.isInitialized == true;
    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        IconButton(
                            onPressed: _sending ? null : _doCancel,
                            icon: const Icon(Icons.arrow_back_rounded)),
                        const Text('Pindai wajah',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        InkWell(
                          onTap: _help,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: kMuted)),
                            child: const Icon(Icons.question_mark_rounded,
                                size: 18, color: kMuted),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: kSoft,
                            borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          Icon(
                              masuk
                                  ? Icons.login_rounded
                                  : Icons.logout_rounded,
                              color: kDark),
                          const SizedBox(width: 12),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    masuk
                                        ? 'Mencatat tap in'
                                        : 'Mencatat check out',
                                    style: const TextStyle(
                                        color: kDark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800)),
                                StreamBuilder(
                                  stream: Stream.periodic(
                                      const Duration(seconds: 1)),
                                  builder: (_, __) => Text(
                                    '${DateFormat('EEEE, dd MMMM yyyy · HH:mm:ss', 'id_ID').format(DateTime.now())} WIB',
                                    style: const TextStyle(
                                        color: kAccent, fontSize: 12),
                                  ),
                                ),
                              ]),
                        ]),
                      ),
                      const SizedBox(height: 18),
                      const Text('Arahkan wajah ke bingkai',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.5)),
                      const SizedBox(height: 6),
                      const Text(
                          'Ikuti perintah di layar, lalu tahan posisinya.',
                          style: TextStyle(color: kMuted, fontSize: 13)),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: 1.08,
                          child: Stack(fit: StackFit.expand, children: [
                            if (ready)
                              FittedBox(
                                fit: BoxFit.cover,
                                clipBehavior: Clip.hardEdge,
                                child: SizedBox(
                                    width: _cam!.value.aspectRatio * 1000,
                                    height: 1000,
                                    child: CameraPreview(_cam!)),
                              )
                            else
                              Container(
                                color: const Color(0xFF1B2B28),
                                child: Center(
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.videocam_off_rounded,
                                            color: Colors.white54, size: 44),
                                        const SizedBox(height: 8),
                                        Text(_label,
                                            style: const TextStyle(
                                                color: Colors.white54)),
                                      ]),
                                ),
                              ),
                            if (ready)
                              AnimatedBuilder(
                                  animation: _line,
                                  builder: (_, __) => CustomPaint(
                                      painter: _ScanPainter(_line.value))),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: _tag(Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: ready
                                              ? const Color(0xFF4ADE9B)
                                              : Colors.redAccent),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(ready ? 'KAMERA AKTIF' : 'KAMERA MATI',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: .6)),
                                  ])),
                            ),
                            if (ready)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 14,
                                child: Center(
                                  child: _tag(Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                            Icons.filter_center_focus_rounded,
                                            color: Colors.white,
                                            size: 16),
                                        const SizedBox(width: 6),
                                        Text(_pill,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                      ])),
                                ),
                              ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(children: [
                        Text(_label,
                            style: const TextStyle(
                                color: kAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text('${(_p * 100).round()}%',
                            style:
                                const TextStyle(color: kMuted, fontSize: 13)),
                      ]),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                            value: _p,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE3E9E7),
                            color: kAccent),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                          'Mencocokkan identitas, memastikan Anda hadir langsung, dan memeriksa jadwal bertugas.',
                          style: TextStyle(color: kMuted, fontSize: 12)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton(
                          onPressed: _sending ? null : _doCancel,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: kAccent,
                            side: const BorderSide(color: kBorder),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Batalkan pemindaian',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ]),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.lock_outline_rounded, size: 14, color: kMuted),
                SizedBox(width: 6),
                Text('Data kehadiran Anda tersimpan dengan aman',
                    style: TextStyle(color: kMuted, fontSize: 11)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double t;
  _ScanPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    const mint = Color(0xFF8CF0CC);
    final f = Rect.fromLTRB(size.width * .18, size.height * .14,
        size.width * .83, size.height * .82);
    final br = Paint()
      ..color = mint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    void bracket(Offset o, double sx, double sy) {
      const len = 30.0, r = 12.0;
      canvas.drawPath(
          Path()
            ..moveTo(o.dx, o.dy + sy * len)
            ..lineTo(o.dx, o.dy + sy * r)
            ..quadraticBezierTo(o.dx, o.dy, o.dx + sx * r, o.dy)
            ..lineTo(o.dx + sx * len, o.dy),
          br);
    }

    bracket(f.topLeft, 1, 1);
    bracket(f.topRight, -1, 1);
    bracket(f.bottomLeft, 1, -1);
    bracket(f.bottomRight, -1, -1);

    final oval = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(size.width * .51, size.height * .5),
          width: size.width * .47,
          height: size.height * .74));
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final m in oval.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), dash);
        d += 9;
      }
    }

    final y = f.top + f.height * t;
    final line = Paint()
      ..strokeWidth = 2.5
      ..shader = LinearGradient(colors: [
        mint.withValues(alpha: 0),
        mint,
        mint.withValues(alpha: 0)
      ]).createShader(Rect.fromLTRB(f.left, y, f.right, y + 1));
    canvas.drawLine(Offset(f.left, y), Offset(f.right, y), line);
  }

  @override
  bool shouldRepaint(covariant _ScanPainter old) => old.t != t;
}
