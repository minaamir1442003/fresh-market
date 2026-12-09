import '../../../core/config/app_config.dart';

class OrderItem {
  OrderItem({
    required this.productId,
    required this.nameAr,
    required this.nameEn,
    required this.unitAr,
    required this.unitEn,
    required this.qty,
    required this.lineTotal,
    this.option,
  });

  final String productId;
  final String nameAr, nameEn, unitAr, unitEn;
  final int qty;
  final double lineTotal;
  final double? option;

  String name(bool ar) => ar ? nameAr : nameEn;
  String unit(bool ar) => ar ? unitAr : unitEn;
  String get image => 'assets/images/products/$productId.png';

  Map<String, dynamic> toJson() => {
        'p': productId,
        'na': nameAr,
        'ne': nameEn,
        'ua': unitAr,
        'ue': unitEn,
        'q': qty,
        't': lineTotal,
        'o': option,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: j['p'] as String,
        nameAr: j['na'] as String,
        nameEn: j['ne'] as String,
        unitAr: j['ua'] as String,
        unitEn: j['ue'] as String,
        qty: j['q'] as int,
        lineTotal: (j['t'] as num).toDouble(),
        option: (j['o'] as num?)?.toDouble(),
      );
}

enum OrderPhase { scheduled, active, delivered, cancelled }

class AppOrder {
  AppOrder({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.paymentId,
    required this.addressAr,
    required this.addressEn,
    required this.lat,
    required this.lng,
    this.paymentNote = '',
    this.scheduledAt,
    this.slotAr = '',
    this.slotEn = '',
    this.note = '',
    this.couponCode,
    this.courierIdx = 0,
    this.cancelled = false,
    this.forcedDelivered = false,
    this.rating,
    this.ratingComment = '',
    this.notifiedStage = 0,
  });

  final String id;
  final DateTime createdAt;
  final List<OrderItem> items;
  final double subtotal, discount, deliveryFee, total;
  final String paymentId; // cash | card | wallet
  final String paymentNote;
  final String addressAr, addressEn;
  final double lat, lng;
  final DateTime? scheduledAt;
  final String slotAr, slotEn;
  final String note;
  final String? couponCode;
  final int courierIdx;
  bool cancelled;
  final bool forcedDelivered;
  int? rating;
  String ratingComment;
  int notifiedStage;

  String address(bool ar) => ar ? addressAr : addressEn;
  String slot(bool ar) => ar ? slotAr : slotEn;
  bool get scheduled => scheduledAt != null;
  int get itemCount => items.fold(0, (a, i) => a + i.qty);

  /// Preparation starts 2 minutes before a scheduled slot, right away otherwise.
  DateTime get simStart =>
      scheduledAt != null ? scheduledAt!.subtract(const Duration(minutes: 2)) : createdAt;

  int _elapsed(DateTime now) => now.difference(simStart).inSeconds;

  OrderPhase phase(DateTime now) {
    if (cancelled) return OrderPhase.cancelled;
    if (forcedDelivered) return OrderPhase.delivered;
    final e = _elapsed(now);
    if (e < 0) return OrderPhase.scheduled;
    if (e >= AppConfig.stageStarts.last) return OrderPhase.delivered;
    return OrderPhase.active;
  }

  bool isOngoing(DateTime now) {
    final p = phase(now);
    return p == OrderPhase.active || p == OrderPhase.scheduled;
  }

  /// 0..5 (see AppConfig.stageStarts)
  int stage(DateTime now) {
    if (forcedDelivered) return AppConfig.stageStarts.length - 1;
    final e = _elapsed(now);
    for (var i = AppConfig.stageStarts.length - 1; i >= 0; i--) {
      if (e >= AppConfig.stageStarts[i]) return i;
    }
    return 0;
  }

  DateTime stageTime(int stage) =>
      simStart.add(Duration(seconds: AppConfig.stageStarts[stage]));

  /// Demo clock: 120 simulated seconds = 12 "minutes" on screen.
  int etaMinutes(DateTime now) {
    final remaining = AppConfig.stageStarts.last - _elapsed(now);
    if (remaining <= 0) return 0;
    return (remaining / 10).ceil();
  }

  /// 0..1 progress of the courier between pick-up (stage 3) and the door (stage 5).
  double courierProgress(DateTime now) {
    final e = _elapsed(now).toDouble();
    final a = AppConfig.stageStarts[3].toDouble();
    final b = AppConfig.stageStarts[5].toDouble();
    return ((e - a) / (b - a)).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': createdAt.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'sub': subtotal,
        'disc': discount,
        'fee': deliveryFee,
        'total': total,
        'pay': paymentId,
        'payNote': paymentNote,
        'aa': addressAr,
        'ae': addressEn,
        'lat': lat,
        'lng': lng,
        'sched': scheduledAt?.toIso8601String(),
        'sla': slotAr,
        'sle': slotEn,
        'note': note,
        'coupon': couponCode,
        'courier': courierIdx,
        'cancelled': cancelled,
        'forced': forcedDelivered,
        'rating': rating,
        'rc': ratingComment,
        'ns': notifiedStage,
      };

  factory AppOrder.fromJson(Map<String, dynamic> j) => AppOrder(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['at'] as String),
        items: (j['items'] as List)
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotal: (j['sub'] as num).toDouble(),
        discount: (j['disc'] as num).toDouble(),
        deliveryFee: (j['fee'] as num).toDouble(),
        total: (j['total'] as num).toDouble(),
        paymentId: j['pay'] as String,
        paymentNote: j['payNote'] as String? ?? '',
        addressAr: j['aa'] as String,
        addressEn: j['ae'] as String,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        scheduledAt: j['sched'] == null ? null : DateTime.parse(j['sched'] as String),
        slotAr: j['sla'] as String? ?? '',
        slotEn: j['sle'] as String? ?? '',
        note: j['note'] as String? ?? '',
        couponCode: j['coupon'] as String?,
        courierIdx: j['courier'] as int? ?? 0,
        cancelled: j['cancelled'] as bool? ?? false,
        forcedDelivered: j['forced'] as bool? ?? false,
        rating: j['rating'] as int?,
        ratingComment: j['rc'] as String? ?? '',
        notifiedStage: j['ns'] as int? ?? 0,
      );
}

class Courier {
  const Courier(this.nameAr, this.nameEn, this.rating, this.phone);
  final String nameAr, nameEn;
  final double rating;
  final String phone;
  String name(bool ar) => ar ? nameAr : nameEn;

  static const all = [
    Courier('محمد إبراهيم', 'Mohamed Ibrahim', 4.9, '+201001234567'),
    Courier('أحمد السيد', 'Ahmed El Sayed', 4.8, '+201112345678'),
    Courier('كريم حسن', 'Karim Hassan', 4.9, '+201223456789'),
  ];
}

abstract class OrdersRepository {
  List<AppOrder> load();
  Future<void> save(List<AppOrder> orders);
  int nextSeq();
}
