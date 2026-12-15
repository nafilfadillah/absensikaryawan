import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../data/app_db.dart';

Widget photoThumb(String? f, double s) {
  Widget ph() => Container(
      width: s,
      height: s,
      color: kSoft,
      child: const Icon(Icons.image_not_supported_outlined, color: kAccent));
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: f == null
        ? ph()
        : Image.network(AppDb.photoUrl(f),
            headers: AppDb.headers,
            width: s,
            height: s,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => ph()),
  );
}

void showPhoto(BuildContext context, String? f) {
  if (f == null) return;
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InteractiveViewer(
            child: Image.network(AppDb.photoUrl(f), headers: AppDb.headers)),
      ),
    ),
  );
}