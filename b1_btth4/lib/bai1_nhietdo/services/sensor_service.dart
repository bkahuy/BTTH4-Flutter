import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:light/light.dart';

class SensorService {
  final Light _light = Light();
  StreamSubscription<int>? lightSub;
  StreamSubscription<AccelerometerEvent>? accelSub;
  StreamSubscription<MagnetometerEvent>? magSub;

  double lightLux = 0.0;
  double accelMagnitude = 0.0;
  double magMagnitude = 0.0;

  void start(void Function(void Function()) setState) {
    // Ánh sáng
    try {
      lightSub = _light.lightSensorStream.listen((event) {
        setState(() => lightLux = event.toDouble());
      });
    } catch (_) {
      print("Không có cảm biến ánh sáng");
    }

    // Gia tốc
    accelSub = accelerometerEvents.listen((event) {
      final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      setState(() => accelMagnitude = magnitude);
    });

    // Từ trường
    magSub = magnetometerEvents.listen((event) {
      final magnitude = sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
      setState(() => magMagnitude = magnitude);
    });
  }

  void stop() {
    lightSub?.cancel();
    accelSub?.cancel();
    magSub?.cancel();
  }
}