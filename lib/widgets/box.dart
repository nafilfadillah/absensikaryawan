import 'package:flutter/material.dart';
import '../core/constants.dart';

class Box extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Color? border;
  const Box(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(18),
      this.color = Colors.white,
      this.border = kBorder});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: border == null ? null : Border.all(color: border!),
        ),
        child: child,
      );
}