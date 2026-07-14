import 'package:flutter_test/flutter_test.dart';
import 'package:tracking_driver/features/auth/data/models/login_response.dart';

void main() {
  test('parses the backend login response contract', () {
    final response = LoginResponse.fromJson({
      'accessToken': 'token',
      'username': 'driver',
      'roles': ['ROLE_USER'],
      'expiresAt': '2026-07-14T12:00:00Z',
    });

    expect(response.accessToken, 'token');
    expect(response.username, 'driver');
    expect(response.roles, ['ROLE_USER']);
    expect(response.expiresAt, DateTime.utc(2026, 7, 14, 12));
  });
}
