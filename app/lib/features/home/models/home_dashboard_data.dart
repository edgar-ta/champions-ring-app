class HomeDashboardData {
  final String name;
  final String lastName;
  final String email;

  const HomeDashboardData({
    required this.name,
    required this.lastName,
    required this.email,
  });

  factory HomeDashboardData.fromFirestore({
    required Map<String, dynamic> client,
  }) {
    return HomeDashboardData(
      name: _readRequiredString(client, 'name'),
      lastName: _readRequiredString(client, 'lastName'),
      email: _readRequiredString(client, 'email'),
    );
  }

  static String _readRequiredString(Map<String, dynamic> data, String field) {
    final value = data[field];
    if (value is! String) {
      throw FormatException('El campo "$field" debe ser texto.');
    }
    return value;
  }
}
