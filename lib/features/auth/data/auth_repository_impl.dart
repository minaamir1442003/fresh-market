import '../../../core/services/storage_service.dart';
import '../domain/auth.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._s);
  final StorageService _s;

  @override
  bool get onboardingSeen => _s.getBool('onboarding_seen', global: true);

  @override
  Future<void> setOnboardingSeen() => _s.setBool('onboarding_seen', true, global: true);

  @override
  String? get sessionUid => _s.getString('session_uid', global: true);

  @override
  Future<void> setSession(String? uid) => uid == null
      ? _s.remove('session_uid', global: true)
      : _s.setString('session_uid', uid, global: true);

  List<AppUser> _all() =>
      _s.readList('users', global: true).map(AppUser.fromJson).toList();

  @override
  AppUser? findUser(String uid) {
    for (final u in _all()) {
      if (u.id == uid) return u;
    }
    return null;
  }

  @override
  Future<void> saveUser(AppUser user) {
    final list = _all().where((u) => u.id != user.id).toList()..add(user);
    return _s.writeJson('users', list.map((e) => e.toJson()).toList(), global: true);
  }
}
