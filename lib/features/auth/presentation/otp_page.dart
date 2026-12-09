import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../address/presentation/address_controller.dart';
import '../../address/presentation/location_page.dart';
import '../../notifications/presentation/notifications_controller.dart';
import 'session_controller.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});
  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _left = AppConfig.otpResendSeconds;
  bool _verifying = false;
  bool _wrong = false;
  int _shake = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _left = AppConfig.otpResendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
      }
      if (mounted) setState(() => _left = (_left - 1).clamp(0, 999));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final session = context.read<SessionController>();
    final nav = Navigator.of(context);
    final address = context.read<AddressController>();
    setState(() => _verifying = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final r = session.verifyOtp(_ctrl.text);
    if (r != OtpResult.ok) {
      HapticFeedback.heavyImpact();
      AppToast.error(
        context.t(r == OtpResult.expired ? 'otp_expired' : 'otp_wrong'),
        context.t('otp_wrong_sub'),
      );
      setState(() {
        _verifying = false;
        _wrong = true;
        _shake++;
        _ctrl.clear();
      });
      return;
    }
    final existing = await session.loginPendingIfExists();
    if (!mounted) return;
    if (existing) {
      AppToast.success(context.t('welcome_back'), session.user?.name);
      if (address.isEmpty) {
        nav.pushNamedAndRemoveUntil(Routes.location, (r) => false, arguments: const LocationArgs(setup: true));
      } else {
        nav.pushNamedAndRemoveUntil(Routes.shell, (r) => false);
      }
    } else {
      nav.pushReplacementNamed(Routes.registerProfile);
    }
  }

  Future<void> _resend() async {
    final session = context.read<SessionController>();
    final notifs = context.read<NotificationsController>();
    final phone = session.pendingPhone;
    if (phone == null) return;
    final code = session.sendOtp(phone);
    notifs.push(
      type: 'system',
      store: false,
      titleAr: 'كود التأكيد',
      titleEn: 'Verification code',
      bodyAr: 'كود التحقق الجديد هو $code',
      bodyEn: 'Your new verification code is $code',
    );
    _startTimer();
  }

  String _mmss() {
    final m = (_left ~/ 60).toString().padLeft(2, '0');
    final s = (_left % 60).toString().padLeft(2, '0');
    return context.digits('$m:$s');
  }

  @override
  Widget build(BuildContext context) {
    final phone = context.read<SessionController>().pendingPhone ?? '';
    final shown = phone.length == 11 ? '${phone.substring(0, 3)} ${phone.substring(3, 7)} ${phone.substring(7)}' : phone;
    return Scaffold(
      body: Column(
        children: [
          AppHeader(title: context.t('otp_title'), radius: 40),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: ResponsiveBody(
                maxWidth: 480,
                child: AppCard(
                  padding: const EdgeInsets.all(24),
                  radius: 32,
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(color: AppColors.pinkSoft, shape: BoxShape.circle),
                        child: const Icon(Icons.sms_rounded, color: AppColors.primary, size: 30),
                      ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 16),
                      Text(context.t('otp_enter'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 21)),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: '${context.t('otp_sent_to')} '),
                          TextSpan(
                            text: context.digits(shown),
                            style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.ink),
                          ),
                        ]),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.gray, fontSize: 13.5),
                      ),
                      const SizedBox(height: 4),
                      Pressable(
                        onTap: () => Navigator.of(context).pop(),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(context.t('change_number'),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                decoration: TextDecoration.underline,
                              )),
                        ),
                      ),
                      const SizedBox(height: 18),
                      GestureDetector(
                        onTap: () => _focus.requestFocus(),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: ValueListenableBuilder<TextEditingValue>(
                                valueListenable: _ctrl,
                                builder: (_, v, __) => Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(AppConfig.otpLength, (i) {
                                    final has = i < v.text.length;
                                    final active = i == v.text.length && !_verifying;
                                    return AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      width: 58,
                                      height: 66,
                                      margin: const EdgeInsets.symmetric(horizontal: 6),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: active ? AppColors.pinkTint : AppColors.grayLight,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: _wrong && !has
                                              ? AppColors.danger.withValues(alpha: .5)
                                              : active
                                                  ? AppColors.primary
                                                  : (has ? AppColors.primary.withValues(alpha: .4) : AppColors.line),
                                          width: active ? 2 : 1.2,
                                        ),
                                        boxShadow: active ? AppColors.softShadow(AppColors.primary, .18) : null,
                                      ),
                                      child: has
                                          ? Text(
                                              context.digits(v.text[i]),
                                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                                            ).animate().scale(duration: 220.ms, curve: Curves.easeOutBack)
                                          : active
                                              ? Container(width: 2, height: 28, color: AppColors.primary)
                                                  .animate(onPlay: (c) => c.repeat(reverse: true))
                                                  .fade(begin: 0, end: 1, duration: 500.ms)
                                              : const SizedBox(),
                                    );
                                  }),
                                ),
                              ),
                            ).animate(key: ValueKey(_shake), autoPlay: _shake > 0).shake(hz: 7, offset: const Offset(10, 0), duration: 400.ms),
                            // invisible field that actually receives the keyboard input
                            Positioned.fill(
                              child: Opacity(
                                opacity: 0,
                                child: TextField(
                                  controller: _ctrl,
                                  focusNode: _focus,
                                  keyboardType: TextInputType.number,
                                  maxLength: AppConfig.otpLength,
                                  enableInteractiveSelection: false,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  onChanged: (v) {
                                    if (_wrong) setState(() => _wrong = false);
                                    if (v.length == AppConfig.otpLength) {
                                      FocusScope.of(context).unfocus();
                                      _verify();
                                    }
                                  },
                                  decoration: const InputDecoration(counterText: ''),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      PrimaryButton(
                        label: context.t('confirm'),
                        icon: Icons.check_circle_outline_rounded,
                        loading: _verifying,
                        onTap: _ctrl.text.length == AppConfig.otpLength ? _verify : null,
                        height: 52,
                      ),
                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 14),
                      Text(context.t('otp_not_received'), style: const TextStyle(color: AppColors.gray, fontSize: 12.5)),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: _left > 0
                            ? Row(
                                key: const ValueKey('timer'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.timer_outlined, size: 18, color: AppColors.amber),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${context.t('resend_in')} ${_mmss()}',
                                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
                                  ),
                                ],
                              )
                            : Pressable(
                                key: const ValueKey('resend'),
                                onTap: _resend,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.pinkSoft,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(context.t('resend'),
                                      style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: .08, end: 0),
            ),
          ),
        ],
      ),
    );
  }
}
