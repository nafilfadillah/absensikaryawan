import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import 'leave_page.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late DateTime _month;
  late DateTime _sel;
  late final DateTime _today;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _today = DateTime(n.year, n.month, n.day);
    _sel = _today;
    _month = DateTime(n.year, n.month);
  }

  bool _off(DateTime d) => d.weekday >= DateTime.saturday;
  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  void _shift(int n) => setState(() => _month = DateTime(_month.year, _month.month + n));

  Widget _tabs() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: const Color(0xFFE3ECEA), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(11)),
              child: const Center(
                  child: Text('Jadwal saya',
                      style: TextStyle(
                          color: kAccent, fontSize: 13, fontWeight: FontWeight.w800))),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const LeavePage())),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Center(
                    child: Text('Izin / cuti ↗',
                        style: TextStyle(
                            color: kMuted, fontSize: 13, fontWeight: FontWeight.w600))),
              ),
            ),
          ),
        ]),
      );

  Widget _cell(DateTime? d) {
    if (d == null) return const Expanded(child: SizedBox(height: 46));
    final sel = _same(d, _sel);
    final off = _off(d);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _sel = d),
        child: Container(
          height: 46,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: sel ? kDark : (off ? const Color(0xFFEEF2F1) : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${d.day}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: sel ? Colors.white : (off ? kMuted : kText))),
            const SizedBox(height: 3),
            Icon(Icons.circle,
                size: 4,
                color: sel ? Colors.white : (off ? const Color(0xFFB9C6C2) : kAccent)),
          ]),
        ),
      ),
    );
  }

  Widget _calendar() {
    final first = DateTime(_month.year, _month.month, 1);
    final lead = first.weekday - 1;
    final total = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((lead + total) / 7).ceil();
    const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Box(
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Row(children: [
          IconButton(
              onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(
            child: Center(
              child: Text(DateFormat('MMMM yyyy', 'id_ID').format(_month),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
          ),
          IconButton(
              onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right_rounded)),
        ]),
        Row(children: [
          for (final n in names)
            Expanded(
                child: Center(
                    child: Text(n, style: const TextStyle(color: kMuted, fontSize: 11)))),
        ]),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(children: [
            for (var c = 0; c < 7; c++)
              () {
                final day = r * 7 + c - lead + 1;
                return _cell(day < 1 || day > total
                    ? null
                    : DateTime(_month.year, _month.month, day));
              }(),
          ]),
        const SizedBox(height: 10),
        const Row(children: [
          Icon(Icons.circle, size: 7, color: kAccent),
          SizedBox(width: 6),
          Text('Bertugas', style: TextStyle(color: kMuted, fontSize: 11)),
          SizedBox(width: 14),
          Icon(Icons.circle, size: 7, color: Color(0xFFB9C6C2)),
          SizedBox(width: 6),
          Text('Libur', style: TextStyle(color: kMuted, fontSize: 11)),
          SizedBox(width: 14),
          Icon(Icons.circle, size: 7, color: kDark),
          SizedBox(width: 6),
          Text('Dipilih', style: TextStyle(color: kMuted, fontSize: 11)),
        ]),
      ]),
    );
  }

  Widget _detail() {
    final off = _off(_sel);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kDark, kDark2]),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_sel),
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
          if (_same(_sel, _today))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(20)),
              child: const Text('Hari ini',
                  style: TextStyle(color: Colors.white, fontSize: 11)),
            ),
        ]),
        const SizedBox(height: 10),
        Text(off ? 'Libur' : kShift,
            style: const TextStyle(
                color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(off ? 'Tidak bertugas' : 'Shift reguler · Bertugas',
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        if (!off) ...[
          const SizedBox(height: 14),
          const Row(children: [
            Icon(Icons.place_outlined, color: Colors.white70, size: 16),
            SizedBox(width: 6),
            Text(kOffice, style: TextStyle(color: Colors.white, fontSize: 12)),
          ]),
        ],
      ]),
    );
  }

  Widget _upcoming(DateTime d) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() {
            _sel = d;
            _month = DateTime(d.year, d.month);
          }),
          child: Box(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                    color: kSoft, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  Text('${d.day}',
                      style: const TextStyle(
                          color: kDark, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(DateFormat('MMM', 'id_ID').format(d).toUpperCase(),
                      style: const TextStyle(color: kAccent, fontSize: 9)),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(DateFormat('EEEE, dd MMMM', 'id_ID').format(d),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  const Text('08:00–17:00 WIB · Reguler',
                      style: TextStyle(color: kMuted, fontSize: 11)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: kMuted),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final d1 = nextWorkday(_today);
    final d2 = nextWorkday(d1);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal shift',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _tabs(),
            const SizedBox(height: 14),
            _calendar(),
            const SizedBox(height: 14),
            _detail(),
            const SizedBox(height: 18),
            const Text('Jadwal terdekat',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            _upcoming(d1),
            _upcoming(d2),
          ]),
        ),
      ),
    );
  }
}
