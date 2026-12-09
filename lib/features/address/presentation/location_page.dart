import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../auth/presentation/session_controller.dart';
import '../../lists/lists_controller.dart';
import '../../orders/presentation/orders_controller.dart';
import '../../catalog/domain/catalog.dart';
import '../data/places_data.dart';
import '../domain/address.dart';
import '../domain/delivery_zone.dart';
import 'address_controller.dart';

class LocationArgs {
  const LocationArgs({this.setup = false, this.editId});

  /// true = first-time setup after login (goes to the shell when confirmed).
  final bool setup;
  final String? editId;
}

/// One search suggestion: either a whole area or a street inside an area.
class _Hit {
  const _Hit(this.title, this.sub, this.lat, this.lng, this.area,
      {this.street});
  final String title, sub;
  final double lat, lng;
  final DeliveryArea area;

  /// Street name to pre-fill (null when the hit is an area).
  final String? street;
  bool get isArea => street == null;
}

class LocationPage extends StatefulWidget {
  const LocationPage({super.key, this.args = const LocationArgs()});
  final LocationArgs args;
  @override
  State<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage>
    with SingleTickerProviderStateMixin {
  final _map = MapController();
  final _search = TextEditingController();
  final _street = TextEditingController();
  final _building = TextEditingController();
  final _floor = TextEditingController();
  final _landmark = TextEditingController();
  late LatLng _center;
  late DeliveryArea _area;
  late final AnimationController _fly;
  double _zoom = 16;
  LatLng _flyFrom = const LatLng(0, 0);
  LatLng _flyTo = const LatLng(0, 0);
  double _flyZoomFrom = 16;
  String _type = 'home';
  List<_Hit> _results = [];
  bool _moving = false;
  bool _userMoved = false;
  bool _saving = false;
  String? _buildingErr;
  String? _streetErr;

  bool get _isEdit => widget.args.editId != null;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..addListener(_onFly)
      ..addStatusListener((st) {
        if (st == AnimationStatus.completed && mounted) {
          setState(() => _moving = false);
        }
      });
    final edit = widget.args.editId == null
        ? null
        : context
            .read<AddressController>()
            .items
            .where((a) => a.id == widget.args.editId)
            .firstOrNull;
    if (edit != null) {
      _center = LatLng(edit.lat, edit.lng);
      _area = PlacesData.areaOf(edit);
      _type = edit.type;
      // (language lookup is not allowed inside initState, so fill the street after the first frame)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _street.text = edit.street(context.isAr);
      });
      _building.text = edit.building;
      _floor.text = edit.floor;
      _landmark.text = edit.landmark;
    } else {
      _area = PlacesData.areas.first;
      _center = LatLng(_area.lat, _area.lng);
      // New address: ask for the area first (map then flies to it).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openAreaPicker();
      });
    }
  }

  @override
  void dispose() {
    _fly.dispose();
    _map.dispose();
    _search.dispose();
    _street.dispose();
    _building.dispose();
    _floor.dispose();
    _landmark.dispose();
    super.dispose();
  }

  void _onFly() {
    final t = Curves.easeInOutCubic.transform(_fly.value);
    final c = LatLng(
      _flyFrom.latitude + (_flyTo.latitude - _flyFrom.latitude) * t,
      _flyFrom.longitude + (_flyTo.longitude - _flyFrom.longitude) * t,
    );
    _map.move(c, _flyZoomFrom + (16 - _flyZoomFrom) * t);
  }

  /// Smoothly moves the map to a point (so choosing an area feels real).
  void _flyToPoint(LatLng to) {
    _flyFrom = _center;
    _flyTo = to;
    _flyZoomFrom = _zoom;
    _center = to;
    _userMoved = false;
    setState(() => _moving = true);
    _fly.forward(from: 0);
  }

  Future<void> _openAreaPicker() async {
    FocusScope.of(context).unfocus();
    final a = await showAppSheet<DeliveryArea>(
      context,
      (c) => _AreaPicker(selected: _area),
    );
    if (a == null || !mounted) return;
    setState(() {
      _area = a;
      _results = [];
      _search.clear();
    });
    _flyToPoint(LatLng(a.lat, a.lng));
  }

  List<_Hit> _searchHits(String q) {
    final isAr = context.isAr;
    return [
      for (final a in PlacesData.searchAreas(q))
        _Hit(
            a.name(isAr), DeliveryZones.of(a.zone).name(isAr), a.lat, a.lng, a),
      for (final p in PlacesData.search(q))
        _Hit(p.street(isAr), p.area(isAr), p.lat, p.lng,
            PlacesData.areaNearest(p.lat, p.lng),
            street: p.street(isAr)),
    ];
  }

  void _pick(_Hit h) {
    FocusScope.of(context).unfocus();
    setState(() {
      _area = h.area;
      _results = [];
      _search.clear();
      if (h.street != null) {
        _street.text = h.street!;
        _streetErr = null;
      }
    });
    _flyToPoint(LatLng(h.lat, h.lng));
  }

  Future<void> _confirm() async {
    final streetEmpty = _street.text.trim().isEmpty;
    final buildingEmpty = _building.text.trim().isEmpty;
    if (streetEmpty || buildingEmpty) {
      setState(() {
        _streetErr = streetEmpty ? context.t('err_street') : null;
        _buildingErr = buildingEmpty ? context.t('err_building') : null;
      });
      return;
    }
    final addresses = context.read<AddressController>();
    final session = context.read<SessionController>();
    final orders = context.read<OrdersController>();
    final lists = context.read<ListsController>();
    final catalog = context.read<CatalogRepository>();
    final nav = Navigator.of(context);
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));
    final id =
        widget.args.editId ?? DateTime.now().microsecondsSinceEpoch.toString();
    final street = _street.text.trim();
    final a = Address(
      id: id,
      type: _type,
      areaAr: _area.fullName(true),
      areaEn: _area.fullName(false),
      streetAr: street,
      streetEn: street,
      lat: _center.latitude,
      lng: _center.longitude,
      building: _building.text.trim(),
      floor: _floor.text.trim(),
      landmark: _landmark.text.trim(),
      areaId: _area.id,
    );
    if (widget.args.editId != null) {
      addresses.update(a);
    } else {
      addresses.add(a);
    }
    if (!mounted) return;
    if (widget.args.setup) {
      // first time on this account: give it a little history so it feels alive
      if (orders.orders.isEmpty &&
          lists.lists.isEmpty &&
          session.user != null) {
        orders.seedHistory(catalog, a);
        lists.seedDemo();
      }
      AppToast.success(context.t('location_saved'), _savedMessage(a));
      nav.pushNamedAndRemoveUntil(Routes.shell, (r) => false);
    } else {
      AppToast.success(context.t('location_saved'), _savedMessage(a));
      nav.pop(a);
    }
  }

  String _savedMessage(Address a) =>
      '${a.line(context.isAr)} • ${context.t('fee_pill', {
            'a': context.money(_area.fee)
          })}';

  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    final top = MediaQuery.paddingOf(context).top;
    // Map area above the sheet; scales with the screen so the pin never hides behind it.
    final mapBottom = (MediaQuery.sizeOf(context).height * .45)
        .clamp(260.0, 420.0)
        .toDouble();
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            bottom: mapBottom,
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 16,
                onPositionChanged: (pos, gesture) {
                  _zoom = pos.zoom;
                  if (gesture) {
                    _center = pos.center;
                    _userMoved = true;
                    if (!_moving) setState(() => _moving = true);
                  }
                },
                onMapEvent: (e) {
                  if (e is MapEventMoveEnd || e is MapEventFlingAnimationEnd) {
                    // Only a finger drag changes the area (programmatic flights do not).
                    if (!_userMoved) return;
                    _userMoved = false;
                    setState(() {
                      _moving = false;
                      _area = PlacesData.areaNearest(
                          _center.latitude, _center.longitude);
                    });
                  }
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.freshmarket.app',
                ),
              ],
            ),
          ),
          // center pin
          Positioned.fill(
            bottom: mapBottom,
            child: IgnorePointer(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 54),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.plum,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(context.t('deliver_here'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(width: 6),
                          Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                  color: AppColors.amber,
                                  shape: BoxShape.circle)),
                        ]),
                      ),
                      const SizedBox(height: 4),
                      AnimatedSlide(
                        duration: const Duration(milliseconds: 200),
                        offset: Offset(0, _moving ? -.25 : 0),
                        child: const Icon(Icons.location_on_rounded,
                            color: AppColors.primary, size: 54),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _moving ? 8 : 16,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // search
          Positioned(
            top: top + 10,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Row(
                  children: [
                    if (!widget.args.setup)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: _roundBtn(
                            context.backIcon, () => Navigator.pop(context)),
                      ),
                    Expanded(
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: AppColors.softShadow(Colors.black, .14),
                        ),
                        child: Row(children: [
                          const Icon(Icons.search_rounded,
                              color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _search,
                              onChanged: (v) =>
                                  setState(() => _results = _searchHits(v)),
                              decoration: InputDecoration(
                                hintText: context.t('search_address'),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_search.text.isNotEmpty)
                            GestureDetector(
                              onTap: () => setState(() {
                                _search.clear();
                                _results = [];
                              }),
                              child: const Icon(Icons.close_rounded,
                                  color: AppColors.gray, size: 20),
                            ),
                        ]),
                      ),
                    ),
                  ],
                ),
                if (_results.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    constraints: const BoxConstraints(maxHeight: 260),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: AppColors.softShadow(Colors.black, .14),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final h = _results[i];
                        return ListTile(
                          leading: Icon(
                              h.isArea
                                  ? Icons.location_city_rounded
                                  : Icons.place_outlined,
                              color: AppColors.primary),
                          title: Text(h.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 14)),
                          subtitle:
                              Text(h.sub, style: const TextStyle(fontSize: 12)),
                          onTap: () => _pick(h),
                        );
                      },
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .slideY(begin: -.05, end: 0),
              ],
            ),
          ),
          // sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: ResponsiveBody(
              maxWidth: 640,
              child: Container(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .72),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: AppColors.softShadow(Colors.black, .18),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      20, 0, 20, 16 + MediaQuery.paddingOf(context).bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SheetHandle(),
                      _areaSelector(context),
                      const Divider(height: 26),
                      _field(context.t('street_name'), _street,
                          hint: context.t('street_hint'),
                          err: _streetErr, onChanged: (_) {
                        if (_streetErr != null) {
                          setState(() => _streetErr = null);
                        }
                      }),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _field(context.t('building'), _building,
                                hint: context.t('building_hint'),
                                err: _buildingErr, onChanged: (_) {
                              if (_buildingErr != null)
                                setState(() => _buildingErr = null);
                            }),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              flex: 2,
                              child: _field(context.t('floor'), _floor,
                                  hint: context.t('floor_hint'))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _field(context.t('landmark'), _landmark,
                          hint: context.t('landmark_hint')),
                      const SizedBox(height: 14),
                      Text(context.t('address_type'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(children: [
                        _typeChip(
                            'home', Icons.home_rounded, context.t('home')),
                        const SizedBox(width: 8),
                        _typeChip(
                            'work', Icons.work_rounded, context.t('work')),
                        const SizedBox(width: 8),
                        _typeChip('other', Icons.apartment_rounded,
                            context.t('other')),
                      ]),
                      const SizedBox(height: 18),
                      PrimaryButton(
                        label: context.t('confirm_location'),
                        icon: Icons.check_circle_outline_rounded,
                        loading: _saving,
                        onTap: _confirm,
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate()
                .slideY(
                    begin: .3,
                    end: 0,
                    duration: 450.ms,
                    curve: Curves.easeOutCubic)
                .fadeIn(),
          ),
        ],
      ),
    );
  }

  /// Tappable "area" row: shows the chosen area and ITS delivery fee.
  Widget _areaSelector(BuildContext context) {
    final isAr = context.isAr;
    return Pressable(
      onTap: _openAreaPicker,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.pinkTint,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: .25)),
        ),
        child: Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.pinkSoft,
                borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.place_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey(_area.id),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('area'),
                      style: const TextStyle(
                          color: AppColors.gray, fontSize: 11.5)),
                  Text(_area.fullName(isAr),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 16)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    Pill(
                      context.t('fee_pill', {'a': context.money(_area.fee)}),
                      bg: AppColors.amberSoft,
                      fg: const Color(0xFFB07A00),
                      icon: Icons.local_shipping_rounded,
                    ),
                  ]),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.expand_more_rounded, color: AppColors.primary),
            Text(context.t('change'),
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800)),
          ]),
        ]),
      ),
    );
  }

  Widget _roundBtn(IconData i, VoidCallback f) => Pressable(
        onTap: f,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.plum,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppColors.softShadow(Colors.black, .14),
          ),
          child: Icon(i, color: Colors.white),
        ),
      );

  Widget _field(String label, TextEditingController c,
      {String? hint, String? err, ValueChanged<String>? onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: c,
          onChanged: onChanged,
          decoration:
              InputDecoration(hintText: hint, errorText: err, isDense: true),
        ),
      ],
    );
  }

  Widget _typeChip(String id, IconData icon, String label) {
    final sel = _type == id;
    return Expanded(
      child: Pressable(
        haptic: true,
        onTap: () => setState(() => _type = id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 46,
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : AppColors.grayLight,
            borderRadius: BorderRadius.circular(16),
            boxShadow: sel ? AppColors.softShadow(AppColors.primary, .3) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: sel ? Colors.white : AppColors.gray),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: sel ? Colors.white : AppColors.ink)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet with every delivery area grouped by governorate.
class _AreaPicker extends StatelessWidget {
  const _AreaPicker({required this.selected});
  final DeliveryArea selected;

  @override
  Widget build(BuildContext context) {
    final isAr = context.isAr;
    return SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .82),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(context.t('choose_area'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 19)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(context.t('area_fee_hint'),
                  style: const TextStyle(
                      color: AppColors.gray, fontSize: 12.5, height: 1.4)),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final zone in DeliveryZones.all.values)
                    if (PlacesData.areas.any((a) => a.zone == zone.id)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                        child: Text(zone.name(isAr),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                                color: AppColors.plum)),
                      ),
                      for (final a
                          in PlacesData.areas.where((a) => a.zone == zone.id))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Pressable(
                            onTap: () => Navigator.pop(context, a),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: a.id == selected.id
                                    ? AppColors.pinkSoft
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                    color: a.id == selected.id
                                        ? AppColors.primary
                                        : AppColors.line,
                                    width: a.id == selected.id ? 1.8 : 1.2),
                              ),
                              child: Row(children: [
                                Icon(
                                    a.id == selected.id
                                        ? Icons.check_circle_rounded
                                        : Icons.place_outlined,
                                    color: a.id == selected.id
                                        ? AppColors.primary
                                        : AppColors.gray,
                                    size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(a.name(isAr),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14.5)),
                                ),
                                const SizedBox(width: 8),
                                Pill(
                                  context.money(a.fee),
                                  bg: AppColors.amberSoft,
                                  fg: const Color(0xFFB07A00),
                                  icon: Icons.local_shipping_rounded,
                                ),
                              ]),
                            ),
                          ),
                        ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
