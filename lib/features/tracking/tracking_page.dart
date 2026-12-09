import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/app_toast.dart';
import '../../core/widgets/common.dart';
import '../orders/domain/order.dart';
import '../orders/presentation/orders_controller.dart';
import '../rewards/reward_widgets.dart';

class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key, required this.orderId});
  final String orderId;

  /// Store -> door as a smooth arc (looks like a real road path). Real app: polyline from a routing API.
  List<LatLng> _route(AppOrder o) {
    final a = LatLng(AppConfig.storeLat, AppConfig.storeLng);
    final b = LatLng(o.lat, o.lng);
    final dLat = b.latitude - a.latitude;
    final dLng = b.longitude - a.longitude;
    // control point pushed sideways (perpendicular to the straight line) => gentle curve
    final ctrl = LatLng(
      (a.latitude + b.latitude) / 2 - dLng * .22,
      (a.longitude + b.longitude) / 2 + dLat * .22,
    );
    const n = 28;
    return [
      for (var i = 0; i <= n; i++)
        () {
          final t = i / n, u = 1 - t;
          return LatLng(
            u * u * a.latitude + 2 * u * t * ctrl.latitude + t * t * b.latitude,
            u * u * a.longitude +
                2 * u * t * ctrl.longitude +
                t * t * b.longitude,
          );
        }()
    ];
  }

  LatLng _along(List<LatLng> pts, double t) {
    double len(LatLng a, LatLng b) =>
        const Distance().as(LengthUnit.Meter, a, b);
    final segs = [
      for (var i = 0; i < pts.length - 1; i++) len(pts[i], pts[i + 1])
    ];
    final total = segs.fold(0.0, (a, b) => a + b);
    if (total == 0) return pts.last;
    var d = total * t;
    for (var i = 0; i < segs.length; i++) {
      if (d <= segs[i] || i == segs.length - 1) {
        final f = segs[i] == 0 ? 0.0 : (d / segs[i]).clamp(0.0, 1.0);
        return LatLng(
          pts[i].latitude + (pts[i + 1].latitude - pts[i].latitude) * f,
          pts[i].longitude + (pts[i + 1].longitude - pts[i].longitude) * f,
        );
      }
      d -= segs[i];
    }
    return pts.last;
  }

  @override
  Widget build(BuildContext context) {
    final oc = context.watch<OrdersController>();
    final order = oc.byId(orderId);
    if (order == null) {
      return Scaffold(
          body: Column(children: [
        AppHeader(title: context.t('track_order')),
        const Spacer()
      ]));
    }
    final now = oc.now;
    final stage = order.stage(now);
    final delivered = order.phase(now) == OrderPhase.delivered;
    final route = _route(order);
    final progress = delivered ? 1.0 : order.courierProgress(now);
    final courierPos = _along(route, stage < 3 ? 0 : progress);
    final courier = Courier.all[order.courierIdx % Courier.all.length];
    final isAr = context.isAr;
    final eta = order.etaMinutes(now);
    final top = MediaQuery.paddingOf(context).top;

    final bounds = LatLngBounds.fromPoints(route);

    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: FlutterMap(
            options: MapOptions(
              // the bottom sheet covers ~half the screen, so keep the route in the upper part
              initialCameraFit: CameraFit.bounds(
                bounds: bounds,
                padding: EdgeInsets.fromLTRB(
                    56, top + 90, 56, MediaQuery.sizeOf(context).height * .5),
              ),
            ),
            children: [
              TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.freshmarket.app'),
              PolylineLayer(polylines: [
                Polyline(
                    points: route,
                    strokeWidth: 6,
                    color: AppColors.primary,
                    pattern: StrokePattern.dashed(segments: const [12, 8])),
              ]),
              MarkerLayer(markers: [
                Marker(
                  point: route.first,
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                        color: AppColors.plum,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3)),
                    child: const Icon(Icons.storefront_rounded,
                        color: Colors.white, size: 18),
                  ),
                ),
                Marker(
                  point: route.last,
                  width: 48,
                  height: 48,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: .25),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                            color: AppColors.teal,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3)),
                        child: const Icon(Icons.home_rounded,
                            color: Colors.white, size: 12),
                      ),
                    ),
                  ),
                ),
                Marker(
                  point: courierPos,
                  width: 100,
                  height: 80,
                  child: Column(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: AppColors.softShadow(AppColors.primary, .5),
                      ),
                      child: const Icon(Icons.two_wheeler_rounded,
                          color: Colors.white),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 1.1),
                        duration: 800.ms),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.plum,
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(
                          '${context.t('captain')} ${courier.name(isAr).split(' ').first}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
              ]),
            ],
          ),
        ),
        Positioned(
          top: top + 10,
          left: 16,
          right: 16,
          child: Row(children: [
            GlassButton(
              icon: Icons.home_rounded,
              solid: true,
              onTap: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil(Routes.shell, (r) => false),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: AppColors.softShadow(Colors.black, .12),
                ),
                child: Row(children: [
                  Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                              color: AppColors.teal, shape: BoxShape.circle))
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .fade(begin: .3, end: 1, duration: 700.ms),
                  const SizedBox(width: 8),
                  Text(context.t('live_tracking'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 13.5)),
                  const Spacer(),
                  Text('#${order.id}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                          color: AppColors.gray,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
            const SizedBox(width: 10),
            GlassButton(
                icon: context.backIcon,
                solid: true,
                onTap: () => Navigator.maybePop(context)),
          ]),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: DraggableScrollableSheet(
              initialChildSize: .46,
              minChildSize: .3,
              maxChildSize: .92,
              builder: (c, scroll) => Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: AppColors.softShadow(Colors.black, .2),
                ),
                child: ListView(
                  controller: scroll,
                  padding: EdgeInsets.fromLTRB(
                      18, 0, 18, 24 + MediaQuery.paddingOf(context).bottom),
                  children: [
                    const SheetHandle(),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.pinkTint,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: .25)),
                      ),
                      child: Row(children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                              color: AppColors.pinkSoft,
                              borderRadius: BorderRadius.circular(17)),
                          child: Icon(
                              delivered
                                  ? Icons.check_circle_rounded
                                  : Icons.timer_outlined,
                              color: AppColors.primary,
                              size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.t('eta_title'),
                                    style: const TextStyle(
                                        color: AppColors.gray, fontSize: 12)),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Text(
                                    delivered
                                        ? context.t('status_delivered')
                                        : context.t('arrives_in', {
                                            'n': context.nf(eta.clamp(1, 99))
                                          }),
                                    key: ValueKey(delivered ? -1 : eta),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18),
                                  ),
                                ),
                              ]),
                        ),
                        if (!delivered)
                          Pill(
                              context.t(stage >= 4
                                  ? 'on_your_way'
                                  : 'preparing_short'),
                              bg: AppColors.amber,
                              fg: AppColors.ink,
                              size: 11),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    // Gift card: appears when the order is delivered and not claimed yet.
                    GiftBanner(order: order),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: AppColors.grayLight,
                          borderRadius: BorderRadius.circular(24)),
                      child: Row(children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(colors: [
                              AppColors.primaryLight,
                              AppColors.primaryDark
                            ]),
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: Center(
                            child: Text(courier.name(isAr).substring(0, 1),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 22)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Flexible(
                                    child: Text(courier.name(isAr),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15)),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.star_rounded,
                                      color: AppColors.amber, size: 16),
                                  Text(context.nf(courier.rating),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12.5)),
                                ]),
                                Text(context.t('courier_role'),
                                    style: const TextStyle(
                                        color: AppColors.gray, fontSize: 11.5)),
                              ]),
                        ),
                        _circleBtn(Icons.chat_bubble_rounded, AppColors.primary,
                            AppColors.pinkSoft, () {
                          AppToast.info(context.t('chat_soon'),
                              context.t('chat_soon_sub'));
                        }),
                        const SizedBox(width: 8),
                        // Decorative only: no phone app, no real number (demo).
                        _circleBtn(
                            Icons.call_rounded, Colors.white, AppColors.primary,
                            () {
                          AppToast.info(
                            context.t(
                                'calling_courier', {'n': courier.name(isAr)}),
                            context.t('calling_courier_sub'),
                          );
                        }),
                      ]),
                    ),
                    const SizedBox(height: 22),
                    Text(context.t('stages_title'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 15)),
                    const SizedBox(height: 14),
                    for (var i = 0; i < 6; i++)
                      _TimelineRow(
                        index: i,
                        stage: stage,
                        last: i == 5,
                        time: i <= stage
                            ? context.time(order.stageTime(i))
                            : context.time(order.stageTime(i)),
                        expected: i > stage,
                      ),
                    const Divider(height: 28),
                    Row(children: [
                      Expanded(
                        child: Pressable(
                          onTap: () =>
                              Navigator.of(context).pushNamed(Routes.help),
                          child: Row(children: [
                            const Icon(Icons.headset_mic_outlined,
                                color: AppColors.gray, size: 19),
                            const SizedBox(width: 6),
                            Text(context.t('support_help'),
                                style: const TextStyle(
                                    color: AppColors.gray,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5)),
                          ]),
                        ),
                      ),
                      Pressable(
                        onTap: () => Navigator.of(context).pushNamed(
                            Routes.orderDetails,
                            arguments: order.id),
                        child: Text(context.t('invoice_details'),
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5)),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _circleBtn(IconData i, Color fg, Color bg, VoidCallback f) =>
      Pressable(
        onTap: f,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(i, color: fg, size: 21),
        ),
      );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow(
      {required this.index,
      required this.stage,
      required this.last,
      required this.time,
      required this.expected});
  final int index;
  final int stage;
  final bool last;
  final String time;
  final bool expected;

  @override
  Widget build(BuildContext context) {
    final done = index < stage || (index == 5 && stage == 5);
    final current = index == stage && stage < 5;
    final color = done
        ? AppColors.teal
        : current
            ? AppColors.primary
            : AppColors.line;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 62,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              expected ? '${context.t('expected')} $time' : time,
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: current
                      ? AppColors.primary
                      : (done ? AppColors.teal : AppColors.gray)),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(context.t('tl_$index'),
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: (done || current)
                              ? AppColors.ink
                              : AppColors.gray)),
                ),
                if (current) ...[
                  const SizedBox(width: 6),
                  Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                              color: AppColors.primary, shape: BoxShape.circle))
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .fade(begin: .3, end: 1, duration: 600.ms),
                  const SizedBox(width: 4),
                  Text(context.t('now'),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w900)),
                ],
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 16),
                child: Text(context.t('tl_${index}_s'),
                    style: const TextStyle(
                        color: AppColors.gray, fontSize: 11.5, height: 1.4)),
              ),
            ]),
          ),
        ),
        SizedBox(
          width: 34,
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: (done || current) ? color : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
                boxShadow: current
                    ? AppColors.softShadow(AppColors.primary, .4)
                    : null,
              ),
              child: Icon(
                done
                    ? Icons.check_rounded
                    : current
                        ? Icons.two_wheeler_rounded
                        : Icons.home_rounded,
                size: 15,
                color: (done || current) ? Colors.white : AppColors.gray,
              ),
            ),
            if (!last)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 3,
                  color: done ? AppColors.teal : AppColors.line,
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
