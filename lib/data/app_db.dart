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

  static Future<Map<String, Object?>> login(
          String identifier, String password) async =>
      Map<String, Object?>.from(await _req(
          'POST', '/login', {'identifier': identifier, 'password': password}));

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
      [Object? body]) async {
    final req = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers.addAll(headers);
    if (body != null) req.body = jsonEncode(body);
    final streamed = await req.send().timeout(const Duration(seconds: 20));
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
        'photos': [for (final p in photos) base64Encode(p)],
      });

  static Future<void> createLeave(
          {required int id,
          required String type,
          required String start,
          required String end,
          required String reason,
          required String status}) =>
      _req('POST', '/leaves', {
        'employee_id': id,
        'type': type,
        'start': start,
        'end': end,
        'reason': reason,
        'status': status
      });

  static Future<List<Map<String, Object?>>> leaves(int id) async =>
      ((await _req('GET', '/leaves/$id')) as List)
          .map((e) => Map<String, Object?>.from(e))
          .toList();

  static Future<void> changePassword(int id, String oldPw, String newPw) =>
      _req('POST', '/change-password',
          {'employee_id': id, 'old': oldPw, 'new': newPw});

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

  static Future<Map<String, dynamic>> checkin(
          int id, String pin, List<int> photo) async =>
      Map<String, dynamic>.from(await _req('POST', '/checkin', {
        'employee_id': id,
        'pin': pin,
        'photo': base64Encode(photo),
      }));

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
