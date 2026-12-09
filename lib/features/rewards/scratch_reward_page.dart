import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_scratch_card/flutter_scratch_card.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/ext.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/common.dart';
import '../orders/presentation/orders_controller.dart';
import 'rewards_controller.dart';

const _gold1 = Color(0xFFFFE9A8);
const _gold2 = Color(0xFFFFC21A);
const _gold3 = Color(0xFFD98E04);
const _threshold = .55;

/// Premium scratch-card screen:
///  * dark plum background
///  * animated golden frame, golden foil cover (drawn in code, no image needed)
///  * live progress bar while scratching
///  * flash + star burst + counting numbers when the prize is revealed
class ScratchRewardPage extends StatefulWidget {
  const ScratchRewardPage({super.key, required this.orderId});
  final String orderId;

  @override
  State<ScratchRewardPage> createState() => _ScratchRewardPageState();
}

class _ScratchRewardPageState extends State<ScratchRewardPage>
    with TickerProviderStateMixin {
  late final bool _alreadyClaimed;
  late final bool _available;
  late final int _prize;

  late final AnimationController _bg =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();
  late final AnimationController _burst = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));

  final _burstParts = _BurstPart.generate(46);
  final ValueNotifier<double> _progress = ValueNotifier(0);

  ImageProvider? _cover;
  bool _coverTried = false;
  bool _coverDone =
      false; // true once the foil image was attempted (even if it failed)
  bool _touched = false;
  bool _done = false;
  bool _popped = false;
  bool _flash = false;

  @override
  void initState() {
    super.initState();
    final rewards = context.read<RewardsController>();
    final order = context.read<OrdersController>().byId(widget.orderId);
    final entry = rewards.entryFor(widget.orderId);
    _alreadyClaimed = entry != null;
    _available = _alreadyClaimed ||
        (order != null && rewards.canClaim(order, DateTime.now()));
    _prize = entry?.points ?? rewards.prizeFor(widget.orderId);
    _done = _alreadyClaimed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_coverTried && _available && !_alreadyClaimed) {
      _coverTried = true;
      final w = math.min(context.screenW - 44 - 26, 380.0);
      _buildCover(w, _cardH).then((img) {
        if (mounted) {
          setState(() {
            _cover = img;
            _coverDone = true;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _bg.dispose();
    _burst.dispose();
    _progress.dispose();
    super.dispose();
  }

  static const double _cardH = 210;

  void _onRevealed() {
    if (_done) return;
    context.read<RewardsController>().claim(widget.orderId);
    HapticFeedback.heavyImpact();
    _burst.forward(from: 0);
    setState(() {
      _done = true;
      _popped = true;
      _flash = true;
    });
    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _flash = false);
    });
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) setState(() => _popped = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2A0518),
                AppColors.plumDeep,
                AppColors.plum,
                Color(0xFFA10A5E)
              ],
              stops: [0, .35, .7, 1],
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: GlassButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.maybePop(context)),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(22, 6, 22, 20 + bottom),
                  child: ResponsiveBody(
                    maxWidth: 460,
                    child:
                        _available ? _content(context) : _unavailable(context),
                  ),
                ),
              ),
            ),
          ]),
        ),
        // white flash when the prize is revealed
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _flash ? .55 : 0,
              duration: Duration(milliseconds: _flash ? 90 : 500),
              child: const ColoredBox(color: Colors.white),
            ),
          ),
        ),
      ]),
    );
  }

  // ───────────────────────────── unavailable
  Widget _unavailable(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.card_giftcard_rounded,
          size: 72, color: Colors.white.withValues(alpha: .85)),
      const SizedBox(height: 16),
      Text(
        context.t('scratch_unavailable'),
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 24),
      _goldButton(context.t('scratch_done'), () => Navigator.maybePop(context)),
    ]);
  }

  // ───────────────────────────── main content
  Widget _content(BuildContext context) {
    final cardW = math.min(context.screenW - 44 - 26, 380.0);
    final balance = context.select<RewardsController, int>((r) => r.points);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      // gift / trophy badge
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.elasticOut,
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: _Badge(key: ValueKey(_done), trophy: _done),
      ).animate().scale(
            begin: const Offset(.2, .2),
            end: const Offset(1, 1),
            duration: 800.ms,
            curve: Curves.elasticOut,
          ),
      const SizedBox(height: 20),

      // title (gold gradient text)
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
                scale: Tween(begin: .85, end: 1.0).animate(a), child: c)),
        child: ShaderMask(
          key: ValueKey(_done),
          blendMode: BlendMode.srcIn,
          shaderCallback: (r) =>
              const LinearGradient(colors: [_gold1, _gold2, _gold1])
                  .createShader(r),
          child: Text(
            context.t(_done ? 'scratch_won_t' : 'scratch_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 31, fontWeight: FontWeight.w900),
          ),
        ),
      ).animate(delay: 250.ms).fadeIn().slideY(begin: .4, end: 0),
      const SizedBox(height: 8),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Text(
          _done
              ? (_alreadyClaimed
                  ? context.t('scratch_claimed_b')
                  : context.t('scratch_won_b', {'n': context.nf(_prize)}))
              : context.t('scratch_sub'),
          key: ValueKey('$_done$_alreadyClaimed'),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white.withValues(alpha: .88),
              height: 1.6,
              fontSize: 13.5),
        ),
      ).animate(delay: 380.ms).fadeIn(),
      const SizedBox(height: 24),

      // framed card + burst
      AnimatedScale(
        scale: _popped ? 1.06 : 1,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _frame(cardW),
              IgnorePointer(
                child: CustomPaint(
                  size: Size(cardW, _cardH),
                  painter: _BurstPainter(_burst, _burstParts),
                ),
              ),
            ]),
      )
          .animate(delay: 500.ms)
          .fadeIn(duration: 450.ms)
          .slideY(begin: .15, end: 0)
          .scale(
            begin: const Offset(.94, .94),
            end: const Offset(1, 1),
            duration: 550.ms,
            curve: Curves.easeOutBack,
          ),

      const SizedBox(height: 16),
      if (!_done)
        SizedBox(
          width: cardW,
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (_, v, __) => Column(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (v / _threshold).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: .14),
                  valueColor: const AlwaysStoppedAnimation(_gold2),
                ),
              ),
              AnimatedOpacity(
                opacity: v > .02 ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(context.t('scratch_progress'),
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: .8),
                          fontSize: 12)),
                ),
              ),
            ]),
          ),
        ).animate(delay: 800.ms).fadeIn(),

      if (_done) ...[
        const SizedBox(height: 4),
        _balancePill(context, balance),
        const SizedBox(height: 18),
        _goldButton(
            context.t('scratch_done'), () => Navigator.maybePop(context)),
        const SizedBox(height: 12),
        Pressable(
          onTap: () =>
              Navigator.of(context).pushReplacementNamed(Routes.rewards),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: _gold2.withValues(alpha: .7), width: 1.4),
            ),
            child: Center(
              child: Text(context.t('scratch_my_points'),
                  style: const TextStyle(
                      color: _gold1,
                      fontWeight: FontWeight.w900,
                      fontSize: 14.5)),
            ),
          ),
        ).animate(delay: 200.ms).fadeIn().slideY(begin: .3, end: 0),
      ],
    ]);
  }

  /// Animated golden frame around the card.
  Widget _frame(double cardW) {
    return AnimatedBuilder(
      animation: _bg,
      builder: (context, child) {
        final glow =
            .30 + .22 * (.5 + .5 * math.sin(_bg.value * 2 * math.pi * 7));
        return Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: SweepGradient(
              colors: const [_gold1, _gold3, _gold2, _gold3, _gold1],
              transform: GradientRotation(_bg.value * 2 * math.pi * 3),
            ),
            boxShadow: [
              BoxShadow(
                  color: _gold2.withValues(alpha: glow),
                  blurRadius: 44,
                  spreadRadius: 3),
              BoxShadow(
                  color: Colors.black.withValues(alpha: .35),
                  blurRadius: 30,
                  offset: const Offset(0, 16)),
            ],
          ),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: const Color(0xFF2B0618),
            borderRadius: BorderRadius.circular(29)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(width: cardW, height: _cardH, child: _card(cardW)),
        ),
      ),
    );
  }

  Widget _card(double cardW) {
    if (_alreadyClaimed) return _PrizeFace(points: _prize, animate: false);

    // wait a few ms for the foil image (if it can't be drawn, a solid gold cover is used)
    if (!_coverDone) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [_gold1, _gold2, _gold3]),
        ),
      );
    }

    return Stack(children: [
      ScratchCard(
        key: const ValueKey('scratch-card'),
        width: cardW,
        height: _cardH,
        brushSize: 48,
        threshold: _threshold,
        overlayImage: _cover,
        scratchColor: _gold2,
        haptic: const ScratchHapticConfig(
          onScratch: HapticType.light,
          onMilestone: HapticType.medium,
          onComplete: HapticType.heavy,
        ),
        completion: const ScratchCompletionConfig(
            effect: ScratchCompletionEffect.confetti),
        semanticLabel: context.t('scratch_semantic'),
        semanticHint: context.t('scratch_semantic_hint'),
        onScratchStart: () {
          if (!_touched) setState(() => _touched = true);
        },
        onProgress: (p) => _progress.value = p,
        onComplete: _onRevealed,
        child: _PrizeFace(points: _prize, animate: _done),
      ),
      // hint above the foil; fades out with the first touch
      IgnorePointer(
        child: AnimatedOpacity(
          opacity: _touched ? 0 : 1,
          duration: const Duration(milliseconds: 250),
          child: SizedBox(
            width: cardW,
            height: _cardH,
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.touch_app_rounded,
                      color: Color(0xFF7A4B00), size: 50)
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveX(
                      begin: -22,
                      end: 22,
                      duration: 900.ms,
                      curve: Curves.easeInOut)
                  .rotate(begin: -.05, end: .05, duration: 900.ms),
              const SizedBox(height: 6),
              Text(
                context.t('scratch_hint'),
                style: TextStyle(
                  color: const Color(0xFF7A4B00),
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  shadows: [
                    Shadow(
                        color: Colors.white.withValues(alpha: .7),
                        blurRadius: 8)
                  ],
                ),
              ),
            ]).animate(onPlay: (c) => c.repeat()).shimmer(
                    duration: 2200.ms,
                    color: Colors.white.withValues(alpha: .7)),
          ),
        ),
      ),
    ]);
  }

  Widget _balancePill(BuildContext context, int balance) {
    final from = (balance - (_alreadyClaimed ? 0 : _prize)).toDouble();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _gold2.withValues(alpha: .5)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.stars_rounded, color: _gold2, size: 22),
        const SizedBox(width: 8),
        Text('${context.t('points_balance')}: ',
            style: const TextStyle(color: Colors.white, fontSize: 13)),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: from, end: balance.toDouble()),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => Text(
              '${context.nf(v.round())} ${context.t('points_unit')}',
              style: const TextStyle(
                  color: _gold2, fontWeight: FontWeight.w900, fontSize: 16)),
        ),
      ]),
    ).animate(delay: 300.ms).fadeIn().slideY(begin: .3, end: 0);
  }

  Widget _goldButton(String label, VoidCallback onTap) => Pressable(
        haptic: true,
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_gold1, _gold2, _gold3]),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                  color: _gold2.withValues(alpha: .45),
                  blurRadius: 24,
                  offset: const Offset(0, 10))
            ],
          ),
          child: Center(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.plumDeep,
                    fontWeight: FontWeight.w900,
                    fontSize: 16.5)),
          ),
        ),
      )
          .animate(delay: 100.ms)
          .fadeIn()
          .slideY(begin: .3, end: 0)
          .then(delay: 500.ms)
          .shimmer(
              duration: 1500.ms, color: Colors.white.withValues(alpha: .7));
}

