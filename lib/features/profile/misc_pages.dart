import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import '../auth/presentation/session_controller.dart';
import '../cart/presentation/cart_controller.dart';
import '../catalog/domain/catalog.dart';
import '../catalog/presentation/product_page.dart' show listIcon;
import '../lists/lists_controller.dart';
import '../notifications/presentation/notifications_controller.dart';
import '../subscriptions/subscriptions_controller.dart';

// ───────────────────────── Coupons ─────────────────────────
class CouponsPage extends StatelessWidget {
  const CouponsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final catalog = context.read<CatalogRepository>();
    final cart = context.watch<CartController>();
    final isAr = context.isAr;
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('coupons_offers'), subtitle: context.t('coupons_sub')),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 40 + MediaQuery.paddingOf(context).bottom),
            itemCount: catalog.coupons.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (c, i) {
              final cp = catalog.coupons[i];
              final applied = cart.couponCode == cp.code && cart.couponActive;
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(children: [
                  Container(
                    width: 92,
                    height: 128,
                    decoration: BoxDecoration(
                      gradient: AppColors.headerGradient,
                      borderRadius: BorderRadiusDirectional.horizontal(start: const Radius.circular(26)),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(cp.type == CouponType.freeShipping ? Icons.local_shipping_rounded : Icons.percent_rounded,
                          color: Colors.white, size: 34),
                      const SizedBox(height: 6),
                      Text(
                        cp.type == CouponType.percent
                            ? '${context.nf(cp.value)}%'
                            : cp.type == CouponType.fixed
                                ? context.money(cp.value)
                                : context.t('free'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                      ),
                    ]),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.pinkSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.primary.withValues(alpha: .4)),
                          ),
                          child: Text(cp.code,
                              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ),
                        const SizedBox(height: 8),
                        Text(cp.desc(isAr), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, height: 1.4)),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(
                            child: Pressable(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: cp.code));
                                AppToast.success(context.t('code_copied'), cp.code);
                              },
                              child: Text(context.t('copy_code'),
                                  style: const TextStyle(color: AppColors.gray, fontWeight: FontWeight.w800, fontSize: 12)),
                            ),
                          ),
                          Pressable(
                            haptic: true,
                            onTap: () {
                              final r = cart.applyCoupon(cp.code);
                              if (r == CouponResult.applied) {
                                AppToast.success(context.t('coupon_applied'), cp.code);
                              } else if (r == CouponResult.minOrder) {
                                AppToast.error(context.t('coupon_min', {'a': context.money(cp.minOrder)}));
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: applied ? AppColors.tealSoft : AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(context.t(applied ? 'applied' : 'use_now'),
                                  style: TextStyle(
                                      color: applied ? AppColors.teal : Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12)),
                            ),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                ]),
              ).animate(delay: (70 * i).ms).fadeIn().slideY(begin: .1, end: 0);
            },
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Subscriptions ─────────────────────────
class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final sc = context.watch<SubscriptionsController>();
    final lists = context.watch<ListsController>();
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('subscriptions'), subtitle: context.t('subscriptions_sub')),
        Expanded(
          child: sc.items.isEmpty
              ? EmptyState(
                  icon: Icons.autorenew_rounded,
                  title: context.t('no_subscriptions'),
                  message: context.t('no_subscriptions_sub'),
                  actionLabel: context.t('go_to_lists'),
                  onAction: () => Navigator.of(context).pushReplacementNamed('/lists'),
                )
              : ListView(
                  padding: EdgeInsets.fromLTRB(16, 18, 16, 40 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    for (final (i, s) in sc.items.indexed)
                      Builder(builder: (c) {
                        final l = lists.byId(s.listId);
                        if (l == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AppCard(
                            radius: 26,
                            child: Column(children: [
                              Row(children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(17)),
                                  child: Icon(listIcon(l.iconKey), color: AppColors.teal),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(l.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                    Text('${context.t(s.frequency)} · ${context.nf(l.items.length)} ${context.t('product')}',
                                        style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                                  ]),
                                ),
                                Switch(value: s.active, onChanged: (_) => sc.toggle(s.id)),
                              ]),
                              const Divider(height: 22),
                              Row(children: [
                                const Icon(Icons.event_rounded, size: 18, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text('${context.t('next_delivery')}: ',
                                    style: const TextStyle(color: AppColors.gray, fontSize: 12.5)),
                                Text(context.date(s.nextDelivery), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                                const Spacer(),
                                Pressable(
                                  onTap: () => sc.remove(s.id),
                                  child: Text(context.t('cancel_sub'),
                                      style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w800, fontSize: 12)),
                                ),
                              ]),
                            ]),
                          ),
                        ).animate(delay: (60 * i).ms).fadeIn().slideY(begin: .08, end: 0);
                      }),
                  ],
                ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Notifications ─────────────────────────
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final nc = context.watch<NotificationsController>();
    final isAr = context.isAr;
    return Scaffold(
      body: Column(children: [
        AppHeader(
          title: context.t('notifications'),
          subtitle: context.t('notif_unread', {'n': context.nf(nc.unread)}),
          actions: [
            if (nc.items.isNotEmpty)
              Pressable(
                onTap: nc.markAllRead,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .18), borderRadius: BorderRadius.circular(14)),
                  child: Text(context.t('mark_all_read'),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
          ],
        ),
        Expanded(
          child: nc.items.isEmpty
              ? EmptyState(icon: Icons.notifications_none_rounded, title: context.t('no_notifications'), message: context.t('no_notifications_sub'))
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 40 + MediaQuery.paddingOf(context).bottom),
                  itemCount: nc.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (c, i) {
                    final n = nc.items[i];
                    final (icon, color) = switch (n.type) {
                      'order' => (Icons.delivery_dining_rounded, AppColors.primary),
                      'offer' => (Icons.local_offer_rounded, AppColors.amber),
                      _ => (Icons.notifications_rounded, AppColors.plum),
                    };
                    return Dismissible(
                      key: ValueKey(n.id),
                      onDismissed: (_) => nc.remove(n.id),
                      background: Container(
                        decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(22)),
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete_rounded, color: Colors.white),
                      ),
                      child: AppCard(
                        radius: 22,
                        padding: const EdgeInsets.all(14),
                        color: n.read ? Colors.white : AppColors.pinkTint,
                        onTap: () {
                          nc.markRead(n.id);
                          if (n.orderId != null) Navigator.of(context).pushNamed('/tracking', arguments: n.orderId);
                        },
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(color: color.withValues(alpha: .15), borderRadius: BorderRadius.circular(15)),
                            child: Icon(icon, color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Expanded(child: Text(n.title(isAr), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
                                if (!n.read)
                                  Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                              ]),
                              const SizedBox(height: 2),
                              Text(n.body(isAr), style: const TextStyle(color: AppColors.gray, fontSize: 12.5, height: 1.4)),
                              const SizedBox(height: 4),
                              Text('${context.shortDate(n.createdAt)} · ${context.time(n.createdAt)}',
                                  style: const TextStyle(color: AppColors.gray, fontSize: 10.5)),
                            ]),
                          ),
                        ]),
                      ),
                    ).animate(delay: (40 * (i % 8)).ms).fadeIn().slideY(begin: .08, end: 0);
                  },
                ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Help ─────────────────────────
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('help_support'), subtitle: context.t('help_sub')),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 40 + MediaQuery.paddingOf(context).bottom),
            children: [
              Row(children: [
                Expanded(
                  child: _contact(context, Icons.call_rounded, AppColors.teal, context.t('call_us'), AppConfig.supportPhone,
                      () async {
                    final ok = await launchUrl(Uri.parse('tel:${AppConfig.supportPhone}'));
                    if (!ok && context.mounted) AppToast.error(context.t('cannot_call'));
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _contact(context, Icons.chat_bubble_rounded, AppColors.primary, context.t('live_chat'), context.t('available_247'),
                      () => AppToast.info(context.t('chat_soon'), context.t('chat_soon_sub'))),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
                child: Text(context.t('faq'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              for (var i = 1; i <= 6; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    radius: 22,
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        iconColor: AppColors.primary,
                        collapsedIconColor: AppColors.gray,
                        title: Text(context.t('faq_q$i'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(context.t('faq_a$i'), style: const TextStyle(color: AppColors.gray, height: 1.6, fontSize: 13)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate(delay: (50 * i).ms).fadeIn().slideY(begin: .06, end: 0),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _contact(BuildContext context, IconData i, Color c, String t, String s, VoidCallback f) => AppCard(
        radius: 26,
        onTap: f,
        child: Column(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.withValues(alpha: .14), shape: BoxShape.circle),
            child: Icon(i, color: c, size: 27),
          ),
          const SizedBox(height: 10),
          Text(t, style: const TextStyle(fontWeight: FontWeight.w900)),
          Text(s, style: const TextStyle(color: AppColors.gray, fontSize: 12)),
        ]),
      );
}

// ───────────────────────── About ─────────────────────────
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    Widget section(String t, String b) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.t(t), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 8),
              Text(context.t(b), style: const TextStyle(color: AppColors.gray, height: 1.7, fontSize: 13)),
            ]),
          ),
        );
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('about_terms'), subtitle: '${context.t('version')} ${context.digits(AppConfig.version)}'),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 18, 16, 40 + MediaQuery.paddingOf(context).bottom),
            children: [
              section('terms_title', 'terms_body'),
              section('privacy_title', 'privacy_body'),
              section('refund_title', 'refund_body'),
            ],
          ),
        ),
      ]),
    );
  }
}

