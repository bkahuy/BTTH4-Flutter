import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/survey_point.dart';

class FileService {
  static Future<File> _localFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/schoolyard_map_data.json');
    if (!await file.exists()) await file.create();
    return file;
  }

  static Future<void> savePoint(SurveyPoint point) async {
    final file = await _localFile();
    final points = await readAllPoints();
    points.add(point);
    await file.writeAsString(jsonEncode(points.map((e) => e.toJson()).toList()));
  }

  static Future<List<SurveyPoint>> readAllPoints() async {
    try {
      final f = await _localFile();
      final s = await f.readAsString();
      if (s.trim().isEmpty) return [];
      final arr = jsonDecode(s) as List<dynamic>;
      return arr.map((e) => SurveyPoint.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }
}