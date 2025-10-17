class SurveyPoint {
  final double latitude;
  final double longitude;
  final double lightLux;
  final double accelMagnitude;
  final double magMagnitude;
  final DateTime timestamp;

  SurveyPoint({
    required this.latitude,
    required this.longitude,
    required this.lightLux,
    required this.accelMagnitude,
    required this.magMagnitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'lightLux': lightLux,
    'accelMagnitude': accelMagnitude,
    'magMagnitude': magMagnitude,
    'timestamp': timestamp.toIso8601String(),
  };

  static SurveyPoint fromJson(Map<String, dynamic> j) => SurveyPoint(
    latitude: (j['latitude'] as num).toDouble(),
    longitude: (j['longitude'] as num).toDouble(),
    lightLux: (j['lightLux'] as num).toDouble(),
    accelMagnitude: (j['accelMagnitude'] as num).toDouble(),
    magMagnitude: (j['magMagnitude'] as num).toDouble(),
    timestamp: DateTime.parse(j['timestamp'] as String),
  );
}