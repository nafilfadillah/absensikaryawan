import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../../data/app_db.dart';
import '../employees/employees_page.dart';

class PickAccountPage extends StatefulWidget {
  const PickAccountPage({super.key});
  @override
  State<PickAccountPage> createState() => _PickAccountPageState();
}

class _PickAccountPageState extends State<PickAccountPage> {
  List<Map<String, Object?>> _emps = [];
  bool _loading = true;
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final e = await AppDb.employees();
      if (mounted) setState(() => _emps = e);
    } catch (e) {
      if (mounted) setState(() => _err = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _manage() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const EmployeesPage()));
    _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Brand(),
              const SizedBox(height: 28),
              const Text('Selamat datang', style: TextStyle(color: kMuted)),
              const SizedBox(height: 4),
              const Text('Siapa kamu?',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _err != null
                        ? Center(
                            child: TextButton(
                                onPressed: _load,
                                child: Text('$_err\nCoba lagi', textAlign: TextAlign.center)))
                        : _emps.isEmpty
                            ? const Center(
                                child: Text('Belum ada karyawan.\nTambah dulu lewat tombol di bawah.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: kMuted)))
                            : ListView(children: [
                                for (final e in _emps)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () => Session.set(e),
                                      child: Box(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(children: [
                                          Av(e['name'] as String),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(e['name'] as String,
                                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                                  Text('${codeOf(e)} · ${deptOf(e)}',
                                                      style: const TextStyle(color: kMuted, fontSize: 12)),
                                                ]),
                                          ),
                                          const Icon(Icons.chevron_right_rounded, color: kMuted),
                                        ]),
                                      ),
                                    ),
                                  ),
                              ]),
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _manage,
                  style: FilledButton.styleFrom(
                      backgroundColor: kDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  icon: const Icon(Icons.groups_rounded),
                  label: const Text('Kelola karyawan',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
      );
}