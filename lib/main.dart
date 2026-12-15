import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/core.dart';
import 'data/app_db.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AppDb.init();
  await Session.load();
  await initCameras();
  runApp(const MyApp());
}
