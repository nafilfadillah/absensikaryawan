import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/utils.dart';
import '../models/attendance_day.dart';
import 'pill.dart';

/// Kartu rekap satu hari pada layar Riwayat.
class DayCard extends StatelessWidget {
  final AttendanceDay day;
  const DayCard(this.day, {super.key});

  Widget _tm(String label, DateTime? t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
        const SizedBox(width: 28),
        Text(t == null ? '--:--' : hm(t),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ]);

  @override
  Widget build(BuildContext context) {
    final d = day;
    final n = DateTime.now();
    final isToday =
        d.date.year == n.year && d.date.month == n.month && d.date.day == n.day;
    final Widget pill = d.tin == null
        ? const Pill('Tidak lengkap', bg: kAmberBg, fg: kAmberFg)
        : d.isLate
            ? const Pill('Terlambat', bg: kAmberBg, fg: kAmberFg)
            : const Pill('Tepat waktu', bg: kGreenBg, fg: kGreenFg);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isToday ? kAccent : kBorder, width: isToday ? 1.4 : 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(d.date),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          pill,
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_tm('Tap in', d.tin), _tm('Check out', d.tout)]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Durasi tercatat ${d.dur ?? '-'}',
              style: const TextStyle(color: kMuted, fontSize: 11)),
          Text(d.isLate ? '${d.lateMin} menit terlambat' : 'Shift reguler',
              style: TextStyle(
                  color: d.isLate ? kAmberFg : kAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}