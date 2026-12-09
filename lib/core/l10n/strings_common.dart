const Map<String, (String, String)> stringsCommon = {
  // ── brand / generic
  'app_name': ('سوبر ماركت فريش', 'Super Market Fresh'),
  'app_tagline': (
    'بقالتك الطازجة لحد باب بيتك',
    'Fresh groceries to your door'
  ),
  'skip': ('تخطي', 'Skip'),
  'next': ('التالي', 'Next'),
  'start_now': ('ابدأ الآن', 'Get started'),
  'terms_note': (
    'بتسجيلك أنت توافق على شروط الخدمة وسياسة الخصوصية',
    'By signing up you agree to our Terms of Service and Privacy Policy'
  ),
  'save': ('حفظ', 'Save'),
  'cancel': ('إلغاء', 'Cancel'),
  'exit_app_title': ('الخروج من التطبيق', 'Exit app'),
  'exit_app_msg': ('هل تود الخروج من التطبيق؟', 'Do you want to exit the app?'),
  'exit': ('خروج', 'Exit'),
  'stay': ('البقاء', 'Stay'),
  'delete': ('حذف', 'Delete'),
  'confirm': ('تأكيد', 'Confirm'),
  'submit': ('إرسال', 'Submit'),
  'apply': ('تطبيق', 'Apply'),
  'change': ('تغيير', 'Change'),
  'manage': ('إدارة', 'Manage'),
  'or': ('أو', 'or'),
  'view_all': ('عرض الكل', 'View all'),
  'item': ('صنف', 'item'),
  'items': ('أصناف', 'items'),
  'product': ('منتج', 'products'),
  'free': ('مجاني', 'Free'),
  'total': ('الإجمالي', 'Total'),
  'subtotal': ('المجموع الفرعي', 'Subtotal'),
  'discount': ('الخصم', 'Discount'),
  'selected': ('محدد', 'Selected'),
  'active': ('نشط', 'Active'),
  'paused': ('متوقف', 'Paused'),
  'now': ('الآن', 'Now'),
  'today': ('اليوم', 'Today'),
  'tomorrow': ('غداً', 'Tomorrow'),
  'expected': ('متوقع', 'Expected'),
  'applied': ('تم التطبيق', 'Applied'),
  'use_now': ('استخدمه الآن', 'Use now'),
  'weight': ('الوزن', 'Weight'),
  'version': ('الإصدار', 'Version'),
  'home': ('البيت', 'Home'),
  'work': ('الشغل', 'Work'),
  'other': ('آخر', 'Other'),

  // ── navigation
  'nav_home': ('الرئيسية', 'Home'),
  'nav_categories': ('الأقسام', 'Categories'),
  'nav_offers': ('العروض', 'Offers'),
  'nav_orders': ('طلباتي', 'Orders'),
  'nav_account': ('حسابي', 'Account'),

  // ── months / weekdays
  'month_1': ('يناير', 'Jan'), 'month_2': ('فبراير', 'Feb'),
  'month_3': ('مارس', 'Mar'),
  'month_4': ('أبريل', 'Apr'), 'month_5': ('مايو', 'May'),
  'month_6': ('يونيو', 'Jun'),
  'month_7': ('يوليو', 'Jul'), 'month_8': ('أغسطس', 'Aug'),
  'month_9': ('سبتمبر', 'Sep'),
  'month_10': ('أكتوبر', 'Oct'), 'month_11': ('نوفمبر', 'Nov'),
  'month_12': ('ديسمبر', 'Dec'),
  'wd_1': ('الاثنين', 'Mon'), 'wd_2': ('الثلاثاء', 'Tue'),
  'wd_3': ('الأربعاء', 'Wed'),
  'wd_4': ('الخميس', 'Thu'), 'wd_5': ('الجمعة', 'Fri'),
  'wd_6': ('السبت', 'Sat'), 'wd_7': ('الأحد', 'Sun'),

  // ── onboarding
  'ob1_chip': ('طازج يومياً', 'Fresh daily'),
  'ob1_t': ('كل بقالتك في مكان واحد', 'All your groceries in one place'),
  'ob1_b': (
    'خضار وفاكهة طازجة ولحوم ومنتجات ألبان بأفضل جودة وأسعار يومية تناسب بيتك.',
    'Fresh produce, meat and dairy at the best quality and daily prices that suit your home.'
  ),
  'ob2_chip': ('خلال ٤٥ دقيقة', 'Within 45 min'),
  'ob2_t': (
    'اختار ميعاد التوصيل اللي يناسبك',
    'Pick the delivery time that suits you'
  ),
  'ob2_b': (
    'توصيل فوري سريع خلال ٤٥ دقيقة أو جدول طلبك في الميعاد المناسب ليومك بكل دقة.',
    'Fast delivery within 45 minutes, or schedule your order for the time that fits your day.'
  ),
  'ob3_chip': ('تتبع مباشر', 'Live tracking'),
  'ob3_t': ('تابع طلبك لحظة بلحظة', 'Track your order live'),
  'ob3_b': (
    'تتبع حركة المندوب المباشرة على الخريطة أولا بأول لحد ما يوصل طلبك طازة لبابك.',
    'Follow your courier on the map in real time until your fresh order reaches your door.'
  ),

  // ── auth
  'login_sub': ('أهلاً بيك! نورتنا من جديد', 'Welcome! Great to see you'),
  'phone_label': ('رقم الموبايل', 'Mobile number'),
  'otp_hint': (
    'هنبعتلك كود تأكيد في رسالة نصية قصيرة',
    "We'll send you a short verification code"
  ),
  'send_code': ('إرسال كود التأكيد', 'Send verification code'),
  'continue_google': ('المتابعة بحساب جوجل', 'Continue with Google'),
  'continue_apple': ('المتابعة بحساب آبل', 'Continue with Apple'),
  'err_phone': (
    'اكتب رقم موبايل مصري صحيح (مثال 01012345678)',
    'Enter a valid Egyptian mobile number (e.g. 01012345678)'
  ),
  'otp_title': ('كود التأكيد', 'Verification code'),
  'otp_enter': ('أدخل رمز التحقق', 'Enter the code'),
  'otp_sent_to': ('بعتنا كود لرقم', 'We sent a code to'),
  'change_number': ('تغيير الرقم', 'Change number'),
  'otp_not_received': ('لم تستلم الكود؟', "Didn't receive the code?"),
  'resend_in': ('إعادة الإرسال بعد', 'Resend in'),
  'resend': ('إعادة إرسال الكود', 'Resend code'),
  'otp_wrong': ('الكود غير صحيح', 'Incorrect code'),
  'otp_expired': ('انتهت صلاحية الكود', 'Code expired'),
  'otp_wrong_sub': (
    'راجع الرسالة وحاول مرة أخرى',
    'Check the message and try again'
  ),
  'welcome_back': ('أهلاً بيك من جديد 👋', 'Welcome back 👋'),
  'reg_title': ('أكمل بياناتك', 'Complete your profile'),
  'reg_sub': ('خطوة أخيرة وتبدأ التسوق', 'One last step before you shop'),
  'full_name': ('الاسم بالكامل', 'Full name'),
  'full_name_hint': ('مثال: أحمد محمود', 'e.g. Ahmed Mahmoud'),
  'email_optional': ('البريد الإلكتروني (اختياري)', 'Email (optional)'),
  'agree_terms': (
    'أوافق على الشروط والأحكام وسياسة الخصوصية',
    'I agree to the Terms & Privacy Policy'
  ),
  'create_account': ('إنشاء الحساب', 'Create account'),
  'err_name': (
    'اكتب اسمك بالكامل (٣ حروف على الأقل)',
    'Enter your full name (min. 3 letters)'
  ),
  'err_email': ('البريد الإلكتروني غير صحيح', 'Invalid email address'),
  'err_terms': ('لازم توافق على الشروط الأول', 'Please accept the terms first'),
  'account_created': ('تم إنشاء حسابك 🎉', 'Account created 🎉'),
  'account_created_sub': (
    'حدد عنوان التوصيل وابدأ التسوق',
    'Set your delivery address and start shopping'
  ),

  // ── location / address
  'deliver_here': ('موقع التوصيل هنا', 'Deliver here'),
  'search_address': ('ابحث عن شارعك أو منطقتك', 'Search your street or area'),
  'very_fast': ('دقيق جداً', 'Very accurate'),
  'building': ('رقم العمارة والشقة', 'Building & apartment'),
  'building_hint': ('عمارة ١٨، شقة ٤', 'Building 18, Apt 4'),
  'floor': ('الدور', 'Floor'),
  'floor_hint': ('الدور الثاني', '2nd floor'),
  'landmark': ('علامة مميزة (اختياري)', 'Landmark (optional)'),
  'landmark_hint': (
    'بجوار كافيه وسوبر ماركت معروف',
    'Next to a known café or supermarket'
  ),
  'address_type': ('نوع العنوان', 'Address type'),
  'confirm_location': ('تأكيد الموقع', 'Confirm location'),
  'err_building': ('اكتب رقم العمارة والشقة', 'Enter building and apartment'),
  'choose_area': ('اختر منطقتك', 'Choose your area'),
  'area': ('المنطقة', 'Area'),
  'area_fee_hint': (
    'سعر التوصيل بيختلف حسب المنطقة وبعدها عن الفرع',
    'Delivery fee depends on the area and its distance from our branch'
  ),
  'street_name': ('اسم أو رقم الشارع', 'Street name or number'),
  'street_hint': ('شارع ١٢ أو شارع النصر', 'e.g. Street 12 or El Nasr St'),
  'err_street': ('اكتب اسم أو رقم الشارع', 'Enter the street name or number'),
  'location_saved': ('تم حفظ العنوان ✓', 'Address saved ✓'),
  'my_addresses': ('عناويني', 'My addresses'),
  'addresses_sub': ('اختر عنوان التوصيل', 'Choose your delivery address'),
  'addresses': ('عناويني', 'Addresses'),
  'add_address': ('إضافة عنوان', 'Add address'),
  'no_addresses': ('لا توجد عناوين محفوظة', 'No saved addresses'),
  'address_deleted': ('تم حذف العنوان', 'Address deleted'),
  'deliver_to': ('التوصيل إلى:', 'Deliver to:'),

  // ── home
  'search_hint_home': (
    'ابحث عن أي منتج، خضار، ألبان أو لحوم...',
    'Search any product, vegetables, dairy or meat...'
  ),
  'search_hint': (
    'ابحث عن منتج، لبن، بيض، خضار...',
    'Search a product, milk, eggs, vegetables...'
  ),
  'categories': ('الأقسام', 'Categories'),
  'up_to_50': ('حتى ٥٠٪', 'Up to 50%'),
  'instant': ('توصيل فوري', 'Instant delivery'),
  'within_30': ('خلال ٣٠ دقيقة', 'Within 30 min'),
  'within_45': ('خلال ٤٥ دقيقة', 'Within 45 min'),
  'scheduled': ('توصيل مجدول', 'Scheduled delivery'),
  'pick_slot': ('اختيار ميعادك', 'Pick your slot'),
  'free_delivery_over': (
    'التوصيل المجاني للطلبات فوق {a} ج.م',
    'Free delivery on orders over EGP {a}'
  ),
  'free_delivery_done': (
    'مبروك! توصيلك مجاني 🎉',
    'Congrats! Your delivery is free 🎉'
  ),
  'left_amount': ('فاضل {a}', '{a} left'),
  'todays_deals': ('عروض اليوم', "Today's deals"),
  'order_again': ('اطلب تاني', 'Order again'),
  'prev_order': ('طلبك السابق', 'Your last order'),
  'days_ago': ('منذ {n} يوم', '{n} days ago'),
  'reorder': ('أعد الطلب', 'Reorder'),
  'best_sellers': ('الأكثر شراء', 'Best sellers'),
  'bundles': ('باقات التوفير', 'Saving bundles'),
  'save_up_to': ('وفر حتى {p}٪', 'Save up to {p}%'),
  'add_bundle': ('أضف الباقة', 'Add bundle'),
  'smart_lists': ('قوائم التسوق الذكية', 'Smart shopping lists'),
  'organize_purchases': ('نظم مشترياتك', 'Organize your purchases'),
  'lists_promo_sub': (
    'اجمع طلباتك بتاعتك في قائمة واحدة بنقرة',
    'Group your usual items in one list and reorder in one tap'
  ),
  'create_list': ('أنشئ قائمة', 'Create a list'),
  'ban1_badge': ('خصم ٢٠٪', '20% off'),
  'ban1_t': ('خصم ٢٠٪ على الخضار الطازجة', '20% off fresh vegetables'),
  'ban1_s': ('أفضل المحاصيل يومياً', 'The best harvest, daily'),
  'ban1_cta': ('تسوق الآن', 'Shop now'),
  'ban2_badge': ('وفر أكتر', 'Save more'),
  'ban2_t': ('ألبان وبيض طازج كل صباح', 'Fresh dairy & eggs every morning'),
  'ban2_s': ('من المزرعة لبيتك', 'From the farm to your home'),
  'ban2_cta': ('اطلب الآن', 'Order now'),
  'ban3_badge': ('عرض خاص', 'Special offer'),
  'ban3_t': ('سناكس ومشروبات للسهرة', 'Snacks & drinks for movie night'),
  'ban3_s': ('أشهر الماركات بأسعار مميزة', 'Top brands at special prices'),
  'ban3_cta': ('اكتشف العروض', 'Discover offers'),

  // ── product
  'added_to_cart': ('تمت الإضافة للسلة', 'Added to cart'),
  'fav_added': ('تمت الإضافة للمفضلة ❤️', 'Added to favorites ❤️'),
  'tag_fresh': ('طازة يومياً', 'Fresh daily'),
  'tag_offer': ('خصم {p}٪', '{p}% off'),
  'tag_essential': ('أساسي', 'Essential'),
  'tag_back': ('رجع متوفرا', 'Back in stock'),
  'tag_best': ('الأكثر مبيعاً', 'Best seller'),
  'tag_bogo': ('١ + ١ مجاناً', '1 + 1 free'),
  'tag_half': ('نصف السعر', 'Half price'),
  'tag_new': ('جديد', 'New'),
  'product_details': ('تفاصيل المنتج', 'Product details'),
  'farm_fresh': ('طازج مزارع اليوم', 'Farm fresh today'),
  'default_weight': ('الوزن الافتراضي: {w}', 'Default weight: {w}'),
  'instant_available': (
    'متاح للتوصيل الفوري',
    'Available for instant delivery'
  ),
  'instant_available_sub': (
    'يصلك خلال ٣٠ إلى ٤٥ دقيقة من سوبر ماركت فريش',
    'Arrives within 30–45 minutes from Super Market Fresh'
  ),
  'choose_weight': ('اختر الوزن والكمية:', 'Choose weight & quantity:'),
  'family_offer': ('عرض التوفير العائلي', 'Family saving offer'),
  'family_offer_sub': (
    'اشتري ٣ قطع ووفر ١٠٪ إضافية',
    'Buy 3 and save an extra 10%'
  ),
  'activate_offer': ('تفعيل العرض', 'Activate'),
  'offer_on': ('العرض مفعل ✓', 'Offer on ✓'),
  'expiry': ('تاريخ الصلاحية', 'Expiry date'),
  'stock': ('المخزون المتوفر', 'Available stock'),
  'in_stock': ('متوفر بكثرة', 'In stock'),
  'only_n_left': ('باقي {n} قطع فقط!', 'Only {n} left!'),
  'guarantee': (
    'ضمان الاستبدال الفوري ١٠٠٪',
    '100% instant replacement guarantee'
  ),
  'guarantee_sub': (
    'لو المنتج معجبكش، نقدر نبدله أو نرجعه مع المندوب فوراً بدون أي مصاريف.',
    "Don't like it? We replace or refund it with the courier on the spot, no fees."
  ),
  'tab_desc': ('الوصف', 'Description'),
  'tab_nutrition': ('القيم الغذائية', 'Nutrition'),
  'tab_reviews': ('التقييمات', 'Reviews'),
  'reviews': ('تقييم', 'reviews'),
  'per_100g': ('لكل ١٠٠ جرام', 'Per 100 g'),
  'nut_cal': ('السعرات الحرارية', 'Calories'),
  'nut_protein': ('بروتين', 'Protein'),
  'nut_carbs': ('كربوهيدرات', 'Carbs'),
  'nut_fat': ('دهون', 'Fat'),
  'similar_products': (
    'منتجات مشابهة قد تعجبك',
    'Similar products you may like'
  ),
  'add_to_cart': ('أضف للسلة', 'Add to cart'),
  'add_to_list': ('أضف لقائمة', 'Add to list'),
  'added_to_list': ('تمت الإضافة للقائمة', 'Added to list'),
  'already_in_list': (
    'المنتج موجود بالفعل (زودنا الكمية)',
    'Already in the list (quantity increased)'
  ),
  'no_lists_yet': (
    'لسه معندكش قوائم. أنشئ قائمة من الحساب.',
    'No lists yet. Create one from your account.'
  ),
  'you_save': ('وفر {a}', 'Save {a}'),
};