// ═════════════════════════════ badge (gift → trophy)
class _Badge extends StatelessWidget {
  const _Badge({super.key, required this.trophy});
  final bool trophy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 94,
      height: 94,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [_gold1, _gold2, _gold3],
        ),
        border:
            Border.all(color: Colors.white.withValues(alpha: .85), width: 3),
        boxShadow: [
          BoxShadow(
              color: _gold2.withValues(alpha: .55),
              blurRadius: 36,
              spreadRadius: 2)
        ],
      ),
      child: Icon(
        trophy ? Icons.emoji_events_rounded : Icons.card_giftcard_rounded,
        color: AppColors.plumDeep,
        size: 50,
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).rotate(
        begin: -.035, end: .035, duration: 1000.ms, curve: Curves.easeInOut);
  }
}

// ═════════════════════════════ what's under the foil
class _PrizeFace extends StatelessWidget {
  const _PrizeFace({required this.points, required this.animate});
  final int points;
  final bool animate;

  Widget _number(BuildContext context, int v) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (r) => const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.primaryDark])
            .createShader(r),
        child: Text(
          '+${context.nf(v)}',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.w900,
              height: 1.1),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: .95,
          colors: [Colors.white, Color(0xFFFFEAF4), Color(0xFFFFD3E9)],
          stops: [0, .6, 1],
        ),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.stars_rounded, color: _gold2, size: 40)
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 7.seconds),
        animate
            ? TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: points.toDouble()),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => _number(context, v.round()),
              )
            : _number(context, points),
        Text(
          context.t('points_unit'),
          style: const TextStyle(
              color: AppColors.plum, fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ]),
    );
  }
}

