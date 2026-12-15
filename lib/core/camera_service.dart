import 'package:camera/camera.dart';

/// Daftar kamera yang tersedia.
List<CameraDescription> cameras = [];
String? cameraError;

Future<void> initCameras() async {
  try {
    cameras = await availableCameras();
    cameraError = null;
  } catch (e) {
    cameras = [];
    cameraError = e.toString();
  }
}