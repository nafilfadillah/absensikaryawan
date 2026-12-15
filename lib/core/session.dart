import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'app_state.dart';

/// Akun karyawan yang sedang dipakai di perangkat ini (disimpan ke file lokal).
class Session {
  static final me = ValueNotifier<Map<String, Object?>?>(null);
  static Future<File> _file() async => File(p.join(
      (await getApplicationDocumentsDirectory()).path, 'hadirin_me.json'));

  static Future<void> load() async {
    try {
      final f = await _file();
      if (await f.exists()) {
        me.value =
            Map<String, Object?>.from(jsonDecode(await f.readAsString()));
      }
    } catch (_) {}
  }

  static Future<void> set(Map<String, Object?>? m,
      {bool persist = true}) async {
    tabIndex.value = 0;
    me.value = m;
    if (m != null && !persist) return;
    try {
      final f = await _file();
      if (m == null) {
        if (await f.exists()) await f.delete();
      } else {
        await f.writeAsString(jsonEncode(m));
      }
    } catch (_) {}
  }
}