// ═════════════════════════════ gold foil cover, drawn in code
Future<ImageProvider?> _buildCover(double w, double h) async {
  try {
    const scale = 2.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.scale(scale);
    final rect = Rect.fromLTWH(0, 0, w, h);

    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF1C1),
            Color(0xFFE9B64B),
            Color(0xFFFFE8A0),
            Color(0xFFC98B2B),
            Color(0xFFF6D274)
          ],
          stops: [0, .28, .5, .78, 1],
        ).createShader(rect),
    );

    // fine diagonal foil lines
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .16)
      ..strokeWidth = 1.2;
    for (var x = -h; x < w; x += 13) {
      c.drawLine(Offset(x, h), Offset(x + h, 0), line);
    }
    final dark = Paint()
      ..color = const Color(0xFF8A5A00).withValues(alpha: .07)
      ..strokeWidth = 1;
    for (var x = -h; x < w; x += 13) {
      c.drawLine(Offset(x + 6, h), Offset(x + h + 6, 0), dark);
    }

    // sparkles
    final rnd = math.Random(11);
    final sp = Paint()..color = Colors.white.withValues(alpha: .75);
    for (var i = 0; i < 26; i++) {
      c.drawPath(
          _starPath(Offset(rnd.nextDouble() * w, rnd.nextDouble() * h),
              2.5 + rnd.nextDouble() * 5),
          sp);
    }

    // inner border + soft corner shading
    c.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(9), const Radius.circular(16)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF8A5A00).withValues(alpha: .35),
    );
    c.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          radius: 1.05,
          colors: [
            Colors.transparent,
            const Color(0xFF8A5A00).withValues(alpha: .22)
          ],
        ).createShader(rect),
    );

    final img = await rec
        .endRecording()
        .toImage((w * scale).round(), (h * scale).round());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return null;
    return MemoryImage(bytes.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}

