import 'dart:io';

/// Membuka file dengan aplikasi bawaan sistem (desktop saja).
void openFile(String path) {
  try {
    if (Platform.isWindows) {
      Process.run('explorer.exe', [path]);
    } else if (Platform.isMacOS) {
      Process.run('open', [path]);
    } else if (Platform.isLinux) {
      Process.run('xdg-open', [path]);
    }
  } catch (_) {}
}