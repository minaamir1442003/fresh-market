const Map<String, (String, String)> stringsScreens = {
  // ── categories / category / search
  'all_in_one_place': (
    'كل منتجاتك المفضلة في مكان واحد',
    'All your favourites in one place'
  ),
  'search_category_hint': (
    'ابحث عن قسم، خضار، ألبان، سناكس...',
    'Search a category, vegetables, dairy, snacks...'
  ),
  'limited_offer': ('عرض ترويجي', 'Promo'),
  'first_order_10': ('خصم ١٠٪ على أول طلب', '10% off your first order'),
  'use_code': ('استخدم كود التخفيض', 'Use code'),
  'trending_now': ('الأكثر بحثاً الآن', 'Trending now'),
  'all_main_cats': ('كل الأقسام الرئيسية ({n})', 'All categories ({n})'),
  'weekly_offers': ('عروض التوفير الأسبوعية', 'Weekly saving offers'),
  'browse_exclusive': (
    'تصفح كل التخفيضات الحصرية',
    'Browse all exclusive deals'
  ),
  'over_30_special': (
    'أكثر من ٣٠ صنف بأسعار خاصة',
    '30+ items at special prices'
  ),
  'all_n': ('الكل ({n})', 'All ({n})'),
  'offers_only': ('العروض فقط', 'Offers only'),
  'fresh_daily_only': ('طازج يومياً', 'Fresh daily'),
  'sort_low': ('الأرخص أولاً', 'Price: low to high'),
  'sort_high': ('الأغلى أولاً', 'Price: high to low'),
  'no_results': ('مفيش نتائج', 'No results'),
  'no_results_sub': (
    'جرب كلمة تانية أو تصفح الأقسام',
    'Try another word or browse categories'
  ),
  'results_n': ('{n} نتيجة', '{n} results'),
  'recent_searches': ('بحثت عنها مؤخراً', 'Recent searches'),
  'clear_history': ('مسح السجل', 'Clear history'),
  'most_searched': ('الأكثر طلباً وبحثاً اليوم', 'Most searched today'),
  'browse_fav_cats': ('تصفح بالأقسام المفضلة', 'Browse popular categories'),

  // ── offers
  'deals_title': ('صفقات لا تفوتك اليوم!', "Today's can't-miss deals!"),
  'mega_savings': ('مهرجان التوفير', 'Mega savings'),
  'deals_end_in': ('تنتهي هذه الصفقات بعد:', 'Deals end in:'),
  'buy1get1': ('اشتري ١ واحصل على ١ مجانا', 'Buy 1 get 1 free'),
  'instant_gift': ('هدية فورية', 'Instant gift'),
  'bogo_badge': ('١ + ١ مجاناً', '1 + 1 free'),
  'bogo_desc': (
    'الثانية مجانية بالكامل عند الإضافة',
    'The second one is free when you add it'
  ),
  'super_bundles': ('باقات التوفير السوبر', 'Super saving bundles'),
  'save_up_to_pct': ('توفير حتى {p}٪', 'Save up to {p}%'),
  'half_price': ('صفقات بنصف السعر', 'Half-price deals'),
  'limited_qty': ('الكميات محدودة جداً', 'Very limited quantities'),
  // Offers are NOT free delivery: each package takes a fixed amount off the delivery fee.
  'delivery_discount': ('خصم التوصيل', 'Delivery discount'),
  'offers_delivery_disc': (
    'خصم على التوصيل لطلبات العروض!',
    'Delivery discount on offer orders!'
  ),
  'offers_delivery_disc_sub': (
    'وفّر من {a} لـ {b} ج.م على رسوم التوصيل حسب العرض',
    'Save EGP {a} to {b} on the delivery fee depending on the offer'
  ),
  'bundle_view_details': ('عرض التفاصيل', 'View details'),
  'bundle_details': ('تفاصيل العرض', 'Offer details'),
  'bundle_not_found': (
    'العرض ده مش متاح دلوقتي',
    'This offer is not available right now'
  ),
  'bundle_contents': ('محتوى العرض', "What's inside"),
  'bundle_sealed_title': ('باقة متكاملة', 'Sealed package'),
  'bundle_sealed_note': (
    'الباقة بتتباع كاملة زي ما هي، مينفعش تزود أو تنقص منتجات منها. تقدر تطلبها أكتر من مرة.',
    'The package is sold as one unit: products inside cannot be added or removed. You can order it more than once.'
  ),
  'bundle_delivery_disc': ('خصم {a} على التوصيل', '{a} off delivery'),
  'bundle_delivery_disc_sub': (
    'العروض مش توصيل مجاني، لكن بتاخد خصم ثابت على رسوم التوصيل',
    'Offers do not include free delivery, but they take a fixed amount off the delivery fee'
  ),
  'bundle_items_value': ('سعر المنتجات منفردة', 'Products priced separately'),
  'bundle_price': ('سعر الباقة', 'Package price'),
  'bundle_counter_hint': (
    'زوّد العدد وهتتضاف الباقة للسلة على طول',
    'Tap + and the package is added to your cart instantly'
  ),
  'bundle_cart_total': ('إجمالي {n} باقة', 'Total for {n} package(s)'),
  'bundle_pill': ('باقة', 'Package'),
  'bundle_n_packages': ('{n} باقات', '{n} packages'),
  'qty_hint': (
    'زوّد العدد وهيتضاف للسلة على طول',
    'Tap + and it is added to your cart instantly'
  ),
  'counter_add': ('أضف', 'Add'),
  'stock_limit': (
    'لا توجد كمية أخرى متاحة من هذا المنتج',
    'No more quantity available for this product'
  ),
  'choose_pack': ('اختر العبوة والكمية', 'Choose pack & quantity'),
  'pack_pieces': ('{n} قطعة', '{n} pieces'),
  'per_piece_price': ('{p} للقطعة', '{p} per piece'),
  'price_per_kg': ('{p} للكيلو', '{p} per kg'),
  'bundle_max_reached': (
    'أقصى عدد من نفس العرض {n} باقات في الطلب الواحد',
    'You can order at most {n} of the same offer'
  ),
  'max_qty_reached': (
    'أقصى كمية من المنتج ده {n} وحدات',
    'Maximum {n} units of this product'
  ),

  // ── cart
  'my_cart': ('سلتي', 'My cart'),
  'n_in_cart': ('{n} منتجات في سلتك', '{n} items in your cart'),
  'share_cart': ('شارك السلة', 'Share cart'),
  'cart_copied': ('تم نسخ السلة', 'Cart copied'),
  'cart_empty': ('سلتك فاضية', 'Your cart is empty'),
  'cart_empty_sub': (
    'ابدأ بإضافة منتجات طازجة لسلتك',
    'Start adding fresh products to your cart'
  ),
  'start_shopping': ('ابدأ التسوق', 'Start shopping'),
  'free_left': (
    'فاضل {a} على التوصيل المجاني!',
    '{a} away from free delivery!'
  ),
  'min_order_note': ('الحد الأدنى للطلب {a}', 'Minimum order {a}'),
  'min_order_err': ('الطلب أقل من الحد الأدنى', 'Order is below the minimum'),
  'cart_products': ('المنتجات في السلة', 'Items in cart'),
  'swipe_to_delete': ('(اسحب للحذف)', '(swipe to delete)'),
  'removed_from_cart': ('تم الحذف من السلة', 'Removed from cart'),
  'family_applied': ('خصم العيلة ١٠٪ ✓', 'Family 10% ✓'),
  'if_unavailable': ('لو مش متوفر:', 'If unavailable:'),
  'sub_replace': ('استبدله بصنف مشابه', 'Replace with similar'),
  'sub_call': ('تواصل معي هاتفياً أولاً', 'Call me first'),
  'sub_remove': ('احذفه من الطلب مباشرة', 'Remove from order'),
  'have_coupon': (
    'هل لديك كود خصم أو كوبون؟',
    'Have a discount code or coupon?'
  ),
  'coupon_hint': ('اكتب الكود هنا', 'Enter code'),
  'coupon_applied': ('تم تفعيل الكوبون ✓', 'Coupon applied ✓'),
  'coupon_saved': (
    'تم تفعيل كود الخصم (وفرت {a})',
    'Code applied (you saved {a})'
  ),
  'coupon_invalid': ('الكود غير صحيح أو منتهي', 'Invalid or expired code'),
  'coupon_min': (
    'الكود يحتاج طلب بقيمة {a} على الأقل',
    'This code needs an order of at least {a}'
  ),
  'invoice_summary': ('ملخص الفاتورة', 'Invoice summary'),
  'subtotal_n': ('المجموع الفرعي ({n} أصناف)', 'Subtotal ({n} items)'),
  'bundle_discount': ('خصم الباقات', 'Bundle savings'),
  'coupon_discount': ('خصم الكوبون', 'Coupon discount'),
  'fee_pill': ('توصيل {a}', 'Delivery {a}'),
  'delivery_fee': ('رسوم التوصيل', 'Delivery fee'),
  'vat': ('ضريبة القيمة المضافة', 'VAT'),
  'total_to_pay': ('المبلغ الإجمالي للدفع:', 'Total to pay:'),
  'vat_included': ('شامل الضريبة والتوصيل', 'Includes tax and delivery'),
  'checkout_cta': (
    'اضغط هنا لإتمام الشراء ومتابعة الطلب',
    'Tap here to checkout & continue'
  ),
  'n_items': ('{n} منتجات', '{n} items'),
  'view_cart': ('عرض السلة', 'View cart'),

  // ── checkout
  'checkout': ('إتمام الطلب', 'Checkout'),
  'review_order': (
    'راجع طلبك قبل التأكيد',
    'Review your order before confirming'
  ),
  'delivery_address': ('عنوان التوصيل', 'Delivery address'),
  'choose_address': ('اختر عنوان التوصيل', 'Choose a delivery address'),
  'delivery_time': ('موعد التوصيل', 'Delivery time'),
  'choose_slot': ('اختر ميعاد التوصيل', 'Pick a delivery slot'),
  'payment_method': ('طريقة الدفع', 'Payment method'),
  'pay_cash': ('الدفع نقداً عند الاستلام', 'Cash on delivery'),
  'pay_cash_sub': (
    'ادفع للمندوب عند وصول طلبك',
    'Pay the courier when your order arrives'
  ),
  'pay_card': ('بطاقة بنكية', 'Bank card'),
  'pay_wallet': ('محفظة إلكترونية', 'E-wallet'),
  'add_card_sub': ('أضف بطاقة فيزا أو ماستركارد', 'Add a Visa or Mastercard'),
  'add_wallet_sub': ('أضف رقم محفظتك', 'Add your wallet number'),
  'pay_cash_short': ('كاش', 'Cash'),
  'pay_card_short': ('بطاقة', 'Card'),
  'pay_wallet_short': ('محفظة', 'Wallet'),
  'order_items_n': ('محتويات الطلب ({n})', 'Order items ({n})'),
  'order_note': ('ملاحظات الطلب', 'Order notes'),
  'order_note_hint': (
    'مثال: اتصل بي قبل الوصول',
    'e.g. Call me before arriving'
  ),
  'place_order': ('تأكيد الطلب', 'Place order'),

  // ── success
  'order_received': ('تم استلام طلبك بنجاح!', 'Order received!'),
  'order_received_sub': (
    'فريق فريش بدأ يجهز منتجاتك الطازجة بكل حب وعناية، وهتوصلك في المعاد المحدد.',
    'The Fresh team is preparing your items with care and they will reach you on time.'
  ),
  'order_no': ('رقم الطلب', 'Order no.'),
  'order_summary': ('ملخص الطلب', 'Order summary'),
  'status_preparing': ('قيد التجهيز', 'Preparing'),
  'items_count': ('عدد الأصناف:', 'Items:'),
  'n_fresh': ('{n} منتجات طازجة', '{n} fresh products'),
  'total_amount': ('المبلغ الإجمالي:', 'Total amount:'),
  'track_live': ('تتبع مسار الطلب المباشر', 'Track order live'),
  'back_home': ('العودة للصفحة الرئيسية', 'Back to home'),

  // ── orders
  'orders_sub': (
    'متابعة شحناتك الحالية وسجل الفواتير',
    'Follow your orders and invoice history'
  ),
  'current_orders': ('الطلبات الحالية', 'Current'),
  'past_orders': ('الطلبات السابقة', 'Past'),
  'no_current_orders': ('مفيش طلبات حالية', 'No current orders'),
  'no_past_orders': ('مفيش طلبات سابقة', 'No past orders'),
  'no_orders_sub': (
    'اطلب دلوقتي وتابع طلبك لحظة بلحظة',
    'Order now and track it live'
  ),
  'order_on_way': (
    'طلبك رقم #{id} في الطريق',
    'Your order #{id} is on the way'
  ),
  'courier_arrives': (
    'المندوب يصلك خلال {n} دقيقة تقريباً',
    'Courier arrives in about {n} min'
  ),
  'track_now': ('تتبع لايف', 'Track live'),
  'status_scheduled': ('مجدول', 'Scheduled'),
  'status_stage_0': ('تم الاستلام', 'Received'),
  'status_stage_1': ('جاري التجهيز', 'Preparing'),
  'status_stage_2': ('تم التغليف', 'Packed'),
  'status_stage_3': ('المندوب استلم الطلب', 'Courier picked up'),
  'status_stage_4': ('في الطريق للتوصيل', 'On the way'),
  'status_stage_5': ('تم التوصيل', 'Delivered'),
  'status_delivered': ('تم التوصيل', 'Delivered'),
  'status_cancelled': ('ملغي', 'Cancelled'),
  'arrival_in': ('الوصول خلال {n} د', 'Arrives in {n} min'),
  'shipment_contents': (
    'محتويات الشحنة ({n} أصناف):',
    'Shipment contents ({n} items):'
  ),
  'invoice_total': ('إجمالي الفاتورة المطلوبة', 'Invoice total'),
  'view_invoice': ('عرض الفاتورة', 'View invoice'),
  'invoice': ('الفاتورة', 'Invoice'),
  'track_courier': ('تتبع المندوب', 'Track courier'),
  'completed_orders': ('الطلبات السابقة المكتملة', 'Completed orders'),
  'refund_note': (
    'تم استرداد {a} بالكامل إلى محفظتك',
    '{a} was fully refunded to your wallet'
  ),
  'rate': ('تقييم', 'Rate'),
  'rate_order': ('قيّم طلبك', 'Rate your order'),
  'edit_rating': ('تعديل التقييم', 'Edit rating'),
  'rate_hint': ('اكتب تعليقك (اختياري)', 'Write a comment (optional)'),
  'thanks_rating': ('شكراً على تقييمك 💗', 'Thanks for your rating 💗'),
  'order_details': ('تفاصيل الطلب', 'Order details'),
  'cancel_order': ('إلغاء الطلب', 'Cancel order'),
  'cancel_confirm': (
    'هل أنت متأكد من إلغاء هذا الطلب؟ سيتم رد المبلغ بالكامل.',
    'Cancel this order? You will be fully refunded.'
  ),
  'yes_cancel': ('نعم، إلغاء', 'Yes, cancel'),
  'no_keep': ('لا، استمر', 'No, keep it'),
  'need_help_order': (
    'محتاج مساعدة في هذا الطلب؟',
    'Need help with this order?'
  ),

  // ── tracking
  'track_order': ('تتبع الطلب', 'Track order'),
  'live_tracking': ('تتبع مباشر للطلب', 'Live order tracking'),
  'captain': ('كابتن', 'Captain'),
  'eta_title': ('موعد الوصول التقديري', 'Estimated arrival'),
  'arrives_in': ('الوصول خلال {n} دقيقة', 'Arrives in {n} minutes'),
  'on_your_way': ('في الطريق إليك', 'On the way to you'),
  'preparing_short': ('جاري التجهيز', 'Preparing'),
  'courier_role': ('مندوب فريش سوبرماركت', 'Fresh Supermarket courier'),
  'chat_soon': ('الدردشة قريباً', 'Chat coming soon'),
  'chat_soon_sub': (
    'تقدر تتصل بالمندوب مباشرة الآن',
    'You can call the courier directly for now'
  ),
  'calling_courier': ('جاري الاتصال بـ {n}...', 'Calling {n}...'),
  'calling_courier_sub': (
    'الكابتن في طريقه إليك',
    'Your courier is on the way'
  ),
  'cannot_call': ('تعذر فتح تطبيق الاتصال', 'Could not open the phone app'),
  'stages_title': ('مراحل تجهيز وتوصيل طلبك:', 'Your order progress:'),
  'tl_0': ('تم استلام الطلب', 'Order received'),
  'tl_0_s': ('تم تأكيد الطلب بنجاح في النظام', 'Your order was confirmed'),
  'tl_1': ('جاري التجهيز', 'Preparing'),
  'tl_1_s': (
    'اختيار المنتجات الطازجة من الأرفف',
    'Picking fresh products from the shelves'
  ),
  'tl_2': ('تم التغليف', 'Packed'),
  'tl_2_s': ('تغليف آمن ومحكم في شنط فريش', 'Securely packed in Fresh bags'),
  'tl_3': ('المندوب استلم الطلب', 'Courier picked up'),
  'tl_3_s': (
    'الكابتن استلم شحنتك من الفرع',
    'The captain picked up your order'
  ),
  'tl_4': ('المندوب في الطريق إليك', 'Courier on the way'),
  'tl_4_s': ('يقترب من عنوانك', 'Getting close to your address'),
  'tl_5': ('تم التوصيل', 'Delivered'),
  'tl_5_s': ('استلام الطلب عند باب منزلك', 'Receive your order at your door'),
  'support_help': ('خدمة العملاء (مساعدة)', 'Customer support (help)'),
  'invoice_details': ('تفاصيل الفاتورة', 'Invoice details'),

  // ── order notifications
  'n_stage_0_t': ('تم استلام طلبك ✅', 'Order received ✅'),
  'n_stage_0_b': (
    'طلبك #{id} وصلنا وهنبدأ تجهيزه حالاً',
    'We got your order #{id} and are starting now'
  ),
  'n_stage_1_t': ('جاري تجهيز طلبك 🧺', 'Preparing your order 🧺'),
  'n_stage_1_b': (
    'بنختار أطزج المنتجات لطلبك #{id}',
    'Picking the freshest items for order #{id}'
  ),
  'n_stage_2_t': ('تم تغليف طلبك 📦', 'Your order is packed 📦'),
  'n_stage_2_b': (
    'طلبك #{id} جاهز ومغلف وفي انتظار المندوب',
    'Order #{id} is packed and waiting for the courier'
  ),
  'n_stage_3_t': ('المندوب استلم طلبك 🛵', 'Courier picked up your order 🛵'),
  'n_stage_3_b': (
    'الكابتن استلم طلبك #{id} من الفرع',
    'The captain picked up order #{id}'
  ),
  'n_stage_4_t': ('طلبك في الطريق إليك 🚀', 'Your order is on the way 🚀'),
  'n_stage_4_b': (
    'المندوب في الطريق بطلبك #{id}، تابعه على الخريطة',
    'Courier is on the way with #{id}. Follow on the map'
  ),
  'n_stage_5_t': ('تم توصيل طلبك 🎉', 'Order delivered 🎉'),
  'n_stage_5_b': (
    'بالهنا والشفا! هديتك جاهزة، اخربش واكسب نقاط · طلب #{id}',
    'Enjoy! Your gift is ready, scratch & win points · order #{id}'
  ),
  'n_cancel_t': ('تم إلغاء الطلب', 'Order cancelled'),
  'n_cancel_b': (
    'تم إلغاء طلبك #{id} وسيتم رد المبلغ',
    'Order #{id} was cancelled and will be refunded'
  ),
  // ── sub-categories & brands
  'top_ordered': ('المنتجات الأكثر طلباً', 'Most ordered products'),
  'brands': ('الشركات', 'Brands'),
  'all_brands': ('كل الشركات', 'All brands'),
  'products_found': ('يوجد {n} منتج', '{n} products found'),
};
