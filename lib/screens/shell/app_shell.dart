import 'package:flutter/material.dart';
import '../../core/core.dart';
import '../../widgets/widgets.dart';
import '../history/history_tab.dart';
import '../home/home_tab.dart';
import '../profile/profile_tab.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: tabIndex,
        builder: (_, i, __) => Scaffold(
          body: IndexedStack(
              index: i, children: const [HomeTab(), HistoryTab(), ProfileTab()]),
          bottomNavigationBar: NavBar(
              selected: i,
              onTap: (k) {
                tabIndex.value = k;
                dataTick.value++;
              }),
        ),
      );
}