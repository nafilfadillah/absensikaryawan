import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';

class OffDayView extends StatelessWidget {
  final Map<String, Object?> me;
  final DateTime now;
  final VoidCallback onBack;
  const OffDayView(
      {super.key, required this.me, required this.now, required this.onBack});

  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  static const _amberBg = Color(0xFFFFF1DC);
  static const _amberFg = Color(0xFF9A5B13);

  void _info(BuildContext c, String title, String text) => showDialog(
        context: c,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Mengerti'))
          ],
        ),
      );

  void _schedule(BuildContext c) => showModalBottomSheet(
        context: c,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Jadwal mingguan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                for (var i = 0; i < 7; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Text(_hari[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      i < 5
                          ? Text('${kShift.replaceAll(' ', '')} WIB',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, color: kAccent))
                          : const Pill('Libur', bg: Color(0xFFFFE8C2), fg: _amberFg),
                    ]),
                  ),
              ]),
        ),
      );

  Widget _chip(IconData i, String t, VoidCallback f) => InkWell(
        onTap: f,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 18, color: kAccent),
            const SizedBox(width: 8),
            Text(t,
                style: const TextStyle(
                    color: kText, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final name = me['name'] as String;
    final nw = nextWorkday(now);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back_rounded)),
            const Text('Status bertugas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const Spacer(),
            InkWell(
              onTap: () => _info(context, 'Bantuan',
                  'Tap in dan check out hanya tersedia pada hari Anda memiliki jadwal bertugas.'),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, border: Border.all(color: kMuted)),
                child: const Icon(Icons.question_mark_rounded, size: 18, color: kMuted),
              ),
            ),
          ]),
          const SizedBox(height: 18),
          Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFFFF3DF)),
            child: Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Color(0xFFFFE8C2)),
              child: const Icon(Icons.event_busy_rounded, size: 42, color: Color(0xFFB7791F)),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Hari ini tidak bertugas',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.5)),
          const SizedBox(height: 8),
          Text(
              '${DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(now)}\nTidak ada shift yang dijadwalkan untuk Anda.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: kMuted, fontSize: 13, height: 1.5)),
          const SizedBox(height: 20),
          Box(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Av(name),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text('${codeOf(me)} · ${deptOf(me)}',
                        style: const TextStyle(color: kMuted, fontSize: 12)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              const Divider(color: kBorder, height: 1),
              const SizedBox(height: 14),
              Row(children: [
                const Text('Status jadwal', style: TextStyle(color: kMuted, fontSize: 13)),
                const Spacer(),
                const Pill('Tidak bertugas', bg: Color(0xFFFFE8C2), fg: _amberFg),
              ]),
              const SizedBox(height: 12),
              const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Alasan', style: TextStyle(color: kMuted, fontSize: 13)),
                Text('Libur mingguan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: _amberBg, borderRadius: BorderRadius.circular(16)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded, color: Color(0xFFB7791F), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Absensi tidak dapat dicatat',
                      style: TextStyle(
                          color: _amberFg, fontSize: 13, fontWeight: FontWeight.w700)),
                  SizedBox(height: 2),
                  Text(
                      'Tap in dan check out hanya tersedia saat Anda memiliki jadwal bertugas. Tidak ada catatan kehadiran yang dibuat hari ini.',
                      style: TextStyle(color: _amberFg, fontSize: 12, height: 1.4)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Box(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Icon(Icons.calendar_month_rounded, color: kAccent, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('JADWAL BERIKUTNYA',
                      style: TextStyle(
                          color: kMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .8)),
                  const SizedBox(height: 2),
                  Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(nw),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  Text('Shift reguler · ${kShift.replaceAll(' ', '')} WIB',
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: null,
              style: FilledButton.styleFrom(
                disabledBackgroundColor: const Color(0xFFDDE5E3),
                disabledForegroundColor: const Color(0xFF8FA09B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.lock_outline_rounded, size: 20),
              label: const Text('Tap in tidak tersedia',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => _info(context, 'Hubungi HR',
                  'Jika jadwal bertugas Anda tidak sesuai, hubungi bagian HR untuk penyesuaian.'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Text('Jadwal tidak sesuai? Hubungi HR',
                    style: TextStyle(
                        color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(spacing: 10, runSpacing: 10, children: [
              _chip(Icons.notifications_none_rounded, 'Kirim permintaan', () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Fitur kirim permintaan belum tersedia. Hubungi HR langsung.')));
              }),
              _chip(Icons.event_note_rounded, 'Lihat jadwal', () => _schedule(context)),
            ]),
          ),
        ]),
      ),
    );
  }
}
