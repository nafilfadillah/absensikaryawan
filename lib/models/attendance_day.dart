import 'package:intl/intl.dart';
import '../core/constants.dart';
import '../core/utils.dart';

/// Rekap kehadiran satu hari: tap in pertama dan check out terakhir.
class AttendanceDay {
  final DateTime date;
  DateTime? tin, tout;
  AttendanceDay(this.date);

  int get _tinMin => tin == null ? 0 : tin!.hour * 60 + tin!.minute;
  bool get isLate => tin != null && _tinMin > kShiftStartMin;
  int get lateMin => isLate ? _tinMin - kShiftStartMin : 0;

  /// Durasi kerja, mis. "9 jam 04 menit"; null bila belum check out.
  String? get dur {
    if (tin == null || tout == null || !tout!.isAfter(tin!)) return null;
    final d = tout!.difference(tin!);
    return '${d.inHours} jam ${two(d.inMinutes % 60)} menit';
  }

  /// Mengelompokkan catatan absensi (`timestamp`, `type`) per hari pada [month].
  static List<AttendanceDay> fromRows(
      List<Map<String, Object?>> rows, DateTime month) {
    final byDay = <String, AttendanceDay>{};
    final sorted = [...rows]..sort((a, b) =>
        (a['timestamp'] as String).compareTo(b['timestamp'] as String));
    for (final r in sorted) {
      final t = DateTime.parse(r['timestamp'] as String);
      if (t.year != month.year || t.month != month.month) continue;
      final d = byDay.putIfAbsent(DateFormat('yyyy-MM-dd').format(t),
          () => AttendanceDay(DateTime(t.year, t.month, t.day)));
      if (r['type'] == 'masuk') {
        d.tin ??= t;
      } else {
        d.tout = t;
      }
    }
    return byDay.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  }
}