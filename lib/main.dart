import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_toast.dart';
import 'features/address/data/address_repository_impl.dart';
import 'features/address/data/places_data.dart';
import 'features/address/domain/delivery_zone.dart';
import 'features/address/presentation/address_controller.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/domain/auth.dart';
import 'features/auth/presentation/session_controller.dart';
import 'features/cart/data/cart_repository_impl.dart';
import 'features/cart/presentation/cart_controller.dart';
import 'features/catalog/data/catalog_repository_impl.dart';
import 'features/catalog/domain/catalog.dart';
import 'features/favorites/favorites_controller.dart';
import 'features/home/nav_controller.dart';
import 'features/lists/lists_controller.dart';
import 'features/notifications/presentation/notifications_controller.dart';
import 'features/orders/data/orders_repository_impl.dart';
import 'features/orders/presentation/orders_controller.dart';
import 'features/payments/payments.dart';
import 'features/promo/promo_service.dart';
import 'features/rewards/rewards_controller.dart';
import 'features/search/search_controller.dart';
import 'features/settings/presentation/settings_controller.dart';
import 'features/subscriptions/subscriptions_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final local = LocalNotificationService();
  await local.init();

  final settings = SettingsController(storage)..load();

  // Daily offer notifications (3 PM / 9 PM by default). Scheduled with the OS, so they
  // are delivered even when the app is closed. Re-scheduled on launch and on language change.
  var offersLang = settings.lang;
  unawaited(local.scheduleOffers(isAr: settings.isAr));
  settings.addListener(() {
    if (settings.lang != offersLang) {
      offersLang = settings.lang;
      unawaited(local.scheduleOffers(isAr: settings.isAr));
    }
  });
  final catalog = CatalogRepositoryImpl();
  final authRepo = AuthRepositoryImpl(storage);
  final session = SessionController(authRepo, storage)..restore();

  final notifs = NotificationsController(storage, local, settings);
  final cart = CartController(CartRepositoryImpl(storage), catalog);
  final orders = OrdersController(OrdersRepositoryImpl(storage), notifs);
  final addresses = AddressController(AddressRepositoryImpl(storage));
  final favorites = FavoritesController(storage);
  final lists = ListsController(storage);
  final subs = SubscriptionsController(storage);
  final payments = PaymentController(storage);
  final recents = RecentSearchController(storage);
  final rewards = RewardsController(storage);

  /// Counts this launch (the promo popup is shown on every N-th launch).
  final promo = PromoService(storage)..registerLaunch();

  /// Delivery fee follows the selected address' area (Nasr City 30, Zayed 95, ...).
  void syncDeliveryZone() {
    final a = addresses.selected;
    cart.setDeliveryZone(
        a == null ? DeliveryZones.defaultZone : PlacesData.zoneForAddress(a));
  }

  addresses.addListener(syncDeliveryZone);

  /// Everything that is stored per user is (re)loaded when the account changes.
  void loadUserData() {
    notifs.load();
    cart.load();
    orders.load();
    addresses.load();
    favorites.load();
    lists.load();
    subs.load();
    payments.load();
    recents.load();
    rewards.load();
  }

  void clearUserData() {
    orders.clearMemory();
  }

  session.onSessionChanged = (u, isNew) {
    if (u == null) {
      clearUserData();
    }
    loadUserData();
  };
  if (session.loggedIn) loadUserData();
  syncDeliveryZone();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        Provider<LocalNotificationService>.value(value: local),
        Provider<PromoService>.value(value: promo),
        Provider<CatalogRepository>.value(value: catalog),
        Provider<AuthRepository>.value(value: authRepo),
        ChangeNotifierProvider<SettingsController>.value(value: settings),
        ChangeNotifierProvider<SessionController>.value(value: session),
        ChangeNotifierProvider<NotificationsController>.value(value: notifs),
        ChangeNotifierProvider<CartController>.value(value: cart),
        ChangeNotifierProvider<OrdersController>.value(value: orders),
        ChangeNotifierProvider<AddressController>.value(value: addresses),
        ChangeNotifierProvider<FavoritesController>.value(value: favorites),
        ChangeNotifierProvider<ListsController>.value(value: lists),
        ChangeNotifierProvider<SubscriptionsController>.value(value: subs),
        ChangeNotifierProvider<PaymentController>.value(value: payments),
        ChangeNotifierProvider<RecentSearchController>.value(value: recents),
        ChangeNotifierProvider<RewardsController>.value(value: rewards),
        ChangeNotifierProvider<NavController>(create: (_) => NavController()),
      ],
      child: const FreshApp(),
    ),
  );
}

class FreshApp extends StatelessWidget {
  const FreshApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return MaterialApp(
      title: AppStrings.get('app_name', settings.lang),
      debugShowCheckedModeBanner: false,
      navigatorKey: AppToast.navigatorKey,
      theme: AppTheme.light(),
      locale: settings.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.splash,
      onGenerateRoute: AppRouter.onGenerate,
      builder: (context, child) {
        // Keeps text readable on any device and stops the OS font scale from breaking layouts.
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
              textScaler: mq.textScaler
                  .clamp(minScaleFactor: .9, maxScaleFactor: 1.15)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
