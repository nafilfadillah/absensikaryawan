import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import '../core/utils.dart';
import '../models/attendance_day.dart';

/// Membuat PDF rekap bulanan, menyimpannya di folder dokumen,
/// lalu mengembalikan path file-nya.
Future<String> saveMonthlyPdf({
  required Map<String, Object?> me,
  required DateTime month,
  required List<AttendanceDay> days,
  required int offDays,
}) async {
  final doc = pw.Document();
  final label = DateFormat('MMMM yyyy', 'id_ID').format(month);
  final hadir = days.where((d) => d.tin != null).length;
  final telat = days.where((d) => d.isLate).length;

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    build: (_) => [
      pw.Text('hadirin', style: const pw.TextStyle(fontSize: 11)),
      pw.SizedBox(height: 4),
      pw.Text('Riwayat Absensi - $label',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      pw.Text('${me['name']} | ${codeOf(me)} | ${deptOf(me)}'),
      pw.SizedBox(height: 14),
      pw.TableHelper.fromTextArray(
        headers: ['Tanggal', 'Tap in', 'Check out', 'Durasi', 'Status'],
        data: [
          for (final d in days)
            [
              DateFormat('EEE, dd MMM yyyy', 'id_ID').format(d.date),
              d.tin == null ? '-' : hm(d.tin!),
              d.tout == null ? '-' : hm(d.tout!),
              d.dur ?? '-',
              d.tin == null
                  ? 'Tidak lengkap'
                  : d.isLate
                      ? '${d.lateMin} menit terlambat'
                      : 'Tepat waktu',
            ]
        ],
      ),
      pw.SizedBox(height: 12),
      pw.Text('Hari hadir: $hadir | Terlambat: $telat | Hari libur: $offDays'),
      pw.Text('Semua jam dalam WIB.'),
    ],
  ));

  final dir = await getApplicationDocumentsDirectory();
  final path = p.join(
      dir.path, 'hadirin_riwayat_${DateFormat('yyyy-MM').format(month)}.pdf');
  await File(path).writeAsBytes(await doc.save());
  return path;
}