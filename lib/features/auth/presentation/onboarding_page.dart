import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/ext.dart';
import '../../../core/widgets/asset_image.dart';
import '../../../core/widgets/brand.dart';
import '../../../core/widgets/common.dart';
import 'session_controller.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _Slide {
  const _Slide(this.image, this.chipKey, this.chipIcon, this.titleKey,
      this.bodyKey, this.icon);
  final String image;
  final String chipKey;
  final IconData chipIcon;
  final String titleKey;
  final String bodyKey;
  final IconData icon;
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _c = PageController();
  int _i = 0;

  static const _slides = [
    _Slide('assets/images/onboarding/onboarding_1.png', 'ob1_chip',
        Icons.verified_outlined, 'ob1_t', 'ob1_b', Icons.eco_rounded),
    _Slide(
        'assets/images/onboarding/onboarding_2.png',
        'ob2_chip',
        Icons.schedule_rounded,
        'ob2_t',
        'ob2_b',
        Icons.event_available_rounded),
    _Slide('assets/images/onboarding/onboarding_3.png', 'ob3_chip',
        Icons.near_me_outlined, 'ob3_t', 'ob3_b', Icons.map_rounded),
  ];

  Future<void> _finish() async {
    await context.read<SessionController>().markOnboardingSeen();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  void _next() {
    if (_i == _slides.length - 1) {
      _finish();
    } else {
      _c.nextPage(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _slides.length - 1;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        child: Stack(
          children: [
            const BgBubbles(),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        const LangToggle(),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.plum.withValues(alpha: .5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(context.t('app_name'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 6),
                            Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                    color: AppColors.amber,
                                    shape: BoxShape.circle)),
                          ]),
                        ),
                        const Spacer(),
                        AnimatedOpacity(
                          opacity: last ? 0 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: Pressable(
                            onTap: last ? null : _finish,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(context.t('skip'),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _c,
                      itemCount: _slides.length,
                      onPageChanged: (v) => setState(() => _i = v),
                      itemBuilder: (_, i) => _SlideView(
                          slide: _slides[i], index: i, controller: _c),
                    ),
                  ),
                ],
              ),
            ),
            // اللوحة البيضاء اللي تحت: ملزوقة تحت وبعرض أقصاه 720
            // (استبدلنا ResponsiveBody بـ ConstrainedBox عشان ما يتمددش على الطول)
            Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SizedBox(
                  width: double.infinity,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                        24, 18, 24, 18 + MediaQuery.paddingOf(context).bottom),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(40)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _slides.length,
                            (d) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              width: d == _i ? 30 : 9,
                              height: 9,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: d == _i
                                    ? AppColors.primary
                                    : AppColors.line,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        PrimaryButton(
                          label:
                              last ? context.t('start_now') : context.t('next'),
                          icon: context.isAr
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          onTap: _next,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          context.t('terms_note'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.gray, fontSize: 11.5),
                        ),
                      ],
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

class _SlideView extends StatelessWidget {
  const _SlideView(
      {required this.slide, required this.index, required this.controller});
  final _Slide slide;
  final int index;
  final PageController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        double page = index.toDouble();
        if (controller.hasClients && controller.position.haveDimensions) {
          page = controller.page ?? page;
        }
        final delta = (index - page).clamp(-1.0, 1.0);
        final scale = 1 - delta.abs() * .12;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 230),
          child: Opacity(
            opacity: (1 - delta.abs() * .8).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(delta * 80, 0),
              child: Transform.scale(
                scale: scale,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: 340, maxHeight: 340),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(38),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: .22),
                                        blurRadius: 36,
                                        offset: const Offset(0, 18),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(38),
                                    child: AssetImageBox(
                                      path: slide.image,
                                      fallbackIcon: slide.icon,
                                      iconSize: 96,
                                    ),
                                  ),
                                ),
                              ),
                              PositionedDirectional(
                                bottom: 14,
                                end: 14,
                                child: Pill(
                                  context.t(slide.chipKey),
                                  bg: AppColors.primary,
                                  fg: Colors.white,
                                  icon: slide.chipIcon,
                                  size: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      context.t(slide.titleKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          height: 1.25),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.t(slide.bodyKey),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: .88),
                          fontSize: 14.5,
                          height: 1.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
