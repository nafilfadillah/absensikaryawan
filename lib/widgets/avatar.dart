import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/utils.dart';

class Av extends StatelessWidget {
  final String name;
  final double size;
  const Av(this.name, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: kSoft, shape: BoxShape.circle),
        child: Text(initials(name),
            style: TextStyle(
                color: kAccent,
                fontWeight: FontWeight.w700,
                fontSize: size * .34)),
      );
}