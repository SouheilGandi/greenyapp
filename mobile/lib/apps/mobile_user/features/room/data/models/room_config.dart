class RoomConfig {
  /// null => treat as “all enabled” (back-compat)
  final Set<String>? enabledSensors;

  /// null => treat as “all enabled” (back-compat)
  final Set<String>? enabledActions;

  const RoomConfig({this.enabledSensors, this.enabledActions});

  factory RoomConfig.fromMap(Map<dynamic, dynamic> raw) {
    Set<String>? toSet(dynamic v) {
      if (v == null) return null;

      // Case 1: List ["air_humidity","water_ph",...]
      if (v is List) {
        return v.where((e) => e != null).map((e) => e.toString()).toSet();
      }

      // Case 2: Map {"air_humidity": "", "water_ph": ""}  ← YOUR CURRENT SHAPE
      if (v is Map) {
        // take the keys as enabled items
        return Map<dynamic, dynamic>.from(
          v,
        ).keys.map((k) => k.toString()).toSet();
      }

      // Anything else → ignore (treat missing)
      return null;
    }

    return RoomConfig(
      enabledSensors: toSet(raw['enabledSensors']),
      enabledActions: toSet(raw['enabledActions']),
    );
  }

  /// Missing config => allow everything
  static const RoomConfig allEnabled = RoomConfig(
    enabledSensors: null,
    enabledActions: null,
  );
}