Path _starPath(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4 - math.pi / 2;
    final rr = i.isEven ? r : r * .32;
    final o = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
    if (i == 0) {
      p.moveTo(o.dx, o.dy);
    } else {
      p.lineTo(o.dx, o.dy);
    }
  }
  return p..close();
}

// ═════════════════════════════ burst when the prize is revealed
class _BurstPart {
  _BurstPart(this.angle, this.speed, this.size, this.color, this.star);
  final double angle, speed, size;
  final Color color;
  final bool star;

  static List<_BurstPart> generate(int n) {
    final r = math.Random(8);
    const colors = [
      _gold1,
      _gold2,
      Colors.white,
      AppColors.primaryLight,
      Color(0xFFFFB3DA)
    ];
    return List.generate(
      n,
      (i) => _BurstPart(
        i * 2 * math.pi / n + r.nextDouble() * .3,
        110 + r.nextDouble() * 190,
        3 + r.nextDouble() * 5,
        colors[r.nextInt(colors.length)],
        r.nextBool(),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.parts) : super(repaint: t);
  final Animation<double> t;
  final List<_BurstPart> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v <= 0 || v >= 1) return;
    final c = size.center(Offset.zero);
    final ease = 1 - math.pow(1 - v, 3).toDouble();
    final fade = (1 - v).clamp(0.0, 1.0);

    // shock-wave ring
    canvas.drawCircle(
      c,
      size.width * .15 + size.width * .75 * ease,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * fade + 1
        ..color = _gold1.withValues(alpha: fade * .8),
    );

    for (final p in parts) {
      final d = p.speed * ease;
      final pos =
          c + Offset(math.cos(p.angle) * d, math.sin(p.angle) * d + 90 * v * v);
      final paint = Paint()..color = p.color.withValues(alpha: fade);
      if (p.star) {
        canvas.drawPath(_starPath(pos, p.size * 1.8 * (1 - v * .4)), paint);
      } else {
        canvas.drawCircle(pos, p.size * (1 - v * .5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => false;
}
