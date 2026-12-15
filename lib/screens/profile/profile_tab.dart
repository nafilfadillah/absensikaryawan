import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../data/app_db.dart';
import '../../widgets/widgets.dart';
import '../notifications/notifications_page.dart';
import '../schedule/leave_page.dart';
import '../schedule/schedule_page.dart';

const _kRed = Color(0xFFB42318);

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _push(BuildContext c, Widget w) =>
      Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

  void _help(BuildContext c) => showDialog(
        context: c,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Bantuan HR',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: const Text('Senin–Jumat · 08:00–17:00 WIB'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c), child: const Text('Mengerti'))
          ],
        ),
      );

  Future<void> _changePw(BuildContext c) async {
    final ok = await showDialog<bool>(
        context: c, builder: (_) => const _ChangePwDialog());
    if (ok == true && c.mounted) {
      ScaffoldMessenger.of(c).showSnackBar(const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Kata sandi berhasil diubah.')));
    }
  }

  Widget _line(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(children: [
          Icon(i, color: Colors.white70, size: 16),
          const SizedBox(width: 10),
          Expanded(
              child: Text(t,
                  style: const TextStyle(color: Colors.white, fontSize: 12))),
        ]),
      );

  Widget _status(IconData i, String t, String sub, String tag) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Icon(i, color: kAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(sub, style: const TextStyle(color: kMuted, fontSize: 11)),
            ]),
          ),
          Text(tag,
              style: const TextStyle(
                  color: kAccent, fontSize: 11, fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      );

  Widget _quick(IconData i, String t, String sub, VoidCallback onTap) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(i, color: kAccent, size: 22),
                const Spacer(),
                const Icon(Icons.north_east_rounded, color: kAccent, size: 14),
              ]),
              const SizedBox(height: 14),
              Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              Text(sub, style: const TextStyle(color: kMuted, fontSize: 10)),
            ]),
          ),
        ),
      );

  Widget _row(IconData i, String t, String? sub, VoidCallback onTap,
          {String? tag}) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Icon(i, color: kText, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                if (sub != null)
                  Text(sub, style: const TextStyle(color: kMuted, fontSize: 11)),
              ]),
            ),
            if (tag != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(tag,
                    style: const TextStyle(
                        color: kAccent, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            const Icon(Icons.chevron_right_rounded, color: kMuted),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, Object?>?>(
        valueListenable: Session.me,
        builder: (_, me, __) {
          if (me == null) return const SizedBox.shrink();
          final name = me['name'] as String;
          final email = (me['email'] as String?) ?? '';
          return Scaffold(
            appBar: AppBar(
              title: const Text('Profil & pengaturan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              automaticallyImplyLeading: false,
              leading: IconButton(
                  onPressed: () => tabIndex.value = 0,
                  icon: const Icon(Icons.arrow_back_rounded)),
            ),
            body: SafeArea(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kDark, kDark2]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(16)),
                        child: Text(initials(name),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800)),
                          Text(codeOf(me),
                              style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    Divider(color: Colors.white.withValues(alpha: .15), height: 1),
                    if (email.isNotEmpty) _line(Icons.mail_outline_rounded, email),
                    _line(Icons.apartment_rounded, deptOf(me)),
                    _line(Icons.place_outlined, kOffice),
                  ]),
                ),
                const SizedBox(height: 14),
                Box(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Column(children: [
                    _status(Icons.verified_user_outlined, 'Akun terverifikasi HR',
                        'Identitas karyawan telah divalidasi', 'Aktif'),
                    const Divider(height: 1, color: kBorder),
                    _status(Icons.face_unlock_rounded, 'Wajah terdaftar',
                        'Pendaftaran biometrik selesai',
                        me['face_enrolled'] == true ? 'Terdaftar' : 'Belum'),
                  ]),
                ),
                _title('Kebutuhan kerja'),
                Row(children: [
                  _quick(Icons.calendar_month_rounded, 'Jadwal shift',
                      'Lihat hari bertugas', () => _push(context, const SchedulePage())),
                  const SizedBox(width: 12),
                  _quick(Icons.event_note_rounded, 'Izin / cuti', 'Buat pengajuan',
                      () => _push(context, const LeavePage())),
                ]),
                _title('Pengaturan'),
                Box(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    _row(Icons.lock_outline_rounded, 'Keamanan & kata sandi',
                        'Ubah kata sandi', () => _changePw(context)),
                    const Divider(height: 1, color: kBorder),
                    _row(Icons.notifications_none_rounded, 'Notifikasi',
                        'Pengingat absensi dan informasi HR',
                        () => _push(context, const NotificationsPage())),
                    const Divider(height: 1, color: kBorder),
                    _row(Icons.shield_outlined, 'Privasi biometrik',
                        'Penggunaan dan pengelolaan data wajah',
                        () => showBiometricInfo(context)),
                  ]),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () => _help(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Box(
                    padding: const EdgeInsets.all(14),
                    child: const Row(children: [
                      Icon(Icons.headset_mic_outlined, color: kAccent),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Butuh bantuan HR?',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          Text('Senin–Jumat · 08:00–17:00 WIB',
                              style: TextStyle(color: kMuted, fontSize: 11)),
                        ]),
                      ),
                      Icon(Icons.north_east_rounded, color: kAccent, size: 18),
                    ]),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => Session.set(null),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: _kRed,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: kBorder),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    icon: const Icon(Icons.logout_rounded, size: 20),
                    label: const Text('Keluar',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 14),
                const Center(
                    child: Text('Hadirin',
                        style: TextStyle(color: kMuted, fontSize: 10))),
              ]),
            ),
          );
        },
      );
}

class _ChangePwDialog extends StatefulWidget {
  const _ChangePwDialog();
  @override
  State<_ChangePwDialog> createState() => _ChangePwDialogState();
}

class _ChangePwDialogState extends State<_ChangePwDialog> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _new2 = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final n = _new.text;
    String? e;
    if (_old.text.isEmpty) {
      e = 'Isi kata sandi lama.';
    } else if (n.length < 8 ||
        !RegExp(r'[A-Za-z]').hasMatch(n) ||
        !RegExp(r'\d').hasMatch(n)) {
      e = 'Kata sandi baru minimal 8 karakter, kombinasi huruf dan angka.';
    } else if (n != _new2.text) {
      e = 'Konfirmasi kata sandi tidak sama.';
    }
    if (e != null) {
      setState(() => _err = e);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await AppDb.changePassword(Session.me.value!['id'] as int, _old.text, n);
      if (mounted) Navigator.pop(context, true);
    } catch (err) {
      if (mounted) {
        setState(() {
          _err = err.toString().replaceFirst('Exception: ', '');
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Ubah kata sandi',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: _old,
                obscureText: true,
                decoration: dec('Kata sandi lama', Icons.lock_outline_rounded)),
            const SizedBox(height: 12),
            TextField(
                controller: _new,
                obscureText: true,
                decoration: dec('Kata sandi baru', Icons.lock_rounded)),
            const SizedBox(height: 12),
            TextField(
                controller: _new2,
                obscureText: true,
                decoration: dec('Konfirmasi kata sandi baru', Icons.lock_rounded)),
            if (_err != null) ...[
              const SizedBox(height: 10),
              Text(_err!, style: const TextStyle(color: _kRed, fontSize: 12)),
            ],
          ]),
        ),
        actions: [
          TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kDark),
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Simpan')),
        ],
      );
}