import '../../../core/services/storage_service.dart';
import '../domain/order.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(this._s);
  final StorageService _s;

  @override
  List<AppOrder> load() => _s.readList('orders').map(AppOrder.fromJson).toList();

  @override
  Future<void> save(List<AppOrder> orders) =>
      _s.writeJson('orders', orders.map((e) => e.toJson()).toList());

  @override
  int nextSeq() {
    final n = int.tryParse(_s.getString('order_seq') ?? '') ?? 8941;
    final next = n + 1;
    _s.setString('order_seq', '$next');
    return next;
  }
}
