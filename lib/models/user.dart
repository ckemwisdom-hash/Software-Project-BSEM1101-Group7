enum Role { admin, collector }

class User {
  final String username;
  final String password; // Prototype only. The final app uses Supabase Auth.
  final String fullName;
  final Role role;

  User(this.username, this.password, this.fullName, this.role);

  bool get isAdmin => role == Role.admin;
  String get roleLabel => isAdmin ? 'Revenue Manager' : 'Revenue Collector';
}
