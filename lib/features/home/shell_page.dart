import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/common.dart';
import '../cart/presentation/cart_widgets.dart';
import '../cart/presentation/cart_controller.dart';
import '../notifications/notification_router.dart';
import '../categories/categories_page.dart';
import '../offers/offers_page.dart';
import '../orders/presentation/orders_page.dart';
import '../promo/promo_dialog.dart';
import '../profile/profile_page.dart';
import 'exit_dialog.dart';
import 'home_page.dart';
import 'nav_controller.dart';

typedef _Tab = (IconData, IconData, String);

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationRouter.setShellReady(true);
      // Promo popup (every N-th launch). Skipped automatically if a notification
      // tap opened another screen on top of the home.
      if (mounted) PromoLauncher.maybeShow(context);
    });
  }

  @override
  void dispose() {
    NotificationRouter.setShellReady(false);
    super.dispose();
  }

  static const List<_Tab> _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'nav_home'),
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'nav_categories'),
    (Icons.local_offer_outlined, Icons.local_offer_rounded, 'nav_offers'),
    (Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'nav_orders'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'nav_account'),
  ];

  Future<void> _onBack() async {
    final nav = context.read<NavController>();
    // 1) لو فيه تاب قبل كده نرجعله (وآخر حاجة الرئيسية).
    if (nav.back()) return;
    // 2) لو إحنا في الرئيسية نسأل المستخدم قبل الخروج.
    final exit = await showExitDialog(context);
    if (exit) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    // الشاشة دي فوق الـ stack لما الـ Shell هو اللي ظاهر، فأي صفحة تانية
    // مفتوحة فوقه بتتقفل الأول بشكل طبيعي قبل ما الحدث ده يوصل هنا.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _buildShell(context),
    );
  }

  Widget _buildShell(BuildContext context) {
    final nav = context.watch<NavController>();
    final wide = context.screenW >= 900;
    final hasCart = context.select<CartController, bool>((c) => !c.isEmpty);

    final body = IndexedStack(
      index: nav.index,
      children: const [
        HomePage(),
        CategoriesPage(),
        OffersPage(),
        OrdersPage(),
        ProfilePage(),
      ],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: nav.index,
              onDestinationSelected: nav.go,
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              indicatorColor: AppColors.pinkSoft,
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              selectedLabelTextStyle: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w800),
              destinations: [
                for (final t in _tabs)
                  NavigationRailDestination(
                    icon: Icon(t.$1),
                    selectedIcon: Icon(t.$2),
                    label: Text(context.t(t.$3)),
                  ),
              ],
            ),
            Expanded(child: body),
          ],
        ),
        floatingActionButton:
            hasCart ? const SizedBox(width: 380, child: CartBar()) : null,
      );
    }

    return Scaffold(
      extendBody: true,
      body: body,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: hasCart
                        ? const Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: CartBar())
                        : const SizedBox(width: double.infinity),
                  ),
                  _NotchNavBar(
                    tabs: _tabs,
                    index: nav.index,
                    onTap: nav.go,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotchNavBar extends StatelessWidget {
  const _NotchNavBar({
    required this.tabs,
    required this.index,
    required this.onTap,
  });

  final List<_Tab> tabs;
  final int index;
  final ValueChanged<int> onTap;

  static const double _barH = 74;
  static const double _fabR = 31; // نص قطر الزر البارز
  static const double _fabLift = 12; // مركز الزر فوق حافة الشريط بقد إيه
  static const double _notchGap = 7; // مسافة بين الزر والانحناء
  static const double _bowlHalfW = 58; // نص عرض الانحناء
  static const int _centerIndex = 2;

  // الجزء اللي الزر بيطلع بيه فوق الشريط
  static const double _overflowTop = _fabR + _fabLift;

  @override
  Widget build(BuildContext context) {
    final selectedCenter = index == _centerIndex;
    final centerTab = tabs[_centerIndex];

    Widget side(int i) => Expanded(
          child: _SideItem(
            tab: tabs[i],
            selected: index == i,
            onTap: () => onTap(i),
          ),
        );

    final centerLabel = context.t(centerTab.$3);

    // بنحدد أقصى تكبير للخط جوه الشريط عشان الأسماء ما تكسرش التصميم
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: SizedBox(
        // ارتفاع كامل يشمل الجزء البارز عشان الضغط على الزر يشتغل
        height: _barH + _overflowTop,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // الشريط الأبيض
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _barH,
              child: CustomPaint(
                painter: _NotchBarPainter(
                  fabR: _fabR,
                  fabLift: _fabLift,
                  gap: _notchGap,
                  bowlHalfW: _bowlHalfW,
                ),
                child: Row(
                  children: [
                    side(0),
                    side(1),
                    // مكان فاضي للزر اللي في النص
                    const SizedBox(width: _bowlHalfW * 2 - 16),
                    side(3),
                    side(4),
                  ],
                ),
              ),
            ),
            // اسم التاب اللي في النص (تحت الزر البارز)
            Positioned(
              left: 0,
              right: 0,
              bottom: 9,
              child: Center(
                child: Pressable(
                  onTap: () => onTap(_centerIndex),
                  haptic: true,
                  child: SizedBox(
                    width: _bowlHalfW * 2 - 20,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        centerLabel,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.2,
                          fontWeight: selectedCenter
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: selectedCenter
                              ? AppColors.primary
                              : AppColors.plum.withValues(alpha: .72),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // الزر البارز
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  selected: selectedCenter,
                  label: context.t(centerTab.$3),
                  child: Pressable(
                    onTap: () => onTap(_centerIndex),
                    haptic: true,
                    child: _CenterButton(
                      radius: _fabR,
                      selected: selectedCenter,
                      icon: selectedCenter ? centerTab.$2 : centerTab.$1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// الزر الدايري البارز: gradient + لمعة من فوق + حلقة رفيعة لما يتختار.
class _CenterButton extends StatelessWidget {
  const _CenterButton({
    required this.radius,
    required this.selected,
    required this.icon,
  });

  final double radius;
  final bool selected;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final d = radius * 2;
    return AnimatedScale(
      scale: selected ? 1.0 : .94,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.headerGradient,
          border: Border.all(
            color: Colors.white.withValues(alpha: selected ? .55 : 0),
            width: 2.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: selected ? .45 : .28),
              blurRadius: selected ? 22 : 14,
              spreadRadius: selected ? 1 : 0,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // لمعة زجاجية خفيفة من فوق الشمال
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-.45, -.6),
                    radius: .9,
                    colors: [
                      Colors.white.withValues(alpha: .30),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                icon,
                key: ValueKey(icon),
                size: 28,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem(
      {required this.tab, required this.selected, required this.onTap});
  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: context.t(tab.$3),
      child: Pressable(
        onTap: onTap,
        haptic: true,
        child: Container(
          // لون شفاف عشان المنطقة كلها تستقبل الضغط
          color: Colors.transparent,
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // كبسولة ناعمة ورا الأيقونة لما التاب يتختار
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: 48,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: selected ? AppColors.pinkSoft : Colors.transparent,
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1.08 : 1,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      selected ? tab.$2 : tab.$1,
                      size: 24,
                      color: selected
                          ? AppColors.primary
                          : AppColors.plum.withValues(alpha: .72),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                // اسم الصفحة
                Text(
                  context.t(tab.$3),
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primary
                        : AppColors.plum.withValues(alpha: .72),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// بيرسم الكبسولة البيضا بانحناء ناعم في النص + ظل مزدوج + حافة لامعة.
class _NotchBarPainter extends CustomPainter {
  _NotchBarPainter({
    required this.fabR,
    required this.fabLift,
    required this.gap,
    required this.bowlHalfW,
  });

  final double fabR;
  final double fabLift;
  final double gap;
  final double bowlHalfW;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = h / 2;
    final cx = w / 2;

    // عمق الانحناء = المسافة اللي الزر بينزل بيها تحت حافة الشريط + فجوة
    final depth = (fabR - fabLift) + gap;
    final bw = bowlHalfW;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - bw, 0)
      ..cubicTo(cx - bw * .58, 0, cx - bw * .66, depth, cx, depth)
      ..cubicTo(cx + bw * .66, depth, cx + bw * .58, 0, cx + bw, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, r), radius: Radius.circular(r))
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();

    // ظل وردي ناعم واسع
    canvas.drawPath(
      path.shift(const Offset(0, 8)),
      Paint()
        ..color = AppColors.primary.withValues(alpha: .16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    // ظل غامق قريب يدي عمق
    canvas.drawShadow(
        path, AppColors.plumDeep.withValues(alpha: .22), 10, false);

    // جسم الشريط
    canvas.drawPath(path, Paint()..color = Colors.white);

    // حافة رفيعة تفصل الشريط عن الخلفية
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.line,
    );
  }

  @override
  bool shouldRepaint(_NotchBarPainter old) =>
      old.fabR != fabR ||
      old.fabLift != fabLift ||
      old.gap != gap ||
      old.bowlHalfW != bowlHalfW;
}
