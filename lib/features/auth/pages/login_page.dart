import 'dart:html' as html;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/config/api_config.dart';
import '../../../core/theme/app_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWide = w >= 860;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, child) => CustomPaint(
              painter: _MeshPainter(_bgCtrl.value),
              size: Size.infinite,
            ),
          ),

          CustomPaint(painter: _DotGridPainter(), size: Size.infinite),

          isWide ? _DesktopLayout() : _MobileLayout(),
        ],
      ),
    );
  }
}

// ── Desktop: left hero + right card ─────────────────────────────────────────
class _DesktopLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 55,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 72, vertical: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Logo(),
                const Spacer(),
                _HeroText(),
                const SizedBox(height: 44),
                _Features(),
                const Spacer(),
                Text(
                  '© 2025 CodeComp',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 45,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/pc.webp',
                    height: 200,
                    fit: BoxFit.contain,
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.06),
                  const SizedBox(height: 32),
                  _AuthCard(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Mobile: stacked ──────────────────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Logo(),
            const SizedBox(height: 48),
            _HeroText(),
            const SizedBox(height: 40),
            _AuthCard(),
            const SizedBox(height: 32),
            _Features(),
          ],
        ),
      ),
    );
  }
}

// ── Logo ─────────────────────────────────────────────────────────────────────
class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.neon,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Center(
            child: Icon(Icons.bolt_rounded, color: Colors.black, size: 20),
          ),
        ),
        const SizedBox(width: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Code',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.4,
                ),
              ),
              TextSpan(
                text: 'Comp',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.neon,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.neon.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.neon.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neon,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'Beta',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neon,
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms);
  }
}

// ── Hero text ────────────────────────────────────────────────────────────────
class _HeroText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final fs = w < 860 ? 44.0 : 60.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.neon.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.neon.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.flash_on_rounded,
                size: 12,
                color: AppColors.neon,
              ),
              const SizedBox(width: 6),
              Text(
                'Real-time 1v1 coding battles',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.neon,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 80.ms).slideX(begin: -0.04),

        const SizedBox(height: 24),

        Text(
          'COMPETE.',
          style: GoogleFonts.inter(
            fontSize: fs,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -2,
            height: 0.95,
          ),
        ).animate().fadeIn(delay: 120.ms).slideY(begin: 0.05),
        Text(
          'Code.',
          style: GoogleFonts.inter(
            fontSize: fs * 0.95,
            fontWeight: FontWeight.w900,
            color: AppColors.neon,
            letterSpacing: -2,
            height: 1.1,
          ),
        ).animate().fadeIn(delay: 180.ms).slideY(begin: 0.05),
        Text(
          'CONQUER.',
          style: GoogleFonts.inter(
            fontSize: fs,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -2,
            height: 1.1,
          ),
        ).animate().fadeIn(delay: 240.ms).slideY(begin: 0.05),

        const SizedBox(height: 20),

        Text(
          'Go head-to-head with real programmers\nin 10-minute algorithmic duels. No mercy.',
          style: GoogleFonts.inter(
            fontSize: w < 860 ? 15 : 16,
            color: const Color(0xFF666666),
            height: 1.6,
          ),
        ).animate().fadeIn(delay: 300.ms),
      ],
    );
  }
}

// ── Feature pills ────────────────────────────────────────────────────────────
class _Features extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      ('⚡', '10 MIN', 'Battles'),
      ('✓', 'INSTANT', 'Judging'),
      ('📊', 'LIVE', 'Scores'),
      ('1:1', '1 vs 1', 'Format'),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.asMap().entries.map((e) {
        final f = e.value;
        return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E0E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1E1E1E)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(f.$1, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.$2,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        f.$3,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
            .animate()
            .fadeIn(delay: Duration(milliseconds: 320 + e.key * 55))
            .scale(begin: const Offset(0.92, 0.92));
      }).toList(),
    );
  }
}

// ── Auth card ────────────────────────────────────────────────────────────────
class _AuthCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF0E0E10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E1E1E)),
        boxShadow: [
          BoxShadow(
            color: AppColors.neon.withValues(alpha: 0.06),
            blurRadius: 60,
            spreadRadius: 10,
          ),
          BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 40),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Enter ',
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.8,
                  ),
                ),
                TextSpan(
                  text: 'the arena',
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: AppColors.neon,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'One click to join the competition.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF555555),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          _GoogleBtn(
            onPressed: () {
              html.window.location.href =
                  '${ApiConfig.baseUrl}/oauth2/authorization/google';
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Divider(color: const Color(0xFF1E1E1E))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'OAuth 2.0 secured',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(child: Divider(color: const Color(0xFF1E1E1E))),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.04);
  }
}

class _GoogleBtn extends StatefulWidget {
  final VoidCallback onPressed;
  const _GoogleBtn({required this.onPressed});

  @override
  State<_GoogleBtn> createState() => _GoogleBtnState();
}

class _GoogleBtnState extends State<_GoogleBtn> {
  bool _h = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: 160.ms,
          height: 52,
          decoration: BoxDecoration(
            color: _h ? AppColors.neon : const Color(0xFF141414),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _h ? AppColors.neon : const Color(0xFF2A2A2A),
              width: 1.5,
            ),
            boxShadow: _h
                ? [
                    BoxShadow(
                      color: AppColors.neon.withValues(alpha: 0.25),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _GIcon(dark: _h),
              const SizedBox(width: 12),
              Text(
                'Continue with Google',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _h ? Colors.black : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GIcon extends StatelessWidget {
  final bool dark;
  const _GIcon({this.dark = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: Center(
        child: Text(
          'G',
          style: TextStyle(
            color: const Color(0xFF4285F4),
            fontSize: 14,
            fontWeight: FontWeight.w800,
            fontFamily: 'Arial',
          ),
        ),
      ),
    );
  }
}

// ── Animated mesh gradient — neon green ─────────────────────────────────────
class _MeshPainter extends CustomPainter {
  final double t;
  _MeshPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final blobs = [
      (
        Offset(
          size.width * (0.1 + 0.2 * math.sin(t * 2 * math.pi)),
          size.height * (0.15 + 0.15 * math.cos(t * 2 * math.pi * 0.8)),
        ),
        size.width * 0.45,
        AppColors.neon.withValues(alpha: 0.07),
      ),
      (
        Offset(
          size.width * (0.88 + 0.1 * math.cos(t * 2 * math.pi * 1.1)),
          size.height * (0.72 + 0.12 * math.sin(t * 2 * math.pi * 0.9)),
        ),
        size.width * 0.35,
        AppColors.neon.withValues(alpha: 0.04),
      ),
      (
        Offset(
          size.width * (0.5 + 0.15 * math.sin(t * 2 * math.pi * 0.7 + 1)),
          size.height * 0.88,
        ),
        size.width * 0.28,
        AppColors.neon.withValues(alpha: 0.03),
      ),
    ];
    for (final b in blobs) {
      canvas.drawCircle(
        b.$1,
        b.$2,
        Paint()
          ..shader = RadialGradient(
            colors: [b.$3, Colors.transparent],
          ).createShader(Rect.fromCircle(center: b.$1, radius: b.$2))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80),
      );
    }
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.t != t;
}

// ── Dot grid ─────────────────────────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF1C2535).withValues(alpha: 0.4);
    const sp = 36.0;
    for (double x = 0; x < size.width; x += sp) {
      for (double y = 0; y < size.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 0.9, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
