import 'package:flutter/material.dart';
import '../core/constants.dart';
import 'input_decoration.dart';

/// Dialog konfirmasi PIN. Mengembalikan PIN yang diketik, atau null bila dibatalkan.
Future<String?> askPin(BuildContext context, String next) {
  final c = TextEditingController();
  var hide = true;
  return showDialog<String>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(next == 'masuk' ? 'Konfirmasi tap in' : 'Konfirmasi check out',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: c,
          autofocus: true,
          obscureText: hide,
          onSubmitted: (v) => Navigator.pop(ctx, v),
          decoration: dec('PIN', Icons.lock_rounded,
              suffix: IconButton(
                icon: Icon(
                    hide ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                onPressed: () => set(() => hide = !hide),
              )),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: kDark),
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Lanjut')),
        ],
      ),
    ),
  );
}