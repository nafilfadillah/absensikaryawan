import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';

const _kTypes = ['Izin keperluan pribadi', 'Cuti tahunan', 'Sakit', 'Cuti lainnya'];

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});
  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage> {
  final _reason = TextEditingController();
  String _type = _kTypes.first;
  late DateTime _start, _end;
  bool _busy = false;
  String? _err;
  final _fmt = DateFormat('dd MMM yyyy', 'id_ID');

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _start = _end = DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isStart) async {
    final now = DateTime.now();
    final p = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (p == null) return;
    setState(() {
      if (isStart) {
        _start = p;
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = p.isBefore(_start) ? _start : p;
      }
    });
  }

  Future<void> _submit(String status) async {
    final me = Session.me.value;
    if (me == null) return;
    if (status == 'menunggu' && _reason.text.trim().isEmpty) {
      setState(() => _err = 'Tulis alasan pengajuan terlebih dahulu.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final ymd = DateFormat('yyyy-MM-dd');
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppDb.createLeave(
          id: me['id'] as int,
          type: _type,
          start: ymd.format(_start),
          end: ymd.format(_end),
          reason: _reason.text.trim(),
          status: status);
      messenger.showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(status == 'draf'
              ? 'Draf pengajuan disimpan.'
              : 'Pengajuan terkirim ke atasan dan HR.')));
      nav.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _err = e.toString().replaceFirst('Exception: ', '');
          _busy = false;
        });
      }
    }
  }

  void _mine() {
    final id = Session.me.value?['id'] as int?;
    if (id == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * .6,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Pengajuan saya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Map<String, Object?>>>(
                future: AppDb.leaves(id),
                builder: (_, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return const Center(child: Text('Gagal memuat pengajuan'));
                  }
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return const Center(
                        child: Text('Belum ada pengajuan',
                            style: TextStyle(color: kMuted)));
                  }
                  return ListView(children: [
                    for (final r in list)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(r['type'] as String,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${_fmt.format(DateTime.parse(r['start_date'] as String))} – ${_fmt.format(DateTime.parse(r['end_date'] as String))}'),
                        trailing: _status(r['status'] as String),
                      ),
                  ]);
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _status(String s) {
    switch (s) {
      case 'disetujui':
        return const Pill('Disetujui', bg: kGreenBg, fg: kGreenFg);
      case 'ditolak':
        return const Pill('Ditolak', bg: Color(0xFFFDECEC), fg: Color(0xFFB42318));
      case 'draf':
        return const Pill('Draf', bg: Color(0xFFE9F0F1), fg: kMuted);
      default:
        return const Pill('Menunggu', bg: kAmberBg, fg: kAmberFg);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 14),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _dateField(String label, DateTime d, VoidCallback onTap) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label(label),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kBorder)),
              child: Row(children: [
                Expanded(
                    child: Text(_fmt.format(d), style: const TextStyle(fontSize: 13))),
                const Icon(Icons.calendar_today_outlined, size: 18, color: kMuted),
              ]),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final me = Session.me.value;
    if (me == null) return const SizedBox.shrink();
    final days = _end.difference(_start).inDays + 1;
    final range = days == 1
        ? DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_start)
        : '${_fmt.format(_start)} – ${_fmt.format(_end)}';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengajuan izin / cuti',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              InkWell(
                onTap: () => Navigator.pop(context),
                child: const Row(children: [
                  Icon(Icons.calendar_month_outlined, size: 16, color: kAccent),
                  SizedBox(width: 6),
                  Text('Lihat jadwal saya',
                      style: TextStyle(
                          color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              ),
              const Spacer(),
              InkWell(
                onTap: _mine,
                child: const Text('Pengajuan saya',
                    style: TextStyle(
                        color: kAccent, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 14),
            const Text('Ajukan ketidakhadiran',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
            const SizedBox(height: 6),
            const Text(
                'Lengkapi detail di bawah. Pengajuan akan ditinjau oleh atasan dan HR.',
                style: TextStyle(color: kMuted, fontSize: 12)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: Text('${me['name']} · ${codeOf(me)}',
                    style: const TextStyle(color: kMuted, fontSize: 11)),
              ),
              const Pill('Draf', bg: kAmberBg, fg: kAmberFg),
            ]),
            _label('Jenis pengajuan'),
            DropdownButtonFormField<String>(
              value: _type,
              isExpanded: true,
              decoration: dec('', Icons.description_outlined),
              items: [
                for (final t in _kTypes) DropdownMenuItem(value: t, child: Text(t))
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _dateField('Tanggal mulai', _start, () => _pick(true)),
              const SizedBox(width: 10),
              _dateField('Tanggal akhir', _end, () => _pick(false)),
            ]),
            const SizedBox(height: 12),
            Box(
              color: kSoft,
              border: null,
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(Icons.schedule_rounded, color: kAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('$days hari · $range',
                      style: const TextStyle(
                          color: kDark, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
            _label('Alasan pengajuan'),
            TextField(
              controller: _reason,
              maxLines: 4,
              decoration: dec('', Icons.notes_rounded)
                  .copyWith(hintText: 'Tulis alasan pengajuan Anda'),
            ),
            _label('Lampiran (opsional)'),
            InkWell(
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text('Unggah lampiran belum tersedia di versi ini.'))),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kBorder)),
                child: const Row(children: [
                  Icon(Icons.upload_outlined, color: kMuted),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Tambahkan dokumen',
                          style: TextStyle(
                              color: kAccent, fontWeight: FontWeight.w800, fontSize: 13)),
                      Text('PDF, JPG, PNG · Maks. 5 MB',
                          style: TextStyle(color: kMuted, fontSize: 11)),
                    ]),
                  ),
                  Icon(Icons.add_rounded, color: kAccent),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Box(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Alur persetujuan',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                const SizedBox(height: 10),
                const Row(children: [
                  Pill('Anda', bg: kGreenBg, fg: kGreenFg),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: kMuted),
                  SizedBox(width: 8),
                  Text('Atasan langsung', style: TextStyle(fontSize: 12)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: kMuted),
                  SizedBox(width: 8),
                  Text('HR', style: TextStyle(fontSize: 12)),
                ]),
                const SizedBox(height: 8),
                const Text(
                    'Belum dikirim. Atasan dan HR akan menerima pengajuan setelah Anda menekan Kirim.',
                    style: TextStyle(color: kMuted, fontSize: 11)),
              ]),
            ),
            const SizedBox(height: 12),
            Box(
              color: const Color(0xFFFFF1DC),
              border: const Color(0xFFF3D9A8),
              padding: const EdgeInsets.all(14),
              child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline_rounded, color: kAmberFg, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Jadwal belum berubah',
                        style: TextStyle(
                            color: kAmberFg, fontWeight: FontWeight.w800, fontSize: 12)),
                    SizedBox(height: 4),
                    Text(
                        'Izin berlaku setelah disetujui. Selama masih draf atau menunggu, jadwal bertugas tetap aktif.',
                        style: TextStyle(color: kAmberFg, fontSize: 11)),
                  ]),
                ),
              ]),
            ),
            if (_err != null) ...[
              const SizedBox(height: 10),
              Text(_err!, style: const TextStyle(color: Color(0xFFB42318), fontSize: 12)),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _busy ? null : () => _submit('menunggu'),
                style: FilledButton.styleFrom(
                    backgroundColor: kAccent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16))),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white))
                    : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('Kirim pengajuan',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                        SizedBox(width: 8),
                        Icon(Icons.send_outlined, size: 18),
                      ]),
              ),
            ),
            Center(
              child: TextButton(
                  onPressed: _busy ? null : () => _submit('draf'),
                  child: const Text('Simpan sebagai draf')),
            ),
          ]),
        ),
      ),
    );
  }
}
