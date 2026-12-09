class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.email = '',
    this.provider = 'phone',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String provider; // phone | google | apple
  final DateTime createdAt;

  AppUser copyWith({String? name, String? email}) => AppUser(
        id: id,
        name: name ?? this.name,
        phone: phone,
        email: email ?? this.email,
        provider: provider,
        createdAt: createdAt,
      );

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return parts.first.substring(0, 1) + parts[1].substring(0, 1);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'provider': provider,
        'at': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        name: j['name'] as String,
        phone: j['phone'] as String? ?? '',
        email: j['email'] as String? ?? '',
        provider: j['provider'] as String? ?? 'phone',
        createdAt: DateTime.parse(j['at'] as String),
      );
}

abstract class AuthRepository {
  bool get onboardingSeen;
  Future<void> setOnboardingSeen();
  String? get sessionUid;
  Future<void> setSession(String? uid);
  AppUser? findUser(String uid);
  Future<void> saveUser(AppUser user);
}
