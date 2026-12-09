import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/common.dart';
import '../../address/presentation/location_page.dart';
import 'session_controller.dart';

/// Step shown to a brand-new phone number: name + optional e-mail.
class RegisterProfilePage extends StatefulWidget {
  const RegisterProfilePage({super.key});
  @override
  State<RegisterProfilePage> createState() => _RegisterProfilePageState();
}

class _RegisterProfilePageState extends State<RegisterProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _nameErr;
  String? _emailErr;
  bool _terms = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    setState(() {
      _nameErr = name.length < 3 ? context.t('err_name') : null;
      _emailErr = email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
          ? context.t('err_email')
          : null;
    });
    if (_nameErr != null || _emailErr != null) return;
    if (!_terms) {
      AppToast.error(context.t('err_terms'));
      return;
    }
    final session = context.read<SessionController>();
    final nav = Navigator.of(context);
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    await session.register(name: name, email: email);
    if (!mounted) return;
    AppToast.success(context.t('account_created'), context.t('account_created_sub'));
    nav.pushNamedAndRemoveUntil(Routes.location, (r) => false, arguments: const LocationArgs(setup: true));
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    final initial = name.isEmpty ? null : name.substring(0, 1);
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            title: context.t('reg_title'),
            subtitle: context.t('reg_sub'),
            radius: 40,
            actions: const [],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: ResponsiveBody(
                maxWidth: 480,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 96,
                      height: 96,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primaryDark]),
                        shape: BoxShape.circle,
                        boxShadow: AppColors.softShadow(AppColors.primary, .35),
                      ),
                      child: initial == null
                          ? const Icon(Icons.person_rounded, color: Colors.white, size: 46)
                          : Text(initial,
                              style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900)),
                    ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 24),
                    AppCard(
                      radius: 28,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label(context.t('full_name')),
                          TextField(
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() => _nameErr = null),
                            decoration: InputDecoration(
                              hintText: context.t('full_name_hint'),
                              errorText: _nameErr,
                              prefixIcon: const Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _label(context.t('email_optional')),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textDirection: TextDirection.ltr,
                            onChanged: (_) => setState(() => _emailErr = null),
                            decoration: InputDecoration(
                              hintText: 'name@email.com',
                              errorText: _emailErr,
                              prefixIcon: const Icon(Icons.mail_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Checkbox(value: _terms, onChanged: (v) => setState(() => _terms = v ?? false)),
                              Expanded(
                                child: Text(context.t('agree_terms'),
                                    style: const TextStyle(fontSize: 12.5, color: AppColors.gray, height: 1.4)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: context.t('create_account'),
                      icon: Icons.arrow_circle_right_outlined,
                      loading: _loading,
                      onTap: _submit,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms).slideY(begin: .06, end: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
      );
}
