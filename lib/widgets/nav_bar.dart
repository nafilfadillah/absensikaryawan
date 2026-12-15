import 'package:flutter/material.dart';
import '../core/constants.dart';

const kTabs = [
  (Icons.home_outlined, Icons.home_rounded, 'Beranda'),
  (Icons.history_outlined, Icons.history_rounded, 'Riwayat'),
  (Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
];

class NavBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;
  const NavBar({super.key, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
            color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              for (var k = 0; k < kTabs.length; k++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(k),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(selected == k ? kTabs[k].$2 : kTabs[k].$1,
                            size: 24, color: selected == k ? kAccent : kMuted),
                        const SizedBox(height: 3),
                        Text(kTabs[k].$3,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: selected == k ? kAccent : kMuted)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}