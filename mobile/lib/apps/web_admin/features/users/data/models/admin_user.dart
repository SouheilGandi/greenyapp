class AdminUser {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? avatar;

  const AdminUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.avatar,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    return AdminUser(
      id: _req(rawId, '_id'),
      email: _req(json['email'], 'email').toLowerCase(),
      firstName: _opt(json['firstName']),
      lastName: _opt(json['lastName']),
      phoneNumber: _opt(json['phoneNumber']),
      avatar: _opt(json['avatar']),
    );
  }

  factory AdminUser.fromApiEnvelope(Map<String, dynamic> api) {
    final data = api['data'];
    final user = (api['user'] ?? (data is Map<String, dynamic> ? data : null));
    if (user is Map<String, dynamic>) {
      return AdminUser.fromJson(user);
    }

    return AdminUser.fromJson(api);
  }
}

//---------------------HELPERS------------------------------------
String _req(Object? v, String field) {
  final s = v?.toString().trim();
  if (s == null || s.isEmpty) {
    throw FormatException('Missing or empty required field: $field');
  }
  return s;
}

String? _opt(Object? v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}
