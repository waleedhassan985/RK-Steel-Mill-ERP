class AuthPermission {
  const AuthPermission({required this.code, required this.name});

  factory AuthPermission.fromJson(Map<String, dynamic> json) {
    return AuthPermission(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }

  final String code;
  final String name;
}

class AuthRole {
  const AuthRole({required this.code, required this.name, required this.permissions});

  factory AuthRole.fromJson(Map<String, dynamic> json) {
    return AuthRole(
      code: json['code'] as String,
      name: json['name'] as String,
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .map((item) => AuthPermission.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final String code;
  final String name;
  final List<AuthPermission> permissions;
}

class AuthUser {
  const AuthUser({required this.id, required this.username, required this.fullName, required this.isActive, required this.roles});

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      username: json['username'] as String,
      fullName: json['full_name'] as String?,
      isActive: json['is_active'] as bool? ?? false,
      roles: (json['roles'] as List<dynamic>? ?? const [])
          .map((item) => AuthRole.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final String id;
  final String username;
  final String? fullName;
  final bool isActive;
  final List<AuthRole> roles;
}

class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.sessionId,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      tokenType: json['token_type'] as String? ?? 'bearer',
      expiresIn: json['expires_in'] as int? ?? 0,
      sessionId: json['session_id'] as String,
    );
  }

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final String sessionId;
}

class AuthSession {
  const AuthSession({required this.user, required this.tokens});

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
      tokens: AuthTokens.fromJson(json),
    );
  }

  final AuthUser user;
  final AuthTokens tokens;
}
