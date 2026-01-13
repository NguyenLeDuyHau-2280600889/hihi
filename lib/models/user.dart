enum UserRole { customer, manager, admin }

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final bool isBanned;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.isBanned = false,
  });
}
