/// Registered local Proniva user account with salted password hash.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? '',
      fullName: (json['fullName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      passwordHash: (json['passwordHash'] as String?) ?? '',
      salt: (json['salt'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

/// Result returned by login and registration operations.
class AuthResult {
  const AuthResult({
    required this.success,
    this.errorMessage,
    this.user,
  });

  final bool success;
  final String? errorMessage;
  final AuthUser? user;
}
