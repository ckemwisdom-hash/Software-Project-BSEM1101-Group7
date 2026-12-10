enum Role { admin, collector }

class User {
  final String? id;
  final String username;
  final String email;
  final String password; // Used in local Demo Mode only.
  final String fullName;
  final Role role;
  final String? phone;
  final int? wardAssigned;

  User(
    this.username,
    this.password,
    this.fullName,
    this.role, {
    this.id,
    String? email,
    this.phone,
    this.wardAssigned,
  }) : email = email ?? '$username@fcc.gov.sl';

  factory User.fromProfileMap(Map<String, dynamic> map) {
    final roleStr = (map['role'] as String?) ?? 'collector';
    return User(
      (map['username'] as String?) ?? 'user',
      '',
      (map['full_name'] as String?) ?? 'Staff Member',
      roleStr == 'admin' ? Role.admin : Role.collector,
      id: map['id'] as String?,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      wardAssigned: map['ward_assigned'] as int?,
    );
  }

  bool get isAdmin => role == Role.admin;
  String get roleLabel => isAdmin ? 'Revenue Manager' : 'Revenue Collector';
}
