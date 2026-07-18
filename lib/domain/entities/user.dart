class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;

  const User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
  });
}
