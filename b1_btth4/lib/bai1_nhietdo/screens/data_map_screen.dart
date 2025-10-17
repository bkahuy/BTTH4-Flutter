import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/survey_point.dart';
import '../services/file_service.dart';
import '../widgets/sensor_tile.dart';

class DataMapScreen extends StatefulWidget {
  const DataMapScreen({super.key});
  @override
  State<DataMapScreen> createState() => _DataMapScreenState();
}

class _DataMapScreenState extends State<DataMapScreen> {
  List<SurveyPoint> _points = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    setState(() => _loading = true);
    _points = await FileService.readAllPoints();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadPoints,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _points.isEmpty
          ? ListView(children: const [SizedBox(height: 200), Center(child: Text('Chưa có dữ liệu.'))])
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _points.length,
        itemBuilder: (context, i) {
          final p = _points[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Điểm ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(DateFormat('yyyy-MM-dd HH:mm:ss').format(p.timestamp)),
                  ]),
                  const SizedBox(height: 8),
                  Text('Lat: ${p.latitude.toStringAsFixed(6)}, Lon: ${p.longitude.toStringAsFixed(6)}'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SensorTile(icon: Icons.wb_sunny, label: 'Ánh sáng', value: '${p.lightLux.toStringAsFixed(1)} lx', color: Colors.yellow),
                      SensorTile(icon: Icons.directions_walk, label: 'Năng động', value: '${p.accelMagnitude.toStringAsFixed(2)}', color: Colors.redAccent),
                      SensorTile(icon: Icons.explore, label: 'Từ trường', value: '${p.magMagnitude.toStringAsFixed(2)} µT', color: Colors.blueAccent),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}