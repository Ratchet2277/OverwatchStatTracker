class AuthConfig {
  const AuthConfig({
    required this.localEnabled,
    required this.registrationEnabled,
    required this.oidcEnabled,
    required this.oidcDisplayName,
  });

  final bool localEnabled;
  final bool registrationEnabled;
  final bool oidcEnabled;
  final String? oidcDisplayName;

  factory AuthConfig.fromJson(Map<String, dynamic> json) => AuthConfig(
        localEnabled: json['localEnabled'] as bool? ?? false,
        registrationEnabled: json['registrationEnabled'] as bool? ?? false,
        oidcEnabled: json['oidcEnabled'] as bool? ?? false,
        oidcDisplayName: json['oidcDisplayName'] as String?,
      );
}

class TokenPair {
  const TokenPair({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  factory TokenPair.fromJson(Map<String, dynamic> json) => TokenPair(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String),
      );
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.roles,
  });

  final String id;
  final String email;
  final String? displayName;
  final List<String> roles;

  bool get isAdmin => roles.contains('Admin');

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        email: json['email'] as String,
        displayName: json['displayName'] as String?,
        roles: (json['roles'] as List<dynamic>? ?? const []).cast<String>(),
      );
}