// ───────────────────────── Edit profile ─────────────────────────
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  String? _err;

  @override
  void initState() {
    super.initState();
    final u = context.read<SessionController>().user;
    _name = TextEditingController(text: u?.name ?? '');
    _email = TextEditingController(text: u?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = context.watch<SessionController>().user;
    return Scaffold(
      body: Column(children: [
        AppHeader(title: context.t('edit_profile')),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ResponsiveBody(
              maxWidth: 480,
              child: Column(children: [
                Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primaryDark]),
                    shape: BoxShape.circle,
                    boxShadow: AppColors.softShadow(AppColors.primary, .3),
                  ),
                  child: Text(u?.initials ?? '?', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 24),
                AppCard(
                  radius: 28,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.t('full_name'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 8),
                    TextField(controller: _name, decoration: InputDecoration(errorText: _err)),
                    const SizedBox(height: 16),
                    Text(context.t('email_optional'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                    const SizedBox(height: 8),
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress, textDirection: TextDirection.ltr),
                    if ((u?.phone ?? '').isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(context.t('phone_label'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      const SizedBox(height: 8),
                      TextField(
                        enabled: false,
                        controller: TextEditingController(text: context.digits(u!.phone)),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 22),
                PrimaryButton(
                  label: context.t('save'),
                  onTap: () async {
                    if (_name.text.trim().length < 3) {
                      setState(() => _err = context.t('err_name'));
                      return;
                    }
                    final nav = Navigator.of(context);
                    await context.read<SessionController>().updateProfile(name: _name.text.trim(), email: _email.text.trim());
                    AppToast.success(context.t('profile_saved'));
                    nav.pop();
                  },
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
