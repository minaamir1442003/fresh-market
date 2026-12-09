import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/common.dart';
import '../address/presentation/address_controller.dart';
import '../auth/presentation/session_controller.dart';
import '../cart/presentation/cart_controller.dart';
import '../favorites/favorites_controller.dart';
import '../home/nav_controller.dart';
import '../lists/lists_controller.dart';
import '../notifications/presentation/notifications_controller.dart';
import '../orders/domain/order.dart';
import '../orders/presentation/orders_controller.dart';
import '../payments/payments.dart';
import '../rewards/rewards_controller.dart';
import '../settings/presentation/settings_controller.dart';
import '../subscriptions/subscriptions_controller.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final user = session.user;
    final oc = context.watch<OrdersController>();
    final favs = context.watch<FavoritesController>();
    final addr = context.watch<AddressController>();
    final lists = context.watch<ListsController>();
    final subs = context.watch<SubscriptionsController>();
    final unread = context.watch<NotificationsController>().unread;
    final settings = context.watch<SettingsController>();
    final pay = context.watch<PaymentController>();
    final rewards = context.watch<RewardsController>();
    final active = oc.ongoing
        .where((o) => o.phase(oc.now) == OrderPhase.active)
        .firstOrNull;
    final nav = Navigator.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      physics:
          const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: EdgeInsets.only(bottom: 130 + bottom),
      child: Column(children: [
        // header
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.paddingOf(context).top + 14, 20, 26),
          decoration: BoxDecoration(
            gradient: AppColors.headerGradient,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(36)),
            boxShadow: AppColors.softShadow(AppColors.primary, .28),
          ),
          child: Stack(children: [
            const Positioned.fill(child: BgBubbles()),
            ResponsiveBody(
              maxWidth: 700,
              child: Row(children: [
                Pressable(
                  onTap: () => nav.pushNamed(Routes.editProfile),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(15)),
                    child: const Icon(Icons.edit_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(user?.name ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 21)),
                          ),
                          const SizedBox(width: 8),
                          const Pill('VIP',
                              bg: AppColors.amber, fg: AppColors.ink, size: 10),
                        ]),
                        if ((user?.phone ?? '').isNotEmpty)
                          Text(
                              context.digits(
                                  '+20 ${user!.phone.substring(1, 4)} ${user.phone.substring(4, 8)} ${user.phone.substring(8)}'),
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: .9),
                                  fontSize: 13)),
                        Text(
                            context.t('member_since', {
                              'd': context
                                  .date(user?.createdAt ?? DateTime.now())
                            }),
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: .75),
                                fontSize: 11.5)),
                      ]),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: .2),
                          blurRadius: 16,
                          offset: const Offset(0, 6))
                    ],
                  ),
                  child: Text(user?.initials ?? '?',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 24)),
                ),
              ]),
            ),
          ]),
        ),
        ResponsiveBody(
          maxWidth: 700,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(children: [
              if (active != null)
                AppCard(
                  radius: 26,
                  child: Column(children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: AppColors.pinkSoft,
                            borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.local_shipping_rounded,
                            color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('${context.t('last_order')} #${active.id}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w900)),
                      ),
                      Pill(context.t('status_stage_${active.stage(oc.now)}'),
                          bg: AppColors.pinkSoft,
                          fg: AppColors.primary,
                          dot: true),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${context.t('n_items_paid', {
                                        'n': context.nf(active.itemCount)
                                      })} ${context.money(active.total)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13)),
                              Text(
                                  context.t('expected_arrival', {
                                    'n': context.nf(
                                        active.etaMinutes(oc.now).clamp(1, 99))
                                  }),
                                  style: const TextStyle(
                                      color: AppColors.gray, fontSize: 11.5)),
                            ]),
                      ),
                      Pressable(
                        onTap: () => nav.pushNamed(Routes.tracking,
                            arguments: active.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 11),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow:
                                AppColors.softShadow(AppColors.primary, .3),
                          ),
                          child: Row(children: [
                            const Icon(Icons.place_outlined,
                                color: Colors.white, size: 16),
                            const SizedBox(width: 4),
                            Text(context.t('track_now'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13)),
                          ]),
                        ),
                      ),
                    ]),
                  ]),
                ).animate().fadeIn().slideY(begin: .1, end: 0),
              const SizedBox(height: 14),
              AppCard(
                radius: 28,
                padding:
                    const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                child: Row(children: [
                  _quick(
                      context,
                      Icons.receipt_long_rounded,
                      AppColors.primary,
                      AppColors.pinkSoft,
                      context.t('nav_orders'),
                      context
                          .t('n_orders', {'n': context.nf(oc.orders.length)}),
                      () => context.read<NavController>().go(3)),
                  _quick(
                      context,
                      Icons.favorite_rounded,
                      AppColors.primary,
                      AppColors.pinkSoft,
                      context.t('favorites'),
                      context.t('n_items', {'n': context.nf(favs.ids.length)}),
                      () => nav.pushNamed(Routes.favorites)),
                  _quick(
                      context,
                      Icons.place_rounded,
                      AppColors.teal,
                      AppColors.tealSoft,
                      context.t('addresses'),
                      context.t(
                          'n_addresses', {'n': context.nf(addr.items.length)}),
                      () => nav.pushNamed(Routes.addresses)),
                  _quick(
                      context,
                      Icons.credit_card_rounded,
                      AppColors.amber,
                      AppColors.amberSoft,
                      context.t('payment'),
                      context.t('wallet'),
                      () => nav.pushNamed(Routes.payments)),
                ]),
              ).animate(delay: 100.ms).fadeIn().slideY(begin: .1, end: 0),
              const SizedBox(height: 14),
              AppCard(
                radius: 28,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  if (AppConfig.rewardsEnabled)
                    _menu(
                        context,
                        Icons.stars_rounded,
                        AppColors.primary,
                        AppColors.pinkSoft,
                        context.t('my_points'),
                        context.t('points_menu_sub'),
                        () => nav.pushNamed(Routes.rewards),
                        tag: Pill(
                            '${context.nf(rewards.points)} ${context.t('points_unit')}',
                            bg: AppColors.amber,
                            fg: AppColors.ink,
                            size: 10)),
                  _menu(
                      context,
                      Icons.list_alt_rounded,
                      AppColors.purple,
                      AppColors.purpleSoft,
                      context.t('shopping_lists'),
                      context.t(
                          'lists_saved', {'n': context.nf(lists.lists.length)}),
                      () => nav.pushNamed(Routes.lists)),
                  _menu(
                      context,
                      Icons.autorenew_rounded,
                      AppColors.teal,
                      AppColors.tealSoft,
                      context.t('subscriptions'),
                      context.t('subscriptions_menu_sub'),
                      () => nav.pushNamed(Routes.subscriptions),
                      tag: subs.activeCount > 0
                          ? Pill(context.t('active'),
                              bg: AppColors.teal, fg: Colors.white, size: 10)
                          : null),
                  _menu(
                      context,
                      Icons.confirmation_number_rounded,
                      AppColors.amber,
                      AppColors.amberSoft,
                      context.t('coupons_offers'),
                      context.t('coupons_menu_sub'),
                      () => nav.pushNamed(Routes.coupons),
                      tag: Pill(context.t('n_available', {'n': context.nf(3)}),
                          bg: AppColors.amber, fg: AppColors.ink, size: 10)),
                  _menu(
                      context,
                      Icons.notifications_none_rounded,
                      AppColors.blue,
                      AppColors.blueSoft,
                      context.t('notifications'),
                      context.t('notif_menu_sub'),
                      () => nav.pushNamed(Routes.notifications),
                      tag: unread > 0
                          ? Pill(context.nf(unread),
                              bg: AppColors.primary, fg: Colors.white, size: 10)
                          : null),
                  _switchRow(context, settings),
                  _menu(
                      context,
                      Icons.translate_rounded,
                      AppColors.gray,
                      AppColors.grayLight,
                      context.t('app_language'),
                      settings.isAr
                          ? 'العربية (Arabic)'
                          : 'English (الإنجليزية)',
                      settings.toggleLang,
                      trailingText: settings.isAr ? 'English' : 'العربية'),
                  _menu(
                      context,
                      Icons.headset_mic_rounded,
                      AppColors.primary,
                      AppColors.pinkSoft,
                      context.t('help_support'),
                      context.t('help_menu_sub',
                          {'p': context.digits(AppConfig.supportPhone)}),
                      () => nav.pushNamed(Routes.help)),
                  _menu(
                      context,
                      Icons.info_outline_rounded,
                      AppColors.gray,
                      AppColors.grayLight,
                      context.t('about_terms'),
                      context.t('about_menu_sub'),
                      () => nav.pushNamed(Routes.about),
                      trailingText: 'v${context.digits(AppConfig.version)}'),
                  _menu(
                      context,
                      Icons.logout_rounded,
                      AppColors.danger,
                      AppColors.dangerSoft,
                      context.t('logout'),
                      context.t('logout_sub'),
                      () => _logout(context),
                      danger: true,
                      last: true),
                ]),
              ).animate(delay: 200.ms).fadeIn().slideY(begin: .1, end: 0),
            ]),
          ),
        ),
      ]),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final session = context.read<SessionController>();
    final nav = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: context.t('logout'),
      message: context.t('logout_confirm'),
      confirmLabel: context.t('logout'),
      cancelLabel: context.t('cancel'),
      danger: true,
    );
    if (!ok) return;
    context.read<NavController>().go(0);
    await session.logout();
    nav.pushNamedAndRemoveUntil(Routes.login, (r) => false);
  }

  Widget _quick(BuildContext context, IconData i, Color c, Color bg, String t,
          String s, VoidCallback f) =>
      Expanded(
        child: Pressable(
          onTap: f,
          child: Column(children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(18)),
              child: Icon(i, color: c, size: 26),
            ),
            const SizedBox(height: 8),
            Text(t,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 12.5)),
            Text(s,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.gray, fontSize: 10.5)),
          ]),
        ),
      );

  Widget _switchRow(BuildContext context, SettingsController s) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(context.t('notif_orders'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            Switch(value: s.notifOrders, onChanged: s.setNotifOrders),
          ]),
          Row(children: [
            Expanded(
              child: Text(context.t('notif_offers'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            Switch(value: s.notifOffers, onChanged: s.setNotifOffers),
          ]),
          const Divider(height: 1),
        ]),
      );

  Widget _menu(BuildContext context, IconData i, Color c, Color bg, String t,
      String s, VoidCallback f,
      {Widget? tag,
      String? trailingText,
      bool danger = false,
      bool last = false}) {
    return Pressable(
      scale: .98,
      onTap: f,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(16)),
            child: Icon(i, color: c, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(t,
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14.5,
                          color: danger ? AppColors.plum : AppColors.ink)),
                ),
                if (tag != null) ...[const SizedBox(width: 8), tag],
              ]),
              Text(s,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            ]),
          ),
          if (trailingText != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: Text(trailingText,
                  style: TextStyle(
                      color: trailingText.startsWith('v')
                          ? AppColors.gray
                          : AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 12)),
            ),
          Icon(context.chevron,
              color: danger ? AppColors.plum : AppColors.gray, size: 20),
        ]),
      ),
    );
  }
}
