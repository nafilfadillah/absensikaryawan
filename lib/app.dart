import 'package:flutter/material.dart';
import 'core/core.dart';
import 'screens/auth/login_page.dart';
import 'screens/shell/app_shell.dart';
import 'screens/enroll/enroll_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'hadirin',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: kAccent,
          scaffoldBackgroundColor: kBg,
          appBarTheme: const AppBarTheme(
              backgroundColor: kBg, surfaceTintColor: Colors.transparent),
        ),
        builder: (c, child) => ColoredBox(
          color: const Color(0xFFDDE8E5),
          child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440), child: child),
          ),
        ),
        home: const Root(),
      );
}

class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, Object?>?>(
        valueListenable: Session.me,
        builder: (_, me, __) => me == null
            ? const LoginPage()
            : me['face_enrolled'] != true
                ? const EnrollPage()
                : const AppShell(),
      );
}
