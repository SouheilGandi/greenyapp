class AdminRoom {
  final String id;
  final String name;
  final String mode;

  const AdminRoom({required this.id, required this.name, required this.mode});

  factory AdminRoom.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'] ?? json['roomId'];

    return AdminRoom(
      id: _req(rawId, 'id'),
      name: _req(json['name'], 'name'),
      mode: _req(json['mode'], 'mode'),
    );
  }

  Map<String, dynamic> toCreateJson() => {'name': name, 'mode': mode};
}

//---------------------HELPERS------------------------------------
String _req(Object? v, String field) {
  final s = v?.toString().trim();
  if (s == null || s.isEmpty) {
    throw FormatException('Missing field: $field');
  }
  return s;
}
