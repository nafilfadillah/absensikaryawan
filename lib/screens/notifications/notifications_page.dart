import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../models/attendance_day.dart';
import '../../widgets/widgets.dart';
import '../schedule/schedule_page.dart';

/// Dialog ringkas soal data biometrik (dipakai juga oleh layar Profil).
void showBiometricInfo(BuildContext context) => showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Privasi data biometrik',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'Foto wajah dan foto absensi Anda disimpan di server perusahaan untuk verifikasi identitas dan bukti kehadiran.\n\nHubungi HR untuk pertanyaan atau permintaan penghapusan data.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'))
        ],
      ),
    );

class _N {
  final String id, cat, title, body;
  final IconData icon;
  final DateTime? when; // null = masuk "Sebelumnya"
  final String? meta, action;
  final VoidCallback? onTap;
  const _N(
      {required this.id,
      required this.cat,
      required this.title,
      required this.body,
      required this.icon,
      this.when,
      this.meta,
      this.action,
      this.onTap});
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<_N> _items = [];
  Set<String> _read = {};
  bool _loading = true, _onlyUnread = false;
  String? _err;

  int get _myId => Session.me.value!['id'] as int;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<File> _file() async => File(p.join(
      (await getApplicationDocumentsDirectory()).path,
      'hadirin_read_$_myId.json'));

