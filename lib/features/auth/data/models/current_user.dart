class CurrentUser {
  const CurrentUser({required this.username, required this.roles});

  final String username;
  final List<String> roles;

  String get displayRole =>
      roles.isEmpty
          ? 'USER'
          : roles.first.replaceFirst('ROLE_', '').replaceAll('_', ' ');

  factory CurrentUser.fromJson(Map<String, dynamic> json) => CurrentUser(
    username: json['username'] as String? ?? '',
    roles: (json['roles'] as List<dynamic>? ?? const [])
        .map((role) => role.toString())
        .toList(growable: false),
  );
}
