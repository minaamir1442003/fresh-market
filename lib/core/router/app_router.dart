import 'package:flutter/material.dart';

import '../../features/address/presentation/addresses_page.dart';
import '../../features/address/presentation/location_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/onboarding_page.dart';
import '../../features/auth/presentation/otp_page.dart';
import '../../features/auth/presentation/register_profile_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/cart/presentation/cart_page.dart';
import '../../features/catalog/presentation/product_page.dart';
import '../../features/catalog/presentation/product_widgets.dart';
import '../../features/categories/categories_page.dart';
import '../../features/checkout/checkout_page.dart';
import '../../features/favorites/favorites_page.dart';
import '../../features/home/shell_page.dart';
import '../../features/lists/lists_page.dart';
import '../../features/offers/bundle_page.dart';
import '../../features/orders/presentation/order_details_page.dart';
import '../../features/orders/presentation/order_success_page.dart';
import '../../features/payments/payments_page.dart';
import '../../features/rewards/rewards_page.dart';
import '../../features/rewards/scratch_reward_page.dart';
import '../../features/profile/misc_pages.dart';
import '../../features/search/search_page.dart';
import '../../features/tracking/tracking_page.dart';
import '../../features/categories/subcategory_page.dart';
import 'routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerate(RouteSettings s) {
    final a = s.arguments;
    Widget page;
    var fade = false;
    switch (s.name) {
      case Routes.splash:
        page = const SplashPage();
        fade = true;
      case Routes.onboarding:
        page = const OnboardingPage();
        fade = true;
      case Routes.login:
        page = const LoginPage();
        fade = true;
      case Routes.otp:
        page = const OtpPage();
      case Routes.registerProfile:
        page = const RegisterProfilePage();
      case Routes.location:
        page = LocationPage(args: a is LocationArgs ? a : const LocationArgs());
      case Routes.shell:
        page = const ShellPage();
        fade = true;
      case Routes.category:
        page = CategoryPage(categoryId: a as String);
      case Routes.subCategory:
        page = SubCategoryPage(subCategoryId: a as String);
      case Routes.search:
        page = SearchPage(initial: a is String ? a : null);
        fade = true;
      case Routes.product:
        page = ProductPage(args: a as ProductArgs);
      case Routes.bundle:
        page = BundleDetailsPage(bundleId: a as String);
      case Routes.cart:
        page = const CartPage();
      case Routes.checkout:
        page = const CheckoutPage();
      case Routes.orderSuccess:
        page = OrderSuccessPage(orderId: a as String);
        fade = true;
      case Routes.tracking:
        page = TrackingPage(orderId: a as String);
      case Routes.orderDetails:
        page = OrderDetailsPage(orderId: a as String);
      case Routes.favorites:
        page = const FavoritesPage();
      case Routes.lists:
        page = const ListsPage();
      case Routes.addresses:
        page = AddressesPage(selectMode: a == true);
      case Routes.payments:
        page = const PaymentsPage();
      case Routes.coupons:
        page = const CouponsPage();
      case Routes.subscriptions:
        page = const SubscriptionsPage();
      case Routes.notifications:
        page = const NotificationsPage();
      case Routes.help:
        page = const HelpPage();
      case Routes.about:
        page = const AboutPage();
      case Routes.editProfile:
        page = const EditProfilePage();
      case Routes.scratch:
        page = ScratchRewardPage(orderId: a as String);
        fade = true;
      case Routes.rewards:
        page = const RewardsPage();
      default:
        page = const ShellPage();
    }
    return fade
        ? PageRouteBuilder(
            settings: s,
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (_, __, ___) => page,
            transitionsBuilder: (_, a, __, c) => FadeTransition(
                opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
                child: c),
          )
        : PageRouteBuilder(
            settings: s,
            transitionDuration: const Duration(milliseconds: 380),
            reverseTransitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, __, ___) => page,
            transitionsBuilder: (ctx, a, __, c) {
              final isAr = Directionality.of(ctx) == TextDirection.rtl;
              final curved =
                  CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween(
                          begin: Offset(isAr ? -.08 : .08, 0), end: Offset.zero)
                      .animate(curved),
                  child: c,
                ),
              );
            },
          );
  }
}
