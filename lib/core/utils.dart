// Fungsi bantu murni (format waktu, inisial, kode karyawan, dll).

String two(int n) => n.toString().padLeft(2, '0');
String hm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';
DateTime? toLocal(String? s) => s == null ? null : DateTime.parse(s).toLocal();
String typeLabel(String t) => t == 'masuk' ? 'Tap in' : 'Check out';
String initials(String n) {
  final s = n
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();
  return s.isEmpty ? '?' : s;
}

String codeOf(Map<String, Object?> e) {
  final c = e['code'] as String?;
  return (c != null && c.isNotEmpty)
      ? c
      : 'EMP-${(e['id'] as int).toString().padLeft(4, '0')}';
}

String deptOf(Map<String, Object?> e) {
  final d = e['dept'] as String?;
  return (d != null && d.isNotEmpty) ? d : 'Umum';
}

/// Jumlah hari libur (Sabtu/Minggu) pada [month].
/// Untuk bulan berjalan dihitung sampai hari ini.
int offDaysInMonth(DateTime month) {
  final now = DateTime.now();
  final last = DateTime(month.year, month.month + 1, 0).day;
  final end =
      (month.year == now.year && month.month == now.month) ? now.day : last;
  var n = 0;
  for (var d = 1; d <= end; d++) {
    if (DateTime(month.year, month.month, d).weekday >= DateTime.saturday) n++;
  }
  return n;
}