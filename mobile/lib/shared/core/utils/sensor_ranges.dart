import 'package:syncfusion_flutter_sliders/sliders.dart';

class SensorRanges {
  static const Map<String, SfRangeValues> ranges = {
    'air_temperature': SfRangeValues(0, 50),
    'air_humidity': SfRangeValues(0, 100),
    'air_co2': SfRangeValues(0, 3000),
    'air_tvoc': SfRangeValues(0, 3000),
    'water_temperature': SfRangeValues(0, 50),
    'water_ph': SfRangeValues(0, 14),
    'water_ec': SfRangeValues(0, 5),
    'water_tds': SfRangeValues(0, 1800),
    'water_level': SfRangeValues(0, 660),
  };

  static const Map<String, String> units = {
    'air_temperature': '°',
    'air_humidity': '%',
    'air_co2': 'ppm',
    'air_tvoc': 'ppb',
    'water_temperature': '°',
    'water_ph': '',
    'water_ec': '',
    'water_tds': 'ppm',
    'water_level': '',
  };

  static const Map<String, String> displayNames = {
    'air_temperature': 'Temperature',
    'air_humidity': 'Humidity',
    'air_co2': 'CO₂',
    'air_tvoc': 'TVOC',
    'water_temperature': 'Temperature',
    'water_ph': 'PH',
    'water_ec': 'EC',
    'water_tds': 'TDS',
    'water_level': 'Level',
  };

  static const Map<String, String> icons = {
    'air_temperature': 'assets/icons/air_temp.png',
    'air_humidity': 'assets/icons/humidity.png',
    'air_co2': 'assets/icons/co2.png',
    'air_tvoc': 'assets/icons/tvoc.png',
    'water_temperature': 'assets/icons/water-temperature.png',
    'water_ph': 'assets/icons/ph.png',
    'water_ec': 'assets/icons/ec.png',
    'water_tds': 'assets/icons/tds.png',
    'water_level': 'assets/icons/water-level.png',
  };

  static SfRangeValues forSensor(String sensorName) =>
      ranges[sensorName.toLowerCase()] ?? const SfRangeValues(0.0, 100.0);

  static String nameFor(String sensorName) =>
      displayNames[sensorName.toLowerCase()] ?? sensorName;

  static String unitFor(String sensorName) =>
      units[sensorName.toLowerCase()] ?? '';

  static String iconFor(String sensorName) =>
      icons[sensorName.toLowerCase()] ?? 'assets/icons/sensor.png';
}
