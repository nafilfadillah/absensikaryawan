import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../../data/app_db.dart';

class ResultPage extends StatefulWidget {
  final Map<String, Object?> me;
  final Map<String, dynamic> res;
  const ResultPage({super.key, required this.me, required this.res});
  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  String? _dur;
  DateTime? _tin;

  @override
  void initState() {
    super.initState();
    if (widget.res['type'] == 'pulang') _loadDur();
  }

  Future<void> _loadDur() async {
    try {
      final t = await AppDb.today(widget.me['id'] as int);
      final tin = toLocal(t['tap_in'] as String?);
      final out = toLocal(widget.res['ts'] as String?);
      if (tin != null && out != null && out.isAfter(tin)) {
        final d = out.difference(tin);
        if (mounted) {
          setState(() {
            _tin = tin;
            _dur = '${d.inHours} jam ${two(d.inMinutes % 60)} menit';
          });
        }
      }
    } catch (_) {}
  }

  void _help() => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Bantuan'),
          content: const Text(
              'Absensi Anda sudah tersimpan di server. Jika jam atau status tidak sesuai, hubungi admin.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Mengerti'))
          ],
        ),
      );

  Widget _row(String l, String r) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: const TextStyle(color: kMuted, fontSize: 13)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(r,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          ),
        ],
      );

  Widget _timeCol(IconData icon, String label, String time) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: kAccent),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          Text(time,
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w500, color: kText)),
        ],
      );

  Widget _checkoutView(DateTime ts, String name) {
    final tin = _tin;
    final tinTxt = tin == null ? '--:--' : hm(tin);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(children: [
                Row(children: [
                  IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded)),
                  const Text('Check out',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  InkWell(
                    onTap: _help,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, border: Border.all(color: kMuted)),
                      child: const Icon(Icons.question_mark_rounded,
                          size: 18, color: kMuted),
                    ),
                  ),
                ]),
                const SizedBox(height: 18),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .6, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 92,
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: kSoft.withValues(alpha: .6)),
                    child: Container(
                      width: 66,
                      height: 66,
                      decoration:
                          const BoxDecoration(shape: BoxShape.circle, color: kSoft),
                      child: const Icon(Icons.check_circle_outline_rounded,
                          color: kAccent, size: 34),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Check out berhasil!',
                    style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.5)),
                const SizedBox(height: 8),
                const Text(
                    'Terima kasih atas kerja keras Anda hari ini.\nSampai jumpa di shift berikutnya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kMuted, fontSize: 13, height: 1.5)),
                const SizedBox(height: 20),
                Box(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Ringkasan kehadiran',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                              '${DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(ts)} · $kOffice',
                              style: const TextStyle(color: kMuted, fontSize: 12)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      const Pill('Selesai bertugas',
                          bg: Color(0xFFDDF1E8), fg: Color(0xFF1F7A56)),
                    ]),
                    const SizedBox(height: 16),
                    IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Expanded(child: _timeCol(Icons.login_rounded, 'Tap in · WIB', tinTxt)),
                        Container(width: 1, color: kBorder),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: _timeCol(Icons.logout_rounded, 'Check out · WIB', hm(ts)),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFDDEFEA),
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        const Text('Durasi tercatat',
                            style: TextStyle(
                                color: kAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(_dur ?? '-- jam -- menit',
                            style: const TextStyle(
                                color: kAccent, fontSize: 28, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                            tin == null
                                ? 'Menghitung durasi kerja...'
                                : 'Selisih waktu antara tap in ${hm(tin)} dan check out ${hm(ts)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: kAccent, fontSize: 11)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      Av(name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                          Text('${codeOf(widget.me)} · ${deptOf(widget.me)}',
                              style: const TextStyle(color: kMuted, fontSize: 12)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    const Divider(color: kBorder, height: 1),
                    const SizedBox(height: 14),
                    _row('Shift reguler', '${kShift.replaceAll(' ', '')} WIB'),
                    const SizedBox(height: 10),
                    _row('Lokasi', kOffice),
                    const SizedBox(height: 10),
                    _row('Metode', 'PIN + foto'),
                  ]),
                ),
                const SizedBox(height: 14),
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.cloud_done_outlined, size: 14, color: kAccent),
                  SizedBox(width: 6),
                  Text('Tap in dan check out tersimpan di riwayat.',
                      style: TextStyle(color: kMuted, fontSize: 12)),
                ]),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      tabIndex.value = 1;
                      dataTick.value++;
                    },
                    style: FilledButton.styleFrom(
                        backgroundColor: kAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    icon: const Icon(Icons.manage_history_rounded, size: 20),
                    label: const Text('Lihat riwayat absensi',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: NavBar(
          selected: 1,
          onTap: (k) {
            Navigator.of(context).pop();
            tabIndex.value = k;
            dataTick.value++;
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final masuk = widget.res['type'] == 'masuk';
    final ts = toLocal(widget.res['ts'] as String?) ?? DateTime.now();
    final name = widget.me['name'] as String;
    final first = name.split(' ').first;
    final isLate = masuk && ts.hour * 60 + ts.minute > kShiftStartMin;
    final pillText = !masuk ? 'Selesai' : (isLate ? 'Terlambat' : 'Tepat waktu');
    final pillBg = isLate ? const Color(0xFFFFF4DC) : const Color(0xFFDDF1E8);
    final pillFg = isLate ? kAmber : const Color(0xFF1F7A56);
    if (!masuk) return _checkoutView(ts, name);

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(children: [
                Row(children: [
                  IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded)),
                  const Text('Hasil absensi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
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
                const SizedBox(height: 22),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: .6, end: 1),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 104,
                    height: 104,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: kSoft.withValues(alpha: .55)),
                    child: Container(
                      width: 82,
                      height: 82,
                      alignment: Alignment.center,
                      decoration:
                          const BoxDecoration(shape: BoxShape.circle, color: kSoft),
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Color(0xFF1F7A56)),
                        child: const Icon(Icons.check_rounded,
                            color: Colors.white, size: 34),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(masuk ? 'Tap in berhasil!' : 'Check out berhasil!',
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
                const SizedBox(height: 8),
                Text(
                    masuk
                        ? 'Kehadiran Anda telah tercatat.\nSelamat bekerja, $first.'
                        : 'Kepulangan Anda telah tercatat.\nTerima kasih untuk hari ini, $first.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kMuted, fontSize: 13, height: 1.5)),
                const SizedBox(height: 20),
                Box(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Text(DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(ts),
                          style: const TextStyle(color: kMuted, fontSize: 12)),
                      const Spacer(),
                      Pill(pillText, bg: pillBg, fg: pillFg),
                    ]),
                    const SizedBox(height: 16),
                    Text(masuk ? 'Jam tap in · WIB' : 'Jam check out · WIB',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kMuted, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(hm(ts),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: kAccent,
                            fontSize: 58,
                            fontWeight: FontWeight.w400,
                            height: 1.15,
                            letterSpacing: -1)),
                    const SizedBox(height: 14),
                    const Divider(color: kBorder, height: 1),
                    const SizedBox(height: 14),
                    Row(children: [
                      Av(name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                          Text('${codeOf(widget.me)} · ${deptOf(widget.me)}',
                              style: const TextStyle(color: kMuted, fontSize: 12)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    const Divider(color: kBorder, height: 1),
                    const SizedBox(height: 14),
                    _row('Jadwal shift', '${kShift.replaceAll(' ', '')} WIB'),
                    const SizedBox(height: 10),
                    _row('Validasi karyawan', 'Bertugas · PIN cocok'),
                  ]),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: kSoft, borderRadius: BorderRadius.circular(16)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(masuk ? Icons.schedule_rounded : Icons.check_circle_outline_rounded,
                        color: kAccent, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(masuk ? 'Anda sedang bertugas' : 'Hari kerja selesai',
                            style: const TextStyle(
                                color: kAccent, fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                            masuk
                                ? 'Jangan lupa check out setelah pekerjaan selesai agar durasi kerja tercatat lengkap.'
                                : (_dur != null
                                    ? 'Durasi kerja hari ini $_dur. Sampai jumpa besok!'
                                    : 'Terima kasih atas kerja Anda hari ini. Sampai jumpa besok!'),
                            style: const TextStyle(
                                color: Color(0xFF2F6F63), fontSize: 12, height: 1.4)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                        backgroundColor: kAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                    label: const Text('Kembali ke beranda',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.lock_outline_rounded, size: 14, color: kMuted),
              SizedBox(width: 6),
              Text('Data kehadiran Anda tersimpan dengan aman',
                  style: TextStyle(color: kMuted, fontSize: 11)),
            ]),
          ),
        ]),
      ),
    );
  }
}
