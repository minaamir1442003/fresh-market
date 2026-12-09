const Map<String, (String, String)> stringsMisc = {
  // ── profile
  'member_since': ('عضو منذ {d}', 'Member since {d}'),
  'last_order': ('آخر طلب', 'Last order'),
  'n_items_paid': ('{n} منتجات، المبلغ:', '{n} items, total:'),
  'expected_arrival': ('الوصول المتوقع: خلال {n} دقيقة', 'Expected in {n} min'),
  'n_orders': ('{n} طلبات', '{n} orders'),
  'favorites': ('المفضلة', 'Favorites'),
  'payment': ('الدفع', 'Payment'),
  'wallet': ('المحفظة', 'Wallet'),
  'n_addresses': ('{n} عناوين', '{n} addresses'),
  'shopping_lists': ('قوائم التسوق', 'Shopping lists'),
  'lists_saved': (
    '{n} قوائم محفوظة للشراء السريع',
    '{n} saved lists for quick shopping'
  ),
  'subscriptions': ('الاشتراكات الدورية', 'Recurring subscriptions'),
  'subscriptions_menu_sub': (
    'التوصيل التلقائي الأسبوعي والشهري',
    'Automatic weekly & monthly delivery'
  ),
  'coupons_offers': ('الكوبونات والعروض الخاصة', 'Coupons & special offers'),
  'coupons_menu_sub': (
    'خصومات مخصصة لحسابك',
    'Discounts made for your account'
  ),
  'n_available': ('{n} متاح', '{n} available'),
  'notifications': ('الإشعارات والتنبيهات', 'Notifications'),
  'notif_menu_sub': (
    'حالة الطلبات وعروض التوفير',
    'Order status and saving offers'
  ),
  'notif_orders': ('إشعارات حالة الطلب', 'Order status alerts'),
  'notif_offers': ('إشعارات العروض', 'Offer alerts'),
  'app_language': ('لغة التطبيق', 'App language'),
  'help_support': ('المساعدة والدعم الفني', 'Help & support'),
  'help_menu_sub': (
    'خدمة العملاء ٢٤/٧ (خط ساخن: {p})',
    '24/7 customer service (hotline: {p})'
  ),
  'about_terms': ('عن التطبيق والشروط', 'About & terms'),
  'about_menu_sub': (
    'سياسة الخصوصية وشروط الخدمة',
    'Privacy policy & terms of service'
  ),
  'logout': ('تسجيل الخروج', 'Log out'),
  'logout_sub': (
    'تسجيل الخروج من الحساب الحالي',
    'Sign out of the current account'
  ),
  'logout_confirm': (
    'هل تريد تسجيل الخروج من حسابك؟ بياناتك محفوظة وهتلاقيها لما ترجع.',
    'Log out of your account? Your data is saved and will be here when you return.'
  ),
  'edit_profile': ('تعديل الحساب', 'Edit profile'),
  'profile_saved': ('تم حفظ بياناتك ✓', 'Profile saved ✓'),

  // ── favorites
  'favorites_sub': (
    'منتجاتك المحفوظة للطلب السريع',
    'Your saved items for quick ordering'
  ),
  'n_fav_items': ('{n} صنف محفوظ في المفضلة', '{n} items saved in favorites'),
  'add_all_to_cart': ('أضف الكل للسلة', 'Add all to cart'),
  'added_all': ('تمت إضافة المنتجات للسلة', 'Items added to cart'),
  'no_favorites': ('مفيش منتجات في المفضلة', 'No favorites yet'),
  'no_favorites_sub': (
    'اضغط على القلب في أي منتج لحفظه هنا',
    'Tap the heart on any product to save it here'
  ),
  'browse_products': ('تصفح المنتجات', 'Browse products'),

  // ── lists
  'lists_sub': (
    'اطلب مشترياتك المتكررة بضغطة زر واحدة',
    'Order your usual items in one tap'
  ),
  'new_list': ('قائمة جديدة', 'New list'),
  'your_smart_lists': ('قوائمك الذكية المحفوظة', 'Your saved smart lists'),
  'total_items_saved': (
    'إجمالي {n} صنف مضاف مسبقاً',
    '{n} items saved in total'
  ),
  'no_lists': ('مفيش قوائم تسوق', 'No shopping lists'),
  'no_lists_sub': (
    'أنشئ قائمة بمشترياتك المتكررة واطلبها بضغطة',
    'Create a list of your usual items and order in a tap'
  ),
  'rename_list': ('تعديل اسم القائمة', 'Rename list'),
  'list_name_hint': ('مثال: بقالة الشهر', 'e.g. Monthly groceries'),
  'list_icon': ('الأيقونة', 'Icon'),
  'list_saved': ('تم حفظ القائمة ✓', 'List saved ✓'),
  'delete_list': ('حذف القائمة', 'Delete list'),
  'delete_list_confirm': ('هل تريد حذف قائمة "{n}"؟', 'Delete the list "{n}"?'),
  'make_recurring': ('اجعلها طلب دوري', 'Make it recurring'),
  'make_recurring_sub': (
    'هنجهز قائمة "{n}" تلقائياً حسب الجدول',
    'We will prepare "{n}" automatically on a schedule'
  ),
  'weekly': ('أسبوعياً', 'Weekly'),
  'monthly': ('شهرياً', 'Monthly'),
  'weekly_sub': ('كل ٧ أيام', 'Every 7 days'),
  'monthly_sub': ('كل ٣٠ يوم', 'Every 30 days'),
  'select_all_n': ('تحديد الكل ({n} أصناف)', 'Select all ({n} items)'),
  'add_selected_n': (
    'أضف المحدد للسلة ({n} أصناف)',
    'Add selected to cart ({n} items)'
  ),
  'add_products': ('إضافة منتجات', 'Add products'),
  'sub_created': ('تم إنشاء الاشتراك ✓', 'Subscription created ✓'),
  'subscriptions_sub': (
    'طلباتك المتكررة التلقائية',
    'Your automatic recurring orders'
  ),
  'no_subscriptions': ('مفيش اشتراكات', 'No subscriptions'),
  'no_subscriptions_sub': (
    'حوّل أي قائمة تسوق لطلب دوري أسبوعي أو شهري',
    'Turn any list into a weekly or monthly order'
  ),
  'go_to_lists': ('اذهب للقوائم', 'Go to lists'),
  'next_delivery': ('التوصيل القادم', 'Next delivery'),
  'cancel_sub': ('إلغاء الاشتراك', 'Cancel'),

  // ── payments
  'payment_wallet': ('الدفع والمحفظة', 'Payment & wallet'),
  'payments_sub': ('إدارة طرق الدفع الخاصة بك', 'Manage your payment methods'),
  'no_card': ('لا توجد بطاقة محفوظة', 'No saved card'),
  'add_card': ('إضافة بطاقة', 'Add card'),
  'card_holder': ('الاسم على البطاقة', 'Name on card'),
  'save_card': ('حفظ البطاقة', 'Save card'),
  'err_card': ('راجع بيانات البطاقة', 'Please check the card details'),
  'card_saved': ('تم حفظ البطاقة ✓', 'Card saved ✓'),
  'add_wallet': ('إضافة محفظة', 'Add wallet'),
  'wallet_saved': ('تم حفظ المحفظة ✓', 'Wallet saved ✓'),
  'payments_secure': (
    'بنحفظ آخر ٤ أرقام فقط من بطاقتك ولا نخزن رقم البطاقة الكامل أو الـ CVV أبداً.',
    'We only keep the last 4 digits of your card. The full number and CVV are never stored.'
  ),

  // ── coupons
  'coupons_sub': (
    'كوبونات تقدر تستخدمها الآن',
    'Coupons you can use right now'
  ),
  'copy_code': ('نسخ الكود', 'Copy code'),
  'code_copied': ('تم نسخ الكود', 'Code copied'),

  // ── notifications
  'notif_unread': ('{n} غير مقروء', '{n} unread'),
  'mark_all_read': ('قراءة الكل', 'Mark all read'),
  'no_notifications': ('مفيش إشعارات', 'No notifications'),
  'no_notifications_sub': (
    'هتلاقي هنا تحديثات طلباتك والعروض',
    'Order updates and offers will show up here'
  ),

  // ── help / about
  'help_sub': ('إحنا هنا عشان نساعدك', "We're here to help"),
  'call_us': ('اتصل بنا', 'Call us'),
  'live_chat': ('دردشة مباشرة', 'Live chat'),
  'available_247': ('متاحين ٢٤/٧', 'Available 24/7'),
  'faq': ('الأسئلة الشائعة', 'FAQ'),
  'faq_q1': ('إزاي أتابع طلبي؟', 'How do I track my order?'),
  'faq_a1': (
    'من تبويب طلباتي اضغط "تتبع لايف" وهتشوف المندوب على الخريطة ومراحل طلبك لحظة بلحظة.',
    'Open the Orders tab and tap "Track live" to see the courier on the map and every step of your order.'
  ),
  'faq_q2': ('إيه أقل قيمة للطلب؟', "What's the minimum order?"),
  'faq_a2': (
    'الحد الأدنى للطلب ١٥٠ ج.م، ورسوم التوصيل بتختلف حسب منطقتك.',
    'The minimum order is EGP 150 and the delivery fee depends on your area.'
  ),
  'faq_q3': ('لو منتج مش متوفر؟', 'What if an item is unavailable?'),
  'faq_a3': (
    'تقدر تختار لكل منتج في السلة: نستبدله بصنف مشابه، نتصل بيك، أو نحذفه من الطلب.',
    'For every item in your cart you can choose: replace with a similar one, call you, or remove it.'
  ),
  'faq_q4': ('ينفع ألغي الطلب؟', 'Can I cancel my order?'),
  'faq_a4': (
    'أكيد، تقدر تلغي الطلب قبل ما المندوب يستلمه من تفاصيل الطلب، وبنرجعلك المبلغ كامل.',
    'Yes, until the courier picks it up. You will get a full refund.'
  ),
  'faq_q5': ('إزاي أستخدم كود الخصم؟', 'How do I use a coupon code?'),
  'faq_a5': (
    'اكتب الكود في خانة الكوبون داخل السلة واضغط تطبيق، وهيتخصم من الفاتورة فوراً.',
    'Enter the code in the coupon field in your cart and tap Apply. It is deducted instantly.'
  ),
  'faq_q6': ('طرق الدفع المتاحة؟', 'Which payment methods are available?'),
  'faq_a6': (
    'الدفع نقداً عند الاستلام، أو بطاقة بنكية، أو محفظة إلكترونية.',
    'Cash on delivery, bank card, or e-wallet.'
  ),
  'terms_title': ('شروط الاستخدام', 'Terms of use'),
  'terms_body': (
    'باستخدامك للتطبيق أنت توافق على تقديم بيانات صحيحة، واستلام الطلبات في العنوان المحدد. تحتفظ فريش بحق إلغاء أي طلب في حالة عدم توفر المنتجات أو وجود خطأ في البيانات، مع رد المبلغ كاملاً.',
    'By using the app you agree to provide accurate information and to receive orders at the selected address. Fresh may cancel an order if items are unavailable or details are wrong, with a full refund.'
  ),
  'privacy_title': ('سياسة الخصوصية', 'Privacy policy'),
  'privacy_body': (
    'نحترم خصوصيتك. بنستخدم بياناتك فقط لتجهيز وتوصيل طلباتك وتحسين تجربتك، ولا نشاركها مع أي طرف خارجي بدون موافقتك. بيانات بطاقتك الكاملة لا يتم تخزينها.',
    'We respect your privacy. We use your data only to prepare and deliver your orders and improve your experience, and never share it without your consent. Full card details are never stored.'
  ),
  'refund_title': ('الاستبدال والاسترجاع', 'Replacement & refunds'),
  'refund_body': (
    'لو في أي منتج مش مطابق للجودة، المندوب يبدله أو يرجعه فوراً بدون مصاريف. في حالة الإلغاء بيتم رد المبلغ إلى محفظتك الإلكترونية أو بطاقتك.',
    'If any item does not meet our quality standard the courier replaces or refunds it on the spot, free of charge. Cancelled orders are refunded to your wallet or card.'
  ),
};
