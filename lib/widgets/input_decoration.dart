import 'package:flutter/material.dart';
import '../core/constants.dart';

InputDecoration dec(String label, IconData icon, {Widget? suffix}) {
  OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: w));
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    border: b(kBorder),
    enabledBorder: b(kBorder),
    focusedBorder: b(kAccent, 1.5),
  );
}