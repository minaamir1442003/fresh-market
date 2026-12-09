import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_colors.dart';
import '../utils/ext.dart';

/// Tap target that gently scales down while pressed.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = .95,
    this.haptic = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: enabled ? () => _set(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Main call-to-action button (gradient, press animation, loading state).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.loading = false,
    this.color,
    this.height = 56,
    this.outlined = false,
    this.trailing,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final Color? color;
  final double height;
  final bool outlined;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final c = color ?? AppColors.primary;
    return Pressable(
      onTap: (disabled || loading) ? null : onTap,
      haptic: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: height,
        decoration: BoxDecoration(
          gradient: outlined || disabled
              ? null
              : LinearGradient(colors: [c, Color.lerp(c, Colors.black, .18)!]),
          color: disabled ? AppColors.line : (outlined ? Colors.white : null),
          borderRadius: BorderRadius.circular(height / 2.6),
          border: outlined ? Border.all(color: c, width: 1.5) : null,
          boxShadow: outlined || disabled ? null : AppColors.softShadow(c, .35),
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: loading
                ? const SizedBox(
                    key: ValueKey('l'),
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.6, color: Colors.white),
                  )
                : FittedBox(
                    key: const ValueKey('t'),
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon,
                              color: outlined ? c : Colors.white, size: 22),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: TextStyle(
                            color: disabled
                                ? AppColors.gray
                                : (outlined ? c : Colors.white),
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        if (trailing != null) ...[
                          const SizedBox(width: 8),
                          trailing!
                        ],
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Section heading with optional "see all" action.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title,
      {super.key, this.actionLabel, this.onAction, this.trailing, this.icon});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
          ],
          Text(title,
              style:
                  const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          const Spacer(),
          if (actionLabel != null)
            Pressable(
              onTap: onAction,
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Icon(context.chevron, size: 18, color: AppColors.primary),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 118,
              height: 118,
              decoration: const BoxDecoration(
                  color: AppColors.pinkSoft, shape: BoxShape.circle),
              child: Icon(icon, size: 54, color: AppColors.primary),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(
                begin: -6, end: 6, duration: 1800.ms, curve: Curves.easeInOut),
            const SizedBox(height: 22),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.gray, height: 1.5, fontSize: 13)),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 22),
              SizedBox(
                width: 220,
                child: PrimaryButton(
                    label: actionLabel!, onTap: onAction, height: 50),
              ),
            ],
          ],
        ).animate().fadeIn(duration: 400.ms).slideY(begin: .08, end: 0),
      ),
    );
  }
}

/// Shimmering placeholder block.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.width, this.height = 16, this.radius = 12});
  final double? width;
  final double height;
  final double radius;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(radius),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(
          duration: 1200.ms,
          color: Colors.white.withValues(alpha: .8),
        );
  }
}

/// Centres content and caps its width on tablets / web.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 640});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) {
    // heightFactor: 1 => wraps the child's height instead of expanding to fill the parent.
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 44,
          height: 5,
          margin: const EdgeInsets.only(top: 10, bottom: 14),
          decoration: BoxDecoration(
            color: AppColors.line,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      );
}

Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder,
    {bool scroll = true}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scroll,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: builder(c),
    ),
  );
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
      content: Text(message,
          style: const TextStyle(color: AppColors.gray, height: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child:
              Text(cancelLabel, style: const TextStyle(color: AppColors.gray)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              color: danger ? AppColors.danger : AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Small coloured pill used for tags / statuses.
class Pill extends StatelessWidget {
  const Pill(this.text,
      {super.key,
      this.bg = AppColors.pinkSoft,
      this.fg = AppColors.primary,
      this.icon,
      this.dot = false,
      this.size = 11});
  final String text;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final bool dot;
  final double size;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: size + 2, color: fg),
            const SizedBox(width: 4)
          ],
          Text(text,
              style: TextStyle(
                  color: fg, fontSize: size, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

/// White rounded card used across the app.
class AppCard extends StatelessWidget {
  const AppCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.margin,
      this.color,
      this.border,
      this.radius = 24,
      this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final BoxBorder? border;
  final double radius;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final box = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: AppColors.cardShadow,
      ),
      child: child,
    );
    return onTap == null
        ? box
        : Pressable(onTap: onTap, scale: .98, child: box);
  }
}
