import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../../data/app_db.dart';
import '../result/result_page.dart';
import '../scan/face_scan_page.dart';
import 'off_day_view.dart';
import '../notifications/notifications_page.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final Timer _t;
  DateTime _now = DateTime.now();
  bool _peek = false;
  Map<String, dynamic>? _today;
  List<Map<String, Object?>> _notif = [];
  String? _err;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 5),
        (_) => setState(() => _now = DateTime.now()));
    _load();
    dataTick.addListener(_load);
  }

  @override
  void dispose() {
    _t.cancel();
    dataTick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final me = Session.me.value;
    if (me == null) return;
    try {
      final id = me['id'] as int;
      final r = await Future.wait(
          [AppDb.today(id), AppDb.history(employeeId: id)]);
      if (!mounted) return;
      setState(() {
        _today = r[0] as Map<String, dynamic>;
        _notif = (r[1] as List<Map<String, Object?>>).take(3).toList();
        _err = null;
        _loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _err = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  Future<void> _scan(String next) async {
    final me = Session.me.value!;
    final pin = await askPin(context, next);
    if (pin == null || pin.isEmpty || !mounted) return;
    final res = await Navigator.of(context).push<Map<String, dynamic>>(
        MaterialPageRoute(
            builder: (_) => FaceScanPage(me: me, next: next, pin: pin)));
    if (res != null && mounted && res['error'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(res['error'] as String)));
      return;
    }
    if (res != null && mounted) {
      dataTick.value++;
      await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ResultPage(me: me, res: res)));
    }
  }

  void _showNotif() => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notifikasi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                if (_notif.isEmpty)
                  const Text('Belum ada notifikasi',
                      style: TextStyle(color: kMuted)),
                for (final r in _notif)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check_circle_outline_rounded,
                        color: kAccent),
                    title: Text('${typeLabel(r['type'] as String)} tercatat'),
                    subtitle: Text(DateFormat('dd MMM yyyy, HH:mm', 'id_ID')
                        .format(DateTime.parse(r['timestamp'] as String))),
                  ),
              ]),
        ),
      );

  Widget _mini(String label, String value, String sub) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: const Color(0xFFF1F5F4),
              borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, color: kText)),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(color: kMuted, fontSize: 11)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final me = Session.me.value;
    if (me == null) return const SizedBox.shrink();
    final name = me['name'] as String;
    final tin = toLocal(_today?['tap_in'] as String?);
    final tout = toLocal(_today?['check_out'] as String?);
    final last = _today?['last_type'] as String?;
    final next = last == 'masuk' ? 'pulang' : 'masuk';
    final count = (_today?['count'] ?? 0) as int;
    final off = isOffDay(_now);
    if (off && !_peek) {
      return OffDayView(
          me: me, now: _now, onBack: () => setState(() => _peek = true));
    }

    final h = _now.hour;
    final greet = h < 11
        ? 'Selamat pagi'
        : h < 15
            ? 'Selamat siang'
            : h < 18
                ? 'Selamat sore'
                : 'Selamat malam';
    final title = tin == null
        ? 'Siap memulai hari?'
        : last == 'masuk'
            ? 'Semangat bekerja!'
            : 'Terima kasih hari ini!';
    final pill = tin == null
        ? 'Belum tap in'
        : last == 'masuk'
            ? 'Sudah tap in · ${hm(tin)}'
            : 'Sudah check out';
    final tinSub = tin == null
        ? 'Belum tap in'
        : (tin.hour * 60 + tin.minute <= kShiftStartMin
            ? 'Tepat waktu'
            : 'Terlambat');
    var dur = '-- jam -- menit';
    var durSub = 'Tersedia setelah check out';
    if (tin != null && tout != null && tout.isAfter(tin)) {
      final d = tout.difference(tin);
      dur = '${d.inHours} jam ${two(d.inMinutes % 60)} menit';
      durSub = 'Selesai hari ini';
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Brand(),
            const Spacer(),
            InkWell(
               onTap: () => Navigator.of(context).push(
               MaterialPageRoute(builder: (_) => const NotificationsPage())),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kBorder)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.notifications_none_rounded,
                      size: 22, color: kText),
                  if (_notif.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Text('${_notif.length}',
                        style: const TextStyle(
                            color: kAccent,
                            fontWeight: FontWeight.w800,
                            fontSize: 13)),
                  ],
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 22),
          Text('$greet, ${name.split(' ').first}',
              style: const TextStyle(color: kMuted, fontSize: 14)),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: kText,
                  letterSpacing: -.5)),
          const SizedBox(height: 18),
          if (_err != null) ...[
            Box(
              color: const Color(0xFFFDECEC),
              border: const Color(0xFFF5C2C2),
              child: Row(children: [
                Expanded(
                    child: Text(_err!,
                        style: const TextStyle(color: Color(0xFFB42318)))),
                TextButton(onPressed: _load, child: const Text('Coba lagi')),
              ]),
            ),
            const SizedBox(height: 14),
          ],
          // kartu waktu
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kDark, kDark2]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_now),
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
                const Spacer(),
                const Text('WIB',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 14),
              Text(hm(_now),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      letterSpacing: -2)),
              const SizedBox(height: 18),
              Row(children: [
                const Icon(Icons.check_circle_outline_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(off ? 'Tidak bertugas hari ini' : 'Bertugas hari ini',
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(off ? 'Tidak bertugas' : pill,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          // jadwal
          Box(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('Jadwal hari ini',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const Spacer(),
                off
                    ? const Pill('Libur', bg: Color(0xFFFFE8C2), fg: Color(0xFF9A5B13))
                    : const Pill('Shift reguler'),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: kSoft, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.schedule_rounded, color: kAccent),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(kShift,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('$kOffice · WIB',
                      style: TextStyle(color: kMuted, fontSize: 12)),
                ]),
              ]),
              const SizedBox(height: 14),
              const Row(children: [
                Icon(Icons.circle, size: 7, color: kAccent),
                SizedBox(width: 8),
                Text('Tap in tersedia mulai $kTapInFrom WIB.',
                    style: TextStyle(color: kAccent, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          // karyawan
          Row(children: [
            Av(name),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                Text('${codeOf(me)} · ${deptOf(me)}',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
              ]),
            ),
            const Icon(Icons.check_circle_outline_rounded, color: kAccent),
          ]),
          const SizedBox(height: 10),
          Center(
            child: Text(
                next == 'masuk'
                    ? (off ? 'Absensi hanya tersedia saat Anda bertugas.' : 'Pindai wajah untuk mencatat jam masuk hari ini.')
                    : 'Pindai wajah untuk mencatat jam pulang hari ini.',
                style: const TextStyle(color: kMuted, fontSize: 12)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: (_loading || off) ? null : () => _scan(next),
              style: FilledButton.styleFrom(
                  backgroundColor: kDark,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16))),
              icon: Icon(off ? Icons.lock_outline_rounded : Icons.face_unlock_rounded, size: 22),
              label: Text(
                  off ? 'Tap in tidak tersedia' : (next == 'masuk' ? 'Tap in dengan wajah' : 'Check out dengan wajah'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 14),
          if (off)
            Center(
              child: TextButton(
                  onPressed: () => setState(() => _peek = false),
                  child: const Text('Lihat status bertugas')),
            ),
          // ringkasan
          Box(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Text('Ringkasan hari ini',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(count == 0 ? 'Belum ada catatan' : '$count catatan',
                    style: const TextStyle(
                        color: kAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _mini('Tap in', tin == null ? '--:--' : hm(tin), tinSub),
                const SizedBox(width: 12),
                _mini('Check out', tout == null ? '--:--' : hm(tout),
                    tout == null ? 'Belum check out' : 'Tercatat'),
              ]),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: kSoft, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Durasi tercatat',
                      style: TextStyle(
                          color: kAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(dur,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800, color: kDark)),
                  const SizedBox(height: 2),
                  Text(durSub, style: const TextStyle(color: kAccent, fontSize: 11)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () {
              tabIndex.value = 1;
              dataTick.value++;
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Text('Lihat riwayat absensi',
                    style: TextStyle(
                        color: kAccent, fontSize: 14, fontWeight: FontWeight.w700)),
                Spacer(),
                Icon(Icons.arrow_forward_rounded, color: kAccent, size: 20),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
