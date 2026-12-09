import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

enum ToastType { success, error, info, order, offer }

/// Glassy top-of-screen banner (replaces SnackBar everywhere).
/// Slides down, blurs what is behind it, can be swiped up to dismiss
/// and tapped to navigate.
class AppToast {
  AppToast._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static OverlayEntry? _entry;
  static GlobalKey<_ToastViewState>? _viewKey;

  static void show({
    required String title,
    String? message,
    ToastType type = ToastType.info,
    VoidCallback? onTap,
    Duration duration = const Duration(milliseconds: 3200),
  }) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;
    _removeNow();
    final key = GlobalKey<_ToastViewState>();
    _viewKey = key;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        key: key,
        title: title,
        message: message,
        type: type,
        duration: duration,
        onTap: onTap,
        onClosed: () {
          if (_entry == entry) {
            entry.remove();
            _entry = null;
            _viewKey = null;
          }
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
    HapticFeedback.lightImpact();
  }

  static void _removeNow() {
    _entry?.remove();
    _entry = null;
    _viewKey = null;
  }

  static void success(String title, [String? message]) =>
      show(title: title, message: message, type: ToastType.success);
  static void error(String title, [String? message]) =>
      show(title: title, message: message, type: ToastType.error);
  static void info(String title, [String? message]) =>
      show(title: title, message: message, type: ToastType.info);
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    super.key,
    required this.title,
    required this.type,
    required this.duration,
    required this.onClosed,
    this.message,
    this.onTap,
  });

  final String title;
  final String? message;
  final ToastType type;
  final Duration duration;
  final VoidCallback? onTap;
  final VoidCallback onClosed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 320),
  );
  late final AnimationController _timer =
      AnimationController(vsync: this, duration: widget.duration);
  double _drag = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _in.forward();
    _timer.forward();
    _timer.addStatusListener((s) {
      if (s == AnimationStatus.completed) _close();
    });
  }

  Future<void> _close() async {
    if (_closing || !mounted) return;
    _closing = true;
    await _in.reverse();
    widget.onClosed();
  }

  @override
  void dispose() {
    _in.dispose();
    _timer.dispose();
    super.dispose();
  }

  (IconData, Color) get _style {
    switch (widget.type) {
      case ToastType.success:
        return (Icons.check_rounded, AppColors.teal);
      case ToastType.error:
        return (Icons.priority_high_rounded, AppColors.danger);
      case ToastType.order:
        return (Icons.delivery_dining_rounded, AppColors.primary);
      case ToastType.offer:
        return (Icons.local_offer_rounded, AppColors.amber);
      case ToastType.info:
        return (Icons.notifications_rounded, AppColors.plum);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;
    final top = MediaQuery.paddingOf(context).top + 10;
    final curved = CurvedAnimation(
      parent: _in,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, top, 16, 0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AnimatedBuilder(
              animation: Listenable.merge([curved, _in]),
              builder: (context, child) {
                final dy = (1 - curved.value) * -140 + _drag;
                return Opacity(
                  opacity: _in.value.clamp(0.0, 1.0),
                  child: Transform.translate(offset: Offset(0, dy), child: child),
                );
              },
              child: GestureDetector(
                onTap: () {
                  widget.onTap?.call();
                  _close();
                },
                onVerticalDragUpdate: (d) {
                  setState(() => _drag = (_drag + d.delta.dy).clamp(-200.0, 12.0));
                },
                onVerticalDragEnd: (d) {
                  if (_drag < -24 || (d.primaryVelocity ?? 0) < -300) {
                    _close();
                  } else {
                    setState(() => _drag = 0);
                  }
                },
                child: Material(
                  type: MaterialType.transparency,
                  child: _glass(icon, color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _glass(IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: .22),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.white.withValues(alpha: .86),
                  Colors.white.withValues(alpha: .62),
                ],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withValues(alpha: .9), width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withValues(alpha: .75)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: .4),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: AppColors.ink,
                              ),
                            ),
                            if (widget.message != null && widget.message!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  widget.message!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: AppColors.ink.withValues(alpha: .65),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedBuilder(
                  animation: _timer,
                  builder: (_, __) => Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: 1 - _timer.value,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color.withValues(alpha: .15), color],
                          ),
                        ),
                      ),
                    ),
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
