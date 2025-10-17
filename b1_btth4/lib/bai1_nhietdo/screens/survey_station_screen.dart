import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/survey_point.dart';
import '../services/file_service.dart';
import '../services/location_service.dart';
import '../services/sensor_service.dart';
import '../widgets/sensor_tile.dart';

class SurveyStationScreen extends StatefulWidget {
  const SurveyStationScreen({super.key});
  @override
  State<SurveyStationScreen> createState() => _SurveyStationScreenState();
}

class _SurveyStationScreenState extends State<SurveyStationScreen> {
  final _sensor = SensorService();
  final _loc = LocationService();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _sensor.start(setState);
  }

  @override
  void dispose() {
    _sensor.stop();
    super.dispose();
  }

  Future<void> _savePoint() async {
    setState(() => _saving = true);
    final locData = await _loc.getCurrentLocation();
    if (locData == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể lấy GPS.')));
      setState(() => _saving = false);
      return;
    }

    final point = SurveyPoint(
      latitude: locData.latitude ?? 0,
      longitude: locData.longitude ?? 0,
      lightLux: _sensor.lightLux,
      accelMagnitude: _sensor.accelMagnitude,
      magMagnitude: _sensor.magMagnitude,
      timestamp: DateTime.now(),
    );

    await FileService.savePoint(point);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu điểm khảo sát.')));
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd HH:mm:ss');

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
          children: [
      Card(
      child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dữ liệu Trực tiếp', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SensorTile(icon: Icons.wb_sunny, label: 'Ánh sáng', value: '${_sensor.lightLux.toStringAsFixed(1)} lx', color: Colors.yellow),
              SensorTile(icon: Icons.directions_walk, label: 'Năng động', value: '${_sensor.accelMagnitude.toStringAsFixed(2)}', color: Colors.redAccent),
              SensorTile(icon: Icons.explore, label: 'Từ trường', value: '${_sensor.magMagnitude.toStringAsFixed(2)} µT', color: Colors.blueAccent),
            ],
          ),
          const SizedBox(height: 12),
          Text('Cập nhật: ${df.format(DateTime.now())}'),
        ],
      ),
    ),
    ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _saving ? null : _savePoint,
              icon: const Icon(Icons.save),
              label: Text(_saving ? 'Đang lưu...' : 'Ghi Dữ liệu tại Điểm này'),
            ),
          ],
      ),
    );
  }
}