class Monitoring {
  final double airHumidity;
  final double airTemperature;
  final double airCo2;
  final double airTvoc;
  final double waterPh;
  final double waterEc;
  final double waterTemperature;
  final double waterTds;
  final double waterLevel;

  const Monitoring({
    required this.airHumidity,
    required this.airTemperature,
    required this.airCo2,
    required this.airTvoc,
    required this.waterPh,
    required this.waterEc,
    required this.waterTemperature,
    required this.waterTds,
    required this.waterLevel,
  });

  const Monitoring.empty()
    : airHumidity = 0,
      airTemperature = 0,
      airCo2 = 0,
      airTvoc = 0,
      waterPh = 0,
      waterEc = 0,
      waterTemperature = 0,
      waterTds = 0,
      waterLevel = 0;

  factory Monitoring.fromJson(Map<String, dynamic> json) => Monitoring(
    airHumidity: (json['air_humidity'] ?? 0).toDouble(),
    airTemperature: (json['air_temperature'] ?? 0).toDouble(),
    airCo2: (json['air_co2'] ?? 0).toDouble(),
    airTvoc: (json['air_tvoc'] ?? 0).toDouble(),
    waterPh: (json['water_ph'] ?? 0).toDouble(),
    waterEc: (json['water_ec'] ?? 0).toDouble(),
    waterTemperature: (json['water_temperature'] ?? 0).toDouble(),
    waterTds: (json['water_tds'] ?? 0).toDouble(),
    waterLevel: (json['water_level'] ?? 0).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'air_humidity': airHumidity,
    'air_temperature': airTemperature,
    'air_co2': airCo2,
    'air_tvoc': airTvoc,
    'water_ph': waterPh,
    'water_ec': waterEc,
    'water_temperature': waterTemperature,
    'water_tds': waterTds,
    'water_level': waterLevel,
  };
}
