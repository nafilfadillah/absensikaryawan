import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../../data/app_db.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});
  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  List<Map<String, Object?>> _emps = [];
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final e = await AppDb.employees();
      if (mounted) {
        setState(() {
          _emps = e;
          _err = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _err = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _msg(String s) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(behavior: SnackBarBehavior.floating, content: Text(s)));

  Future<void> _add() async {
    final name = TextEditingController();
    final code = TextEditingController();
    final dept = TextEditingController();
    final pin = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Tambah karyawan'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: dec('Nama lengkap', Icons.person_rounded)),
            const SizedBox(height: 12),
            TextField(controller: code, decoration: dec('Kode (mis. EMP-0248)', Icons.badge_rounded)),
            const SizedBox(height: 12),
            TextField(controller: dept, decoration: dec('Departemen', Icons.apartment_rounded)),
            const SizedBox(height: 12),
            TextField(controller: pin, obscureText: true, decoration: dec('PIN', Icons.lock_rounded)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kDark),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Simpan')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && pin.text.isNotEmpty) {
      try {
        await AppDb.addEmployee(name.text.trim(), pin.text,
            code: code.text.trim(), dept: dept.text.trim());
        dataTick.value++;
        _load();
      } catch (e) {
        _msg(e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _delete(Map<String, Object?> e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus karyawan?'),
        content: Text('${e['name']} beserta riwayat absensinya akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AppDb.deleteEmployee(e['id'] as int);
      if (Session.me.value?['id'] == e['id']) await Session.set(null);
      dataTick.value++;
      _load();
    } catch (err) {
      _msg(err.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Kelola karyawan',
                style: TextStyle(fontWeight: FontWeight.w800))),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _add,
          backgroundColor: kDark,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Tambah'),
        ),
        body: _err != null
            ? Center(child: TextButton(onPressed: _load, child: Text('$_err\nCoba lagi', textAlign: TextAlign.center)))
            : _emps.isEmpty
                ? const Center(child: Text('Belum ada karyawan', style: TextStyle(color: kMuted)))
                : ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 90), children: [
                    for (final e in _emps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Box(
                          padding: const EdgeInsets.all(14),
                          child: Row(children: [
                            Av(e['name'] as String),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(e['name'] as String,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text('${codeOf(e)} · ${deptOf(e)}',
                                    style: const TextStyle(color: kMuted, fontSize: 12)),
                              ]),
                            ),
                            IconButton(
                                onPressed: () => _delete(e),
                                icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFB42318))),
                          ]),
                        ),
                      ),
                  ]),
      );
}