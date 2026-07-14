class LoginResponse {
  const LoginResponse({
    required this.accessToken,
    required this.username,
    required this.roles,
    required this.expiresAt,
  });

  final String accessToken;
  final String username;
  final List<String> roles;
  final DateTime? expiresAt;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    accessToken: json['accessToken'] as String,
    username: json['username'] as String? ?? '',
    roles: (json['roles'] as List<dynamic>? ?? const [])
        .map((role) => role.toString())
        .toList(growable: false),
    expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
  );
}
