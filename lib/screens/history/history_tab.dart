import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../../data/app_db.dart';
import '../../models/attendance_day.dart';
import '../../services/file_opener.dart';
import '../../services/report_pdf.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});
  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  List<Map<String, Object?>> _rows = [];
  bool _loading = true;
  String? _err;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String _filter = 'semua';
  bool _newest = true;

  @override
  void initState() {
    super.initState();
    _load();
    dataTick.addListener(_load);
  }

  @override
  void dispose() {
    dataTick.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final id = Session.me.value?['id'] as int?;
    if (id == null) return;
    try {
      final r = await AppDb.history(employeeId: id);
      if (mounted) {
        setState(() {
          _rows = r;
          _err = null;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _err = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  void _shift(int n) =>
      setState(() => _month = DateTime(_month.year, _month.month + n));

  Future<void> _export(List<AttendanceDay> days) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await saveMonthlyPdf(
          me: Session.me.value!,
          month: _month,
          days: days,
          offDays: offDaysInMonth(_month));
      messenger.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('PDF disimpan: $path'),
        action: SnackBarAction(label: 'Buka', onPressed: () => openFile(path)),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating, content: Text('Gagal ekspor: $e')));
    }
  }

  Widget _stat(String label, String value, String sub, Color bg) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: kMuted, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(
                    color: kAccent, fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(color: kMuted, fontSize: 10)),
          ]),
        ),
      );

  Widget _fchip(String label, String value) {
    final sel = _filter == value;
    return InkWell(
      onTap: () => setState(() => _filter = value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? kAccent : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? kAccent : kBorder),
        ),
        child: Text(label,
            style: TextStyle(
                color: sel ? Colors.white : kText,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: kAccent),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final me = Session.me.value;
    if (me == null) return const SizedBox.shrink();
    final name = me['name'] as String;
    final all = AttendanceDay.fromRows(_rows, _month);
    final hadir = all.where((d) => d.tin != null).length;
    final lates = all.where((d) => d.isLate).toList();
    final now = DateTime.now();
    final canNext = _month.isBefore(DateTime(now.year, now.month));

    var shown = all.where((d) {
      switch (_filter) {
        case 'tepat':
          return d.tin != null && !d.isLate;
        case 'terlambat':
          return d.isLate;
        case 'libur':
          return d.date.weekday >= DateTime.saturday;
        default:
          return true;
      }
    }).toList();
    if (_newest) shown = shown.reversed.toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconButton(
                onPressed: () => tabIndex.value = 0,
                icon: const Icon(Icons.arrow_back_rounded)),
            const Text('Riwayat absensi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const Spacer(),
            InkWell(
              onTap: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  title: const Text('Bantuan'),
                  content: const Text(
                      'Log hanya memuat hari ketika Anda tap in. Hari libur tanpa absensi tidak ditampilkan.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Mengerti'))
                  ],
                ),
              ),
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
          const SizedBox(height: 8),
          InkWell(
            onTap: () => tabIndex.value = 2,
            child: Row(children: [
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
              const Icon(Icons.arrow_forward_rounded, color: kAccent),
            ]),
          ),
          const SizedBox(height: 14),
          Box(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const Icon(Icons.calendar_month_rounded, size: 18, color: kAccent),
                const SizedBox(width: 8),
                Text(DateFormat('MMMM yyyy', 'id_ID').format(_month),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kBorder)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    InkWell(
                        onTap: () => _shift(-1),
                        child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.chevron_left_rounded, size: 20))),
                    Container(width: 1, height: 20, color: kBorder),
                    InkWell(
                        onTap: canNext ? () => _shift(1) : null,
                        child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(Icons.chevron_right_rounded,
                                size: 20, color: canNext ? kText : kBorder))),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _stat('Hari hadir', '$hadir',
                      lates.isEmpty ? 'Tidak ada terlambat' : 'Termasuk ${lates.length} terlambat',
                      const Color(0xFFE6F3EF)),
                  const SizedBox(width: 10),
                  _stat(
                      'Terlambat',
                      '${lates.length}',
                      lates.isEmpty
                          ? '-'
                          : '${DateFormat('dd MMM', 'id_ID').format(lates.last.date)} · ${hm(lates.last.tin!)}',
                      const Color(0xFFE6F3EF)),
                  const SizedBox(width: 10),
                  _stat('Hari libur', '${offDaysInMonth(_month)}', 'Tidak termasuk log',
                      const Color(0xFFE9F0F1)),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: kSoft, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.event_note_rounded, color: kAccent),
                ),
                const SizedBox(width: 12),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$kShift WIB',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  Text('$kOffice · Shift reguler',
                      style: TextStyle(color: kMuted, fontSize: 12)),
                ]),
              ]),
              const SizedBox(height: 12),
              const Row(children: [
                Icon(Icons.circle, size: 7, color: kAccent),
                SizedBox(width: 8),
                Text('Riwayat kehadiran sesuai jadwal bertugas.',
                    style: TextStyle(color: kAccent, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 18),
          Row(children: const [
            Text('Catatan terbaru',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            Spacer(),
            Text('Semua jam dalam WIB', style: TextStyle(color: kMuted, fontSize: 11)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _fchip('Semua', 'semua'),
            _fchip('Tepat waktu', 'tepat'),
            _fchip('Terlambat', 'terlambat'),
            _fchip('Libur', 'libur'),
          ]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _action(Icons.check_circle_outline_rounded, 'Ekspor PDF', () => _export(all)),
            _action(Icons.swap_vert_rounded, _newest ? 'Terbaru' : 'Terlama',
                () => setState(() => _newest = !_newest)),
          ]),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()))
          else if (_err != null)
            Center(
                child: TextButton(
                    onPressed: _load,
                    child: Text('$_err\nCoba lagi', textAlign: TextAlign.center)))
          else if (shown.isEmpty)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                    child: Text('Tidak ada catatan untuk filter ini',
                        style: TextStyle(color: kMuted))))
          else
            for (final d in shown)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: DayCard(d)),
          const SizedBox(height: 4),
          const Row(children: [
            Icon(Icons.info_outline_rounded, size: 14, color: kMuted),
            SizedBox(width: 6),
            Expanded(
              child: Text('Hari libur tanpa absensi tidak ditampilkan di log.',
                  style: TextStyle(color: kMuted, fontSize: 11)),
            ),
          ]),
        ]),
      ),
    );
  }
}