  Future<Set<String>> _loadRead() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        return Set<String>.from(jsonDecode(await f.readAsString()) as List);
      }
    } catch (_) {}
    return {};
  }

  Future<void> _saveRead() async {
    try {
      await (await _file()).writeAsString(jsonEncode(_read.toList()));
    } catch (_) {}
  }

  Future<void> _load() async {
    if (Session.me.value == null) return;
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final rows = await AppDb.history(employeeId: _myId);
      final leaves = await AppDb.leaves(_myId);
      final read = await _loadRead();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final ymd = DateFormat('yyyy-MM-dd');
      final items = <_N>[];

      if (!isOffDay(now)) {
        items.add(_N(
          id: 'remind-${ymd.format(today)}',
          cat: 'PENGINGAT ABSENSI',
          title: 'Waktunya bersiap untuk tap in',
          body:
              'Tap in tersedia mulai $kTapInFrom WIB. Shift Anda hari ini $kShift di $kOffice.',
          icon: Icons.face_unlock_rounded,
          when: today,
          action: 'Buka beranda',
          onTap: () {
            tabIndex.value = 0;
            Navigator.pop(context);
          },
        ));
      }

      final monday = today.subtract(Duration(days: today.weekday - 1));
      items.add(_N(
        id: 'sched-${ymd.format(monday)}',
        cat: 'PEMBARUAN JADWAL',
        title: 'Jadwal pekan ini sudah terbit',
        body:
            'Shift reguler $kShift WIB, Senin sampai Jumat. Cek jadwal sebelum mulai bertugas.',
        icon: Icons.calendar_month_rounded,
        when: today,
        action: 'Lihat jadwal shift',
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const SchedulePage())),
      ));

      final days = [
        ...AttendanceDay.fromRows(rows, DateTime(now.year, now.month)),
        ...AttendanceDay.fromRows(rows, DateTime(now.year, now.month - 1)),
      ]..sort((a, b) => b.date.compareTo(a.date));
      for (final d in days.take(5)) {
        final w = d.tout ?? d.tin ?? d.date;
        final day = DateFormat('EEEE', 'id_ID').format(d.date);
        final complete = d.tin != null && d.tout != null;
        final parts = <String>[
          if (d.tin != null) 'Tap in ${hm(d.tin!)}',
          if (d.tout != null) 'check out ${hm(d.tout!)}',
        ];
        items.add(_N(
          id: 'att-${ymd.format(d.date)}-${d.tout != null}',
          cat: 'CATATAN ABSENSI',
          title: complete
              ? 'Kehadiran $day tercatat lengkap'
              : 'Absensi $day belum lengkap',
          body: complete && d.dur != null
              ? '${parts.join(' dan ')}. Durasi tercatat ${d.dur}.'
              : '${parts.join(' dan ')}.',
          icon: complete
              ? Icons.check_circle_outline_rounded
              : Icons.error_outline_rounded,
          when: w,
          meta:
              '${DateFormat('dd MMM yyyy', 'id_ID').format(w)} · ${hm(w)} WIB',
          action: 'Lihat riwayat',
          onTap: () {
            tabIndex.value = 1;
            dataTick.value++;
            Navigator.pop(context);
          },
        ));
      }

      final fmt = DateFormat('dd MMM yyyy', 'id_ID');
      for (final r in leaves) {
        final st = r['status'] as String;
        if (st == 'draf') continue;
        final range =
            '${fmt.format(DateTime.parse(r['start_date'] as String))} – ${fmt.format(DateTime.parse(r['end_date'] as String))}';
        items.add(_N(
          id: 'leave-${r['id']}-$st',
          cat: 'PENGAJUAN IZIN / CUTI',
          title: st == 'disetujui'
              ? '${r['type']} disetujui'
              : st == 'ditolak'
                  ? '${r['type']} ditolak'
                  : '${r['type']} menunggu persetujuan',
          body: range,
          icon: Icons.event_note_rounded,
        ));
      }

      items.add(_N(
        id: 'info-bio',
        cat: 'INFORMASI',
        title: 'Kenali privasi data biometrik',
        body:
            'Baca cara data wajah digunakan untuk verifikasi identitas dan absensi karyawan.',
        icon: Icons.shield_outlined,
        action: 'Baca selengkapnya',
        onTap: () => showBiometricInfo(context),
      ));

      final old = DateTime(2000);
      items.sort((a, b) => (b.when ?? old).compareTo(a.when ?? old));
      if (mounted) {
        setState(() {
          _items = items;
          _read = read;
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

  void _mark(String id) {
    if (_read.add(id)) {
      setState(() {});
      _saveRead();
    }
  }

  void _markAll() {
    setState(() => _read.addAll(_items.map((n) => n.id)));
    _saveRead();
  }

  void _open(_N n) {
    _mark(n.id);
    n.onTap?.call();
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: sel ? kDark : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? kDark : kBorder),
          ),
          child: Text(label,
              style: TextStyle(
                  color: sel ? Colors.white : kText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ),
      );

  Widget _card(_N n) {
    final unread = !_read.contains(n.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(n),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: unread ? kAccent : kBorder, width: unread ? 1.2 : 1),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: kSoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(n.icon, color: kAccent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.cat,
                        style: const TextStyle(
                            color: kMuted,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: .4)),
                    const SizedBox(height: 4),
                    Text(n.title,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(n.body,
                        style: const TextStyle(color: kMuted, fontSize: 12)),
                    if (n.meta != null) ...[
                      const SizedBox(height: 6),
                      Text(n.meta!,
                          style: const TextStyle(color: kMuted, fontSize: 10)),
                    ],
                    if (n.action != null) ...[
                      const SizedBox(height: 8),
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(n.action!,
                            style: const TextStyle(
                                color: kAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 14, color: kAccent),
                      ]),
                    ],
                  ]),
            ),
            if (unread)
              const Padding(
                padding: EdgeInsets.only(top: 4, left: 6),
                child: Icon(Icons.circle, size: 8, color: kAccent),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Text(t, style: const TextStyle(color: kMuted, fontSize: 12)),
      );

  @override
  Widget build(BuildContext context) {
    final unreadCount = _items.where((n) => !_read.contains(n.id)).length;
    final shown = _onlyUnread
        ? _items.where((n) => !_read.contains(n.id)).toList()
        : _items;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todays =
        shown.where((n) => n.when != null && !n.when!.isBefore(today)).toList();
    final before =
        shown.where((n) => n.when == null || n.when!.isBefore(today)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _err != null
                ? Center(
                    child: TextButton(
                        onPressed: _load,
                        child: Text('$_err\nCoba lagi',
                            textAlign: TextAlign.center)))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                        Row(children: [
                          Pill('$unreadCount belum dibaca'),
                          const Spacer(),
                          TextButton(
                              onPressed: unreadCount == 0 ? null : _markAll,
                              child: const Text('Tandai semua dibaca',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700))),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          _chip('Semua', !_onlyUnread,
                              () => setState(() => _onlyUnread = false)),
                          const SizedBox(width: 8),
                          _chip('Belum dibaca ($unreadCount)', _onlyUnread,
                              () => setState(() => _onlyUnread = true)),
                        ]),
                        const SizedBox(height: 14),
                        if (shown.isEmpty)
                          const Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                  child: Text('Tidak ada notifikasi',
                                      style: TextStyle(color: kMuted)))),
                        if (todays.isNotEmpty) ...[
                          _head(
                              'Hari ini · ${DateFormat('dd MMMM yyyy', 'id_ID').format(today)}'),
                          for (final n in todays) _card(n),
                        ],
                        if (before.isNotEmpty) ...[
                          _head('Sebelumnya'),
                          for (final n in before) _card(n),
                        ],
                        const SizedBox(height: 4),
                        const Center(
                            child: Text('Semua waktu ditampilkan dalam WIB.',
                                style: TextStyle(color: kMuted, fontSize: 10))),
                      ]),
      ),
    );
  }
}
