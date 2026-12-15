import 'package:flutter/material.dart';
import '../core/constants.dart';

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              color: kDark, borderRadius: BorderRadius.circular(11)),
          child: const Icon(Icons.face_unlock_rounded,
              color: Colors.white, size: 24),
        ),
        const SizedBox(width: 10),
        const Text('hadirin',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: kText,
                letterSpacing: -.5)),
      ]);
}