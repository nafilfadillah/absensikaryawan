import 'package:flutter/material.dart';
import '../core/constants.dart';

class Pill extends StatelessWidget {
  final String text;
  final Color bg, fg;
  const Pill(this.text, {super.key, this.bg = kSoft, this.fg = kAccent});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style:
                TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}