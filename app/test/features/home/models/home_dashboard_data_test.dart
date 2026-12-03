import 'package:champions_ring_app/features/home/models/home_dashboard_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeDashboardData.fromFirestore', () {
    final client = {
      'name': 'Ana',
      'lastName': 'López',
      'email': 'ana@example.com',
    };

    test('maps client fields from the current schema', () {
      final data = HomeDashboardData.fromFirestore(client: client);

      expect(data.name, 'Ana');
      expect(data.lastName, 'López');
      expect(data.email, 'ana@example.com');
    });
  });
}
