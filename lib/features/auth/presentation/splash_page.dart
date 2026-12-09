import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/brand.dart';
import '../../address/presentation/address_controller.dart';
import '../../address/presentation/location_page.dart';
import 'session_controller.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2300), _go);
  }

  void _go() {
    if (!mounted) return;
    final s = context.read<SessionController>();
    final a = context.read<AddressController>();
    final nav = Navigator.of(context);
    if (!s.onboardingSeen) {
      nav.pushReplacementNamed(Routes.onboarding);
    } else if (!s.loggedIn) {
      nav.pushReplacementNamed(Routes.login);
    } else if (a.isEmpty) {
      nav.pushReplacementNamed(Routes.location, arguments: const LocationArgs(setup: true));
    } else {
      nav.pushReplacementNamed(Routes.shell);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Stack(
          children: [
            const BgBubbles(),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(size: 108)
                      .animate()
                      .scale(begin: const Offset(.3, .3), end: const Offset(1, 1), duration: 800.ms, curve: Curves.elasticOut)
                      .fadeIn(duration: 300.ms)
                      .then(delay: 200.ms)
                      .shimmer(duration: 1200.ms, color: AppColors.pinkSoft),
                  const SizedBox(height: 28),
                  Text(
                    context.t('app_name'),
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
                  ).animate(delay: 500.ms).fadeIn(duration: 500.ms).slideY(begin: .4, end: 0),
                  const SizedBox(height: 6),
                  Text(
                    context.t('app_tagline'),
                    style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 15),
                  ).animate(delay: 750.ms).fadeIn(duration: 500.ms),
                ],
              ),
            ),
            Positioned(
              bottom: 64,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true), delay: (i * 180).ms)
                      .fade(begin: .25, end: 1, duration: 600.ms)
                      .scale(begin: const Offset(.7, .7), end: const Offset(1.15, 1.15), duration: 600.ms),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
