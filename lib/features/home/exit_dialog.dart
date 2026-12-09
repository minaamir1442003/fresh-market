import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/common.dart';

/// بوب أب الخروج من التطبيق. بترجع true لو المستخدم اختار الخروج.
Future<bool> showExitDialog(BuildContext context) async {
  final r = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'exit',
    barrierColor: AppColors.plumDeep.withValues(alpha: .55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, __, ___) => const _ExitDialog(),
    transitionBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(
          parent: anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
            scale: Tween(begin: .85, end: 1.0).animate(curved), child: child),
      );
    },
  );
  return r ?? false;
}

class _ExitDialog extends StatelessWidget {
  const _ExitDialog();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.plumDeep.withValues(alpha: .35),
                blurRadius: 40,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // أيقونة دايرية بحلقة ناعمة حواليها
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.pinkSoft,
                ),
                child: Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.headerGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: .4),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.logout_rounded,
                        color: Colors.white, size: 32),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.t('exit_app_title'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.t('exit_app_msg'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: AppColors.gray,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  // زر الخروج (هادي)
                  Expanded(
                    child: _DialogButton(
                      label: context.t('exit'),
                      filled: false,
                      onTap: () => Navigator.pop(context, true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // زر البقاء (بارز)
                  Expanded(
                    child: _DialogButton(
                      label: context.t('stay'),
                      filled: true,
                      onTap: () => Navigator.pop(context, false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton(
      {required this.label, required this.filled, required this.onTap});
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      haptic: true,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: filled ? AppColors.headerGradient : null,
          color: filled ? null : AppColors.grayLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .32),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: filled ? Colors.white : AppColors.plum,
          ),
        ),
      ),
    );
  }
}
