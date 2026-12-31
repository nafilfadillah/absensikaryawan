import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/env.dart';

/// Klien API ke server (PostgreSQL ada di server, bukan di aplikasi).
class AppDb {
  // Alamat & kunci diatur di core/env.dart
  static const baseUrl = kBaseUrl;
  static const apiKey = kApiKey;

  static Map<String, String> get headers =>
      {'x-api-key': apiKey, 'Content-Type': 'application/json'};

  static String photoUrl(String file) => '$baseUrl/photos/$file';

  static Future<void> init() async {}

  // kata sandi sesi ini, hanya di memori; dipakai saat daftar wajah
  static String _password = '';

  static Future<Map<String, Object?>> login(
      String identifier, String password) async {
    final data = await _req(
        'POST', '/login', {'identifier': identifier, 'password': password});
    _password = password;
    return Map<String, Object?>.from(data);
  }

  static Future<void> register(
          {required String name,
          required String code,
          required String email,
          required String password}) =>
      _req('POST', '/register',
          {'name': name, 'code': code, 'email': email, 'password': password});

  static Future<void> forgot(String email) =>
      _req('POST', '/forgot', {'email': email});

  static Future<dynamic> _req(String method, String path,
      [Object? body, int seconds = 20]) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers.addAll(headers);
    if (body != null) req.body = jsonEncode(body);
    final streamed = await req.send().timeout(Duration(seconds: seconds));
    final res = await http.Response.fromStream(streamed);
    final data = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 400) {
      throw Exception((data is Map ? data['error'] : null) ??
          'Server error (${res.statusCode})');
    }
    return data;
  }

  static Future<void> enroll(int id, List<List<int>> photos) =>
      _req('POST', '/enroll', {
        'employee_id': id,
        'password': _password,
        'photos': [for (final p in photos) base64Encode(p)],
      });

  static Future<void> createLeave(
          {required int id,
          required String type,
          required String start,
          required String end,
          required String reason,
          required String status,
          String? attachmentName,
          List<int>? attachment}) =>
      _req(
          'POST',
          '/leaves',
          {
            'employee_id': id,
            'type': type,
            'start': start,
            'end': end,
            'reason': reason,
            'status': status,
            if (attachment != null) 'attachment_name': attachmentName,
            if (attachment != null) 'attachment': base64Encode(attachment),
          },
          60);

  static Future<List<Map<String, Object?>>> leaves(int id) async =>
      ((await _req('GET', '/leaves/$id')) as List)
          .map((e) => Map<String, Object?>.from(e))
          .toList();

  static Future<void> changePassword(int id, String oldPw, String newPw) async {
    await _req('POST', '/change-password',
        {'employee_id': id, 'old': oldPw, 'new': newPw});
    _password = newPw;
  }

  static Future<List<Map<String, Object?>>> employees() async =>
      ((await _req('GET', '/employees')) as List)
          .map((e) => Map<String, Object?>.from(e))
          .toList();

  static Future<void> addEmployee(String name, String pin,
          {String? code, String? dept}) =>
      _req('POST', '/employees',
          {'name': name, 'pin': pin, 'code': code, 'dept': dept});

  static Future<void> deleteEmployee(int id) =>
      _req('DELETE', '/employees/$id');

  static Future<String> nextType(int id) async =>
      (await _req('GET', '/next/$id'))['type'] as String;

  /// Mulai sesi liveness; server membalas perintah pertama.
  static Future<Map<String, dynamic>> liveStart(int id, String pin) async =>
      Map<String, dynamic>.from(
          await _req('POST', '/live/start', {'employee_id': id, 'pin': pin}));

  /// Kirim foto untuk satu perintah; balasan berisi perintah berikutnya
  /// atau hasil absen (done: true).
  static Future<Map<String, dynamic>> liveStep(
          String session, List<List<int>> frames) async =>
      Map<String, dynamic>.from(await _req(
          'POST',
          '/live/step',
          {
            'session': session,
            'frames': [for (final f in frames) base64Encode(f)],
          },
          30));

  static Future<List<Map<String, Object?>>> history({int? employeeId}) async {
    final list = (await _req('GET',
            '/history?limit=1000${employeeId == null ? '' : '&employee_id=$employeeId'}'))
        as List;
    return list.map((e) {
      final m = Map<String, Object?>.from(e);
      return <String, Object?>{
        'id': m['id'],
        'type': m['type'],
        'name': m['name'],
        'photo_path': m['photo'],
        'timestamp':
            DateTime.parse(m['ts'] as String).toLocal().toIso8601String(),
      };
    }).toList();
  }

  static Future<Map<String, dynamic>> today(int id) async =>
      Map<String, dynamic>.from(await _req('GET', '/today/$id'));

  static Future<Map<String, int>> stats() async =>
      Map<String, dynamic>.from(await _req('GET', '/stats'))
          .map((k, v) => MapEntry(k, v as int));
}
