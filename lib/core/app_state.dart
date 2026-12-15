import 'package:flutter/material.dart';

/// Dinaikkan setiap kali data perlu dimuat ulang (ganti tab, absen baru, dst).
final dataTick = ValueNotifier<int>(0);

/// Indeks tab aktif pada AppShell (0 = Beranda, 1 = Riwayat, 2 = Profil).
final tabIndex = ValueNotifier<int>(0);