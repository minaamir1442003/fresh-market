import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/services/local_notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/common.dart';
import '../../address/presentation/address_controller.dart';
import '../../address/presentation/location_page.dart';
import '../../notifications/presentation/notifications_controller.dart';
import 'session_controller.dart';

final _phoneRe = RegExp(r'^01[0125][0-9]{8}$');

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _focus = FocusNode();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // ask for notification permission once (needed for the OTP / order alerts)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocalNotificationService>().requestPermission();
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final v = _phone.text.trim();
    if (!_phoneRe.hasMatch(v)) {
      setState(() => _error = context.t('err_phone'));
      HapticFeedback.mediumImpact();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _loading = true;
    });
    final session = context.read<SessionController>();
    final notifs = context.read<NotificationsController>();
    await Future.delayed(const Duration(milliseconds: 900));
    final code = session.sendOtp(v);
    notifs.push(
      type: 'system',
      store: false,
      titleAr: 'كود التأكيد',
      titleEn: 'Verification code',
      bodyAr: 'كود التحقق الخاص بك هو $code. لا تشاركه مع أحد.',
      bodyEn: 'Your verification code is $code. Do not share it.',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushNamed(Routes.otp);
  }

  Future<void> _social(String provider) async {
    final session = context.read<SessionController>();
    final nav = Navigator.of(context);
    final address = context.read<AddressController>();
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    await session.socialLogin(provider);
    if (!mounted) return;
    setState(() => _loading = false);
    if (address.isEmpty) {
      nav.pushNamedAndRemoveUntil(Routes.location, (r) => false, arguments: const LocationArgs(setup: true));
    } else {
      nav.pushNamedAndRemoveUntil(Routes.shell, (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            _AuthHeader(
              child: Column(
                children: [
                  const AppLogo(size: 76).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 14),
                  Text(context.t('app_name'),
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(context.t('login_sub'),
                      style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 14)),
                ],
              ),
              trailing: const LangToggle(),
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: ResponsiveBody(
                maxWidth: 480,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: AppColors.softShadow(AppColors.plum, .14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('phone_label'),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 10),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: AppColors.grayLight,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: _error != null ? AppColors.danger : AppColors.line,
                            width: _error != null ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            const SizedBox(width: 16),
                            const Text('🇪🇬', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 8),
                            const Text('+20', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            Container(width: 1, height: 26, color: AppColors.line, margin: const EdgeInsets.symmetric(horizontal: 12)),
                            Expanded(
                              child: TextField(
                                controller: _phone,
                                focusNode: _focus,
                                keyboardType: TextInputType.phone,
                                textDirection: TextDirection.ltr,
                                maxLength: 11,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                onChanged: (_) {
                                  if (_error != null) setState(() => _error = null);
                                },
                                onSubmitted: (_) => _send(),
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 1),
                                decoration: const InputDecoration(
                                  counterText: '',
                                  hintText: '010 2345 6789',
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ).animate(target: _error != null ? 1 : 0).shake(hz: 6, offset: const Offset(6, 0), duration: 350.ms),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _error ?? context.t('otp_hint'),
                            key: ValueKey(_error),
                            style: TextStyle(
                              fontSize: 12,
                              color: _error != null ? AppColors.danger : AppColors.gray,
                              fontWeight: _error != null ? FontWeight.w700 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: context.t('send_code'),
                        icon: context.isAr ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                        loading: _loading,
                        onTap: _send,
                      ),
                      const SizedBox(height: 20),
                      Row(children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(context.t('or'), style: const TextStyle(color: AppColors.gray, fontSize: 12)),
                        ),
                        const Expanded(child: Divider()),
                      ]),
                      const SizedBox(height: 16),
                      _SocialButton(
                        label: context.t('continue_google'),
                        leading: const Text('G',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Color(0xFF4285F4))),
                        onTap: _loading ? null : () => _social('google'),
                      ),
                      const SizedBox(height: 10),
                      _SocialButton(
                        label: context.t('continue_apple'),
                        leading: const Icon(Icons.apple_rounded, size: 24),
                        onTap: _loading ? null : () => _social('apple'),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 450.ms).slideY(begin: .1, end: 0, curve: Curves.easeOutCubic),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
              child: Text(context.t('terms_note'),
                  textAlign: TextAlign.center, style: const TextStyle(color: AppColors.gray, fontSize: 11.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.leading, required this.onTap});
  final String label;
  final Widget leading;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line, width: 1.4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
          ],
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.child, this.trailing, this.leading});
  final Widget child;
  final Widget? trailing;
  final Widget? leading;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 70),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(48)),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: BgBubbles()),
          Column(
            children: [
              Row(children: [
                if (leading != null) leading!,
                const Spacer(),
                if (trailing != null) trailing!,
              ]),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared with OTP / register pages.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.child, this.trailing, this.leading});
  final Widget child;
  final Widget? trailing;
  final Widget? leading;
  @override
  Widget build(BuildContext context) => _AuthHeader(trailing: trailing, leading: leading, child: child);
}
