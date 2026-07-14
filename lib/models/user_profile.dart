class UserProfile {
  final String name;
  final String email;
  final String avatarAsset;
  final bool notificationsEnabled;

  const UserProfile({
    required this.name,
    required this.email,
    this.avatarAsset = 'assets/images/profile.jpg',
    this.notificationsEnabled = true,
  });

  static const defaultProfile = UserProfile(
    name: 'Abik',
    email: 'maharjanebik061@gmail.com',
  );

  UserProfile copyWith({
    String? name,
    String? email,
    String? avatarAsset,
    bool? notificationsEnabled,
  }) => UserProfile(
    name: name ?? this.name,
    email: email ?? this.email,
    avatarAsset: avatarAsset ?? this.avatarAsset,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'avatarAsset': avatarAsset,
    'notificationsEnabled': notificationsEnabled,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String,
    email: json['email'] as String,
    avatarAsset:
        json['avatarAsset'] as String? ?? 'assets/images/profile.jpg',
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
  );
}
