import '../../../core/config/app_config.dart';

/// One promotional push message (bilingual).
class OfferMessage {
  const OfferMessage(
      this.titleAr, this.titleEn, this.bodyAr, this.bodyEn, this.productId);
  final String titleAr, titleEn, bodyAr, bodyEn;

  /// Tapping the notification opens this product.
  final String productId;
  String get payload => 'product:$productId';
  String title(bool ar) => ar ? titleAr : titleEn;
  String body(bool ar) => ar ? bodyAr : bodyEn;
}

/// 100 promotional messages (20 products x 5 templates), generated once.
/// To use real texts later, replace [OfferPool.all] with your own list or an API.
class OfferPool {
  OfferPool._();

  static const _items = <(String, String, String)>[
    ('اللبن', 'Fresh milk', 'milk_juhayna'),
    ('البيض', 'Eggs', 'eggs_12'),
    ('الفراخ', 'Chicken', 'chicken_whole'),
    ('اللحمة', 'Beef', 'minced_beef'),
    ('الأرز', 'Rice', 'rice_egyptian'),
    ('زيت الطعام', 'Cooking oil', 'oil_sunflower'),
    ('الشاي', 'Tea', 'tea_alarousa'),
    ('القهوة', 'Coffee', 'coffee'),
    ('الموز', 'Bananas', 'banana'),
    ('الطماطم', 'Tomatoes', 'tomato'),
    ('الجبنة', 'Cheese', 'white_cheese'),
    ('الزبادي', 'Yogurt', 'yogurt'),
    ('العيش', 'Bread', 'fino'),
    ('المكرونة', 'Pasta', 'penne'),
    ('العصائر', 'Juices', 'juice_mango'),
    ('الشيبسي', 'Chips', 'chipsy_big'),
    ('الشوكولاتة', 'Chocolate', 'chocolate'),
    ('العسل', 'Honey', 'honey'),
    ('المشروبات الغازية', 'Soft drinks', 'cola'),
    ('السمك', 'Fish', 'tilapia'),
  ];

  static const _pcts = [10, 15, 20, 25, 30, 35, 40];

  static String _ar(num n) => n.toString().replaceAllMapped(
      RegExp(r'\d'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)));

  static final List<OfferMessage> all = _build();

  static List<OfferMessage> _build() {
    final out = <OfferMessage>[];
    final free = AppConfig.freeDeliveryThreshold.toInt();
    for (var i = 0; i < _items.length; i++) {
      final (ar, en, pid) = _items[i];
      final p = _pcts[i % _pcts.length];
      out.addAll([
        OfferMessage(
            'خصم ${_ar(p)}٪ على $ar 🔥',
            '$p% off $en 🔥',
            'الحق العرض النهاردة بس في Fresh Market.',
            'Grab the deal today only at Fresh Market.',
            pid),
        OfferMessage(
            '$ar بسعر مفاجأة 🎁',
            'Surprise price on $en 🎁',
            'اطلب دلوقتي ويوصلك في أقل من ساعة.',
            'Order now and get it in under an hour.',
            pid),
        OfferMessage(
            'اشتري ١ واحصل على ١ مجاناً: $ar',
            'Buy 1 get 1 free: $en',
            'عرض لفترة محدودة، الكمية قاربت تخلص.',
            'Limited time offer, stock is running low.',
            pid),
        OfferMessage(
            'توصيل مجاني مع $ar 🚚',
            'Free delivery with $en 🚚',
            'للطلبات فوق ${_ar(free)} ج.م داخل القاهرة.',
            'On orders above $free EGP inside Cairo.',
            pid),
        OfferMessage(
            'عرض الليلة: $ar بنص السعر ⚡',
            "Tonight's deal: $en half price ⚡",
            'متفوتش الفرصة قبل ما العرض يخلص.',
            "Don't miss it before the deal ends.",
            pid),
      ]);
    }
    return out; // 100
  }

  /// Picks a message for a given day + slot. The step 37 is coprime with 100,
  /// so no message repeats until all 100 were used.
  static OfferMessage pick(int epochDay, int slot) {
    final k = (epochDay * AppConfig.offerSlotsPerDay + slot) * 37;
    return all[k % all.length];
  }
}
