// Warna, konfigurasi jadwal, dan aturan hari kerja.
import 'package:flutter/material.dart';

const kDark = Color(0xFF0B5D4F);
const kDark2 = Color(0xFF094A3F);
const kAccent = Color(0xFF0F7A66);
const kSoft = Color(0xFFE2F1ED);
const kBg = Color(0xFFF3F8F7);
const kText = Color(0xFF12201D);
const kMuted = Color(0xFF6A7C77);
const kBorder = Color(0xFFE1EBE8);
const kAmber = Color(0xFFB7791F);
const kShiftStartMin = 8 * 60;
const kShift = '08:00 – 17:00';
const kOffice = 'Kantor Pusat Jakarta';
const kTapInFrom = '07:45';
// true = pratinjau layar "Tidak bertugas" walau hari kerja
const kPreviewOffDay = false;
bool isOffDay(DateTime d) => kPreviewOffDay || d.weekday >= DateTime.saturday;
DateTime nextWorkday(DateTime d) {
  var n = d.add(const Duration(days: 1));
  while (n.weekday >= DateTime.saturday) {
    n = n.add(const Duration(days: 1));
  }
  return n;
}

// warna status (pill hijau / kuning)
const kAmberBg = Color(0xFFFFEBCB);
const kAmberFg = Color(0xFF9A5B13);
const kGreenBg = Color(0xFFDDF1E8);
const kGreenFg = Color(0xFF1F7A56);
