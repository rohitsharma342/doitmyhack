class User {
  final String id;
  String name;
  String email;
  String profileImageUrl;
  bool emailNotifications;
  bool pushNotifications;
  bool smsNotifications;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.profileImageUrl = '',
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.smsNotifications = false,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImageUrl,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
    );
  }
}