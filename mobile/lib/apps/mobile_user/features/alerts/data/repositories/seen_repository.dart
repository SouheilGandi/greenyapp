import 'package:shared_preferences/shared_preferences.dart';

class SeenRepository {
  final SharedPreferences _prefs;
  SeenRepository(this._prefs);

  String _key(String roomId, String sensorName) => 'seen:$roomId:$sensorName';

  Future<bool> isSeen(String roomId, String sensorName) async {
    final key = _key(roomId, sensorName);
    return _prefs.getBool(key) ?? false;
  }

  Future<void> setSeen(String roomId, String sensorName, bool seen) async {
    final key = _key(roomId, sensorName);
    if (seen) {
      await _prefs.setBool(key, true);
    } else {
      await _prefs.remove(key);
    }
  }

  Future<List<String>> allSeenKeys() async {
    return _prefs.getKeys().where((k) => k.startsWith('seen:')).toList();
  }
}
