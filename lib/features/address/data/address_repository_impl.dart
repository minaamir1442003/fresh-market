import '../../../core/services/storage_service.dart';
import '../domain/address.dart';

class AddressRepositoryImpl implements AddressRepository {
  AddressRepositoryImpl(this._s);
  final StorageService _s;

  @override
  List<Address> load() => _s.readList('addresses').map(Address.fromJson).toList();

  @override
  String? loadDefaultId() => _s.getString('default_address');

  @override
  Future<void> save(List<Address> list, String? defaultId) async {
    await _s.writeJson('addresses', list.map((e) => e.toJson()).toList());
    if (defaultId == null) {
      await _s.remove('default_address');
    } else {
      await _s.setString('default_address', defaultId);
    }
  }
}
