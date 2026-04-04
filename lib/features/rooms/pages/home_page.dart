import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../service/room_service.dart';

class _C {
  static const bg = Color(0xFF050507);
  static const surface = Color(0xFF0D0D12);
  static const surfaceHigh = Color(0xFF13131A);
  static const border = Color(0xFF1C1C26);
  static const borderHigh = Color(0xFF2A2A3A);
  static const neon = Color(0xFF39FF85);
  static const neonDim = Color(0xFF1A5C38);
  static const accent2 = Color(0xFF7B5EA7);
  static const text = Color(0xFFE8E8F0);
  static const textMid = Color(0xFF6B6B80);
  static const textLow = Color(0xFF2E2E3E);
  static const error = Color(0xFFFF4466);
  static const gold = Color(0xFFFFBB38);
}

TextStyle _display(
  double size, {
  Color? color,
  double? spacing,
  double? height,
  FontWeight? weight,
}) => GoogleFonts.syne(
  fontSize: size,
  fontWeight: weight ?? FontWeight.w800,
  color: color ?? _C.text,
  letterSpacing: spacing ?? -1.5,
  height: height ?? 1.0,
);

TextStyle _mono(double size, {Color? color, FontWeight? weight}) =>
    GoogleFonts.spaceMono(
      fontSize: size,
      fontWeight: weight ?? FontWeight.w400,
      color: color ?? _C.textMid,
    );

TextStyle _body(
  double size, {
  Color? color,
  FontWeight? weight,
  double? height,
  double? spacing,
}) => GoogleFonts.dmSans(
  fontSize: size,
  fontWeight: weight ?? FontWeight.w400,
  color: color ?? _C.textMid,
  height: height ?? 1.6,
  letterSpacing: spacing,
);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  Map<String, dynamic>? _profile;
  bool _profileLoading = true;
  String _username = 'coder';

  late final AnimationController _bgCtrl;
  late final AnimationController _orb1Ctrl;
  late final AnimationController _orb2Ctrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
    _orb1Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _orb2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat(reverse: true);

    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      final e = auth.user.email;
      _username = e.contains('@') ? e.split('@').first : e;
    }
    _loadProfile();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _orb1Ctrl.dispose();
    _orb2Ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final svc = context.read<RoomService>();
      final p = await svc.getProfile();
      if (mounted)
        setState(() {
          _profile = p;
          _profileLoading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _profileLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_bgCtrl, _orb1Ctrl, _orb2Ctrl]),
            builder: (_, __) => CustomPaint(
              painter: _BgPainter(
                _bgCtrl.value,
                _orb1Ctrl.value,
                _orb2Ctrl.value,
              ),
              size: Size.infinite,
            ),
          ),

          Positioned.fill(child: _GridOverlay()),

          Column(
            children: [
              _NavBar(username: _username),
              Expanded(
                child: ScrollConfiguration(
                  behavior: _NoScrollbar(),
                  child: SingleChildScrollView(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _HeroSection(username: _username),

                            if (!_profileLoading && _profile != null) ...[
                              _PerformanceSection(profile: _profile!),
                              _MatchesSection(profile: _profile!),
                            ],
                            _HowItWorksSection(),
                            _LeaderboardTeaser(),
                            _FeaturesSection(),
                            const SizedBox(height: 120),
                            _Footer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter());
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1C1C26).withOpacity(0.35)
      ..strokeWidth = 0.5;
    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _BgPainter extends CustomPainter {
  final double t, o1, o2;
  _BgPainter(this.t, this.o1, this.o2);

  @override
  void paint(Canvas canvas, Size size) {
    void orb(double cx, double cy, double r, Color color, double alpha) {
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withOpacity(alpha), Colors.transparent],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80),
      );
    }

    final x1 = size.width * (0.1 + 0.08 * math.sin(o1 * math.pi * 2));
    final y1 = size.height * (0.1 + 0.05 * math.cos(o1 * math.pi * 2));
    orb(x1, y1, size.width * 0.5, _C.neon, 0.055);

    final x2 = size.width * (0.85 + 0.06 * math.cos(o2 * math.pi * 2));
    final y2 = size.height * (0.7 + 0.05 * math.sin(o2 * math.pi * 2));
    orb(x2, y2, size.width * 0.38, _C.accent2, 0.07);

    orb(
      size.width * 0.5,
      size.height * 0.95,
      size.width * 0.25,
      _C.neon,
      0.025,
    );
  }

  @override
  bool shouldRepaint(_BgPainter old) =>
      old.t != t || old.o1 != o1 || old.o2 != o2;
}

class _NavBar extends StatelessWidget {
  final String username;
  const _NavBar({required this.username});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: _C.bg.withOpacity(0.6),
            border: const Border(bottom: BorderSide(color: Color(0xFF1C1C26))),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _C.neon,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: [
                    BoxShadow(
                      color: _C.neon.withOpacity(0.45),
                      blurRadius: 18,
                      spreadRadius: -3,
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.bolt_rounded,
                    color: Colors.black,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Code',
                      style: _display(18, color: Colors.white, spacing: -0.5),
                    ),
                    TextSpan(
                      text: 'Comp',
                      style: _display(18, color: _C.neon, spacing: -0.5),
                    ),
                  ],
                ),
              ),
              if (isWide) ...[
                const SizedBox(width: 56),
                _NavLink('Home', active: true),
                const SizedBox(width: 28),
                _NavLink('Create'),
                const SizedBox(width: 28),
                _NavLink('Join'),
                const SizedBox(width: 28),
                _NavLink('Leaderboard'),
              ],
              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _C.neon.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _C.neon.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _C.neon,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'LIVE',
                      style: _mono(10, color: _C.neon, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _C.surfaceHigh,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _C.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _C.neon,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: _C.neon.withOpacity(0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          username.isNotEmpty ? username[0].toUpperCase() : '?',
                          style: GoogleFonts.spaceMono(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      username,
                      style: _body(
                        13,
                        color: _C.textMid,
                        weight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _SignOutBtn(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final bool active;
  const _NavLink(this.label, {this.active = false});
  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: () {
          if (widget.label == 'Create') GoRouter.of(context).go('/create-room');
          if (widget.label == 'Join') GoRouter.of(context).go('/join-room');
        },
        child: AnimatedContainer(
          duration: 150.ms,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.active
                ? _C.neon.withOpacity(0.08)
                : (_h ? _C.surfaceHigh : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.active
                  ? _C.neon.withOpacity(0.2)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            widget.label,
            style: _body(
              13,
              color: widget.active || _h ? (_C.neon) : _C.textMid,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _SignOutBtn extends StatefulWidget {
  @override
  State<_SignOutBtn> createState() => _SignOutBtnState();
}

class _SignOutBtnState extends State<_SignOutBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: () => context.read<AuthBloc>().add(LoggedOut()),
        child: AnimatedContainer(
          duration: 150.ms,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: _h ? _C.error.withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.logout_rounded,
            size: 16,
            color: _h ? _C.error : _C.textLow,
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final String username;
  const _HeroSection({required this.username});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWide = w > 860;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isWide ? 60 : 24,
        isWide ? 90 : 50,
        isWide ? 60 : 24,
        0,
      ),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 55, child: _HeroContent(isWide: true)),
                const SizedBox(width: 32),
                Expanded(flex: 45, child: _HeroVisual()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroContent(isWide: false),
                const SizedBox(height: 56),
                Center(child: _HeroVisual(mobile: true)),
              ],
            ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  final bool isWide;
  const _HeroContent({required this.isWide});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final fs = isWide ? (c.maxWidth / 10.5).clamp(40.0, 68.0) : 40.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _GlassBadge(
              '⚡ REAL-TIME 1v1 CODING BATTLES',
            ).animate().fadeIn(duration: 500.ms),
            const SizedBox(height: 28),

            FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Battle Real',
                    style: _display(
                      fs,
                      color: Colors.white,
                      spacing: -2.5,
                      height: 1.05,
                    ),
                  ),
                )
                .animate()
                .fadeIn(delay: 60.ms, duration: 600.ms)
                .slideY(begin: 0.04),

            FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [_C.neon, Color(0xFF00D4FF)],
                    ).createShader(b),
                    child: Text(
                      'Programmers',
                      style: _display(
                        fs,
                        color: Colors.white,
                        spacing: -2.5,
                        height: 1.05,
                      ),
                    ),
                  ),
                )
                .animate()
                .fadeIn(delay: 100.ms, duration: 600.ms)
                .slideY(begin: 0.04),

            FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Under Pressure.',
                    style: _display(
                      fs,
                      color: Colors.white,
                      spacing: -2.5,
                      height: 1.05,
                    ),
                  ),
                )
                .animate()
                .fadeIn(delay: 140.ms, duration: 600.ms)
                .slideY(begin: 0.04),

            const SizedBox(height: 28),

            SizedBox(
              width: isWide ? c.maxWidth * 0.82 : double.infinity,
              child: Text(
                'Go head-to-head against real developers in timed algorithmic duels. Submit your solution before time runs out — no excuses, no hints.',
                style: _body(15, height: 1.75),
              ),
            ).animate().fadeIn(delay: 220.ms),

            const SizedBox(height: 42),

            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                _NeonBtn(
                  label: 'Create a Room',
                  icon: Icons.add_rounded,
                  onTap: () {
                    GoRouter.of(context).go('/create-room');
                  },
                ),
                _GhostBtn(
                  label: 'Join a Room',
                  onTap: () {
                    GoRouter.of(context).go('/join-room');
                  },
                ),
              ],
            ).animate().fadeIn(delay: 310.ms),

            const SizedBox(height: 60),
            _StatsRow().animate().fadeIn(delay: 380.ms),
          ],
        );
      },
    );
  }
}

class _GlassBadge extends StatelessWidget {
  final String text;
  const _GlassBadge(this.text);
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: _C.neon.withOpacity(0.06),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: _C.neon.withOpacity(0.22)),
          ),
          child: Text(
            text,
            style: _mono(11, color: _C.neon, weight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _NeonBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _NeonBtn({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  @override
  State<_NeonBtn> createState() => _NeonBtnState();
}

class _NeonBtnState extends State<_NeonBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: 200.ms,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _h
                  ? [_C.neon, const Color(0xFF00E5A0)]
                  : [_C.neon, const Color(0xFF00D488)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: _C.neon.withOpacity(_h ? 0.55 : 0.25),
                blurRadius: _h ? 32 : 12,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 17, color: Colors.black),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: _body(
                  14,
                  color: Colors.black,
                  weight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GhostBtn extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _GhostBtn({required this.label, required this.onTap});
  @override
  State<_GhostBtn> createState() => _GhostBtnState();
}

class _GhostBtnState extends State<_GhostBtn> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: 200.ms,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            color: _h ? _C.surfaceHigh : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _h ? _C.borderHigh : _C.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: _body(
                  14,
                  color: _h ? _C.text : _C.textMid,
                  weight: FontWeight.w600,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedSlide(
                duration: 180.ms,
                offset: _h ? const Offset(0.25, 0) : Offset.zero,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: _h ? _C.text : _C.textLow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatNum('10', 'min', 'Battle\nduration'),
        _VDiv(),
        _StatNum('100%', '', 'Automated\njudging'),
        _VDiv(),
        _StatNum('1v1', '', 'Pure live\nformat'),
      ],
    );
  }
}

class _VDiv extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 44,
    color: _C.border,
    margin: const EdgeInsets.symmetric(horizontal: 28),
  );
}

class _StatNum extends StatelessWidget {
  final String n, sup, label;
  const _StatNum(this.n, this.sup, this.label);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              n,
              style: GoogleFonts.syne(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1,
                letterSpacing: -1,
              ),
            ),
            if (sup.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 1),
                child: Text(
                  sup,
                  style: GoogleFonts.syne(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _C.neon,
                    height: 1,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Text(label, style: _body(11, color: _C.textMid, height: 1.35)),
      ],
    );
  }
}

class _HeroVisual extends StatelessWidget {
  final bool mobile;
  const _HeroVisual({this.mobile = false});

  @override
  Widget build(BuildContext context) {
    final h = mobile ? 260.0 : 480.0;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: h * 1.1,
          height: h * 1.1,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _C.neon.withOpacity(0.12),
                _C.neon.withOpacity(0.03),
                Colors.transparent,
              ],
            ),
          ),
        ),

        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              height: h,
              decoration: BoxDecoration(
                color: _C.surface.withOpacity(0.45),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _C.borderHigh),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: -30,
                    right: -30,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _C.neon.withOpacity(0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Image.asset(
                    'assets/pc.webp',
                    height: h * 0.78,
                    fit: BoxFit.contain,
                  ),

                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: _FloatingCodeChip(),
                  ),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          top: 30,
          left: -18,
          child: _FloatingBadge(
            icon: Icons.timer_rounded,
            text: '09:42',
            sub: 'Time left',
            color: _C.gold,
          ),
        ),
        Positioned(
          bottom: 50,
          right: -18,
          child: _FloatingBadge(
            icon: Icons.check_circle_rounded,
            text: 'Accepted',
            sub: '✓ Runtime: 4ms',
            color: _C.neon,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 700.ms).slideY(begin: 0.04);
  }
}

class _FloatingCodeChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A10).withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _C.border),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.neon,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'def twoSum(nums, target):',
                style: _mono(11, color: _C.neon),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final String text, sub;
  final Color color;
  const _FloatingBadge({
    required this.icon,
    required this.text,
    required this.sub,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _C.surface.withOpacity(0.75),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.12),
                blurRadius: 20,
                spreadRadius: -4,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 9),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: _body(
                      13,
                      color: Colors.white,
                      weight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  Text(sub, style: _mono(10, color: color)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final features = [
      _FD(
        Icons.flash_on_rounded,
        _C.neon,
        'Instant Matchmaking',
        'Get paired with a developer of your skill level in seconds. No waiting, no fuss.',
      ),
      _FD(
        Icons.code_rounded,
        _C.accent2,
        'Real Algorithms',
        'Solve LeetCode-style problems under real time pressure. Language of your choice.',
      ),
      _FD(
        Icons.leaderboard_rounded,
        _C.gold,
        'Live Rankings',
        'Every duel updates your global ELO. Watch yourself climb the board.',
      ),
      _FD(
        Icons.shield_rounded,
        _C.neon,
        'Automated Judging',
        'Zero human bias. Every submission runs against hidden test cases instantly.',
      ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 60 : 24, 100, isWide ? 60 : 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('WHY CODECOMP'),
          const SizedBox(height: 16),
          Text(
            'Built for developers\nwho mean it.',
            style: _display(isWide ? 46 : 32, height: 1.1, spacing: -1.8),
          ),
          const SizedBox(height: 40),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isWide ? 4 : 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: isWide ? 0.85 : 0.9,
            children: features
                .asMap()
                .entries
                .map(
                  (e) => _FeatureTile(fd: e.value)
                      .animate()
                      .fadeIn(delay: Duration(milliseconds: 60 * e.key + 100))
                      .slideY(
                        begin: 0.05,
                        delay: Duration(milliseconds: 60 * e.key + 100),
                      ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _FD {
  final IconData icon;
  final Color color;
  final String title, desc;
  _FD(this.icon, this.color, this.title, this.desc);
}

class _FeatureTile extends StatefulWidget {
  final _FD fd;
  const _FeatureTile({required this.fd});
  @override
  State<_FeatureTile> createState() => _FeatureTileState();
}

class _FeatureTileState extends State<_FeatureTile> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: 220.ms,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _h ? _C.surfaceHigh : _C.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _h ? widget.fd.color.withOpacity(0.35) : _C.border,
          ),
          boxShadow: _h
              ? [
                  BoxShadow(
                    color: widget.fd.color.withOpacity(0.08),
                    blurRadius: 30,
                    spreadRadius: -4,
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: widget.fd.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.fd.color.withOpacity(0.2)),
              ),
              child: Center(
                child: Icon(widget.fd.icon, color: widget.fd.color, size: 22),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.fd.title,
              style: _display(
                16,
                color: Colors.white,
                spacing: -0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(widget.fd.desc, style: _body(13, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

class _PerformanceSection extends StatelessWidget {
  final Map<String, dynamic> profile;
  const _PerformanceSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final stats = profile['stats'] as Map<String, dynamic>? ?? {};
    final isWide = MediaQuery.of(context).size.width > 800;

    final tc = (stats['totalContests'] as num?)?.toInt() ?? 0;
    final w = (stats['wins'] as num?)?.toInt() ?? 0;
    final l = (stats['losses'] as num?)?.toInt() ?? 0;
    final d = (stats['draws'] as num?)?.toInt() ?? 0;
    final ts = (stats['totalSolved'] as num?)?.toInt() ?? 0;
    final wr = ((stats['winRate'] ?? 0) as num).toDouble();

    final items = [
      _SD('$tc', 'Contests', false, false),
      _SD('${wr.toStringAsFixed(0)}%', 'Win Rate', true, true),
      _SD('$ts', 'Solved', false, false),
      _SD('$w', 'Wins', true, false),
      _SD('$l', 'Losses', false, false),
      _SD('$d', 'Draws', false, false),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 60 : 24, 100, isWide ? 60 : 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('YOUR PERFORMANCE'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'Stats that speak\nfor themselves.',
                  style: _display(isWide ? 46 : 30, height: 1.1, spacing: -1.8),
                ),
              ),
              if (isWide)
                Text('All-time record', style: _body(13, color: _C.textMid)),
            ],
          ),
          const SizedBox(height: 40),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isWide ? 6 : 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: isWide ? 1.4 : 1.2,
            children: items
                .asMap()
                .entries
                .map(
                  (e) => _StatCard(sd: e.value).animate().fadeIn(
                    delay: Duration(milliseconds: 40 + e.key * 35),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SD {
  final String value, label;
  final bool accent, large;
  _SD(this.value, this.label, this.accent, this.large);
}

class _StatCard extends StatefulWidget {
  final _SD sd;
  const _StatCard({required this.sd});
  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final c = widget.sd.accent ? _C.neon : Colors.white;
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _h ? _C.surfaceHigh : _C.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.sd.accent
                ? (_h ? _C.neon.withOpacity(0.45) : _C.neon.withOpacity(0.18))
                : (_h ? _C.borderHigh : _C.border),
          ),
          boxShadow: widget.sd.accent && _h
              ? [
                  BoxShadow(
                    color: _C.neon.withOpacity(0.1),
                    blurRadius: 24,
                    spreadRadius: -4,
                  ),
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.sd.accent)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.neon,
                  boxShadow: [
                    BoxShadow(color: _C.neon.withOpacity(0.8), blurRadius: 8),
                  ],
                ),
              ),
            if (widget.sd.accent) const SizedBox(height: 8),
            Text(
              widget.sd.value,
              style: GoogleFonts.syne(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: c,
                letterSpacing: -1,
                height: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.sd.label,
              style: _body(11, color: _C.textMid, weight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchesSection extends StatelessWidget {
  final Map<String, dynamic> profile;
  const _MatchesSection({required this.profile});

  @override
  Widget build(BuildContext context) {
    final matches = (profile['recentMatches'] as List<dynamic>?) ?? [];
    final isWide = MediaQuery.of(context).size.width > 800;

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 60 : 24, 80, isWide ? 60 : 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('RECENT BATTLES'),
          const SizedBox(height: 16),
          Text(
            'Your latest duels.',
            style: _display(isWide ? 46 : 30, spacing: -1.8),
          ),
          const SizedBox(height: 36),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: _C.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF1C1C26)),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(
                            'RESULT',
                            style: _mono(10, color: _C.textLow),
                          ),
                        ),
                        SizedBox(width: 24),
                        Expanded(
                          child: Text(
                            'ROOM',
                            style: _mono(10, color: _C.textLow),
                          ),
                        ),

                        if (isWide) ...[
                          SizedBox(
                            width: 100,
                            child: Text(
                              'SOLVED',
                              style: _mono(10, color: _C.textLow),
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: Text(
                              'PENALTY',
                              style: _mono(10, color: _C.textLow),
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              'DATE',
                              style: _mono(10, color: _C.textLow),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (matches.isEmpty)
                    _EmptyState()
                  else
                    ...matches.asMap().entries.map(
                      (e) =>
                          _MatchRow(
                            match: e.value as Map<String, dynamic>,
                            isWide: isWide,
                          ).animate().fadeIn(
                            delay: Duration(milliseconds: e.key * 45),
                          ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchRow extends StatefulWidget {
  final Map<String, dynamic> match;
  final bool isWide;
  const _MatchRow({required this.match, required this.isWide});
  @override
  State<_MatchRow> createState() => _MatchRowState();
}

class _MatchRowState extends State<_MatchRow> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final result = widget.match['result'] as String? ?? 'DRAW';
    final roomId = widget.match['roomId'] ?? '—';
    final solved = (widget.match['solved'] as num?)?.toInt() ?? 0;
    final penalty = (widget.match['penalty'] as num?)?.toInt() ?? 0;
    final ts = (widget.match['timestamp'] as num?)?.toInt() ?? 0;
    final diff = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(ts),
    );
    final when = diff.inDays == 0
        ? 'Today'
        : diff.inDays == 1
        ? 'Yesterday'
        : '${diff.inDays}d ago';
    final isWin = result == 'WIN';
    final isLoss = result == 'LOSS';
    final rc = isWin ? _C.neon : (isLoss ? _C.error : _C.textMid);

    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: 150.ms,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: _h ? _C.surfaceHigh : Colors.transparent,
          border: const Border(bottom: BorderSide(color: Color(0xFF141420))),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 70,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: rc.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: rc.withOpacity(0.28)),
                ),
                child: Text(
                  result,
                  style: _mono(10, color: rc, weight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            SizedBox(width: 24),
            Expanded(
              child: Text(
                'Room #$roomId',
                style: _body(
                  14,
                  color: Colors.white,
                  weight: FontWeight.w600,
                  height: 1,
                ),
              ),
            ),
            if (widget.isWide) ...[
              SizedBox(
                width: 100,
                child: Text('$solved', style: _body(13, color: _C.textMid)),
              ),
              SizedBox(
                width: 110,
                child: Text('${penalty}s', style: _body(13, color: _C.textMid)),
              ),
              SizedBox(
                width: 80,
                child: Text(when, style: _mono(11, color: _C.textLow)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _C.surfaceHigh,
              border: Border.all(color: _C.border),
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: Color(0xFF3A3A50),
              size: 28,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No battles yet.',
            style: _display(20, color: Colors.white, spacing: -0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Create or join a room to start your first duel.',
            style: _body(14),
          ),
        ],
      ).animate().fadeIn(),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    final steps = [
      _Step(
        '01',
        Icons.meeting_room_rounded,
        'Create or Join',
        'Share a room code with your opponent or drop into a public duel.',
      ),
      _Step(
        '02',
        Icons.code_rounded,
        'Code Under Pressure',
        'Both devs receive the same problem. You have 10 minutes. Your IDE, your language.',
      ),
      _Step(
        '03',
        Icons.check_circle_rounded,
        'Submit & Judge',
        'Our judge runs hidden test cases instantly. First to pass all wins.',
      ),
      _Step(
        '04',
        Icons.emoji_events_rounded,
        'Climb the Ranks',
        'Your ELO updates after every duel. Grind your way to the top of the leaderboard.',
      ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 60 : 24, 100, isWide ? 60 : 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('HOW IT WORKS'),
          const SizedBox(height: 16),
          Text(
            'Four steps to your\nfirst victory.',
            style: _display(isWide ? 46 : 30, height: 1.1, spacing: -1.8),
          ),
          const SizedBox(height: 50),
          if (isWide)
            Row(
              children: steps
                  .asMap()
                  .entries
                  .map(
                    (e) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: e.key < steps.length - 1 ? 16 : 0,
                        ),
                        child: _StepCard(step: e.value, idx: e.key)
                            .animate()
                            .fadeIn(
                              delay: Duration(milliseconds: 80 * e.key + 100),
                            )
                            .slideY(
                              begin: 0.05,
                              delay: Duration(milliseconds: 80 * e.key + 100),
                            ),
                      ),
                    ),
                  )
                  .toList(),
            )
          else
            Column(
              children: steps
                  .asMap()
                  .entries
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _StepCard(step: e.value, idx: e.key)
                          .animate()
                          .fadeIn(
                            delay: Duration(milliseconds: 80 * e.key + 100),
                          ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _Step {
  final String num, title, desc;
  final IconData icon;
  _Step(this.num, this.icon, this.title, this.desc);
}

class _StepCard extends StatefulWidget {
  final _Step step;
  final int idx;
  const _StepCard({required this.step, required this.idx});
  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  bool _h = false;
  final colors = [_C.neon, _C.accent2, _C.gold, _C.neon];
  @override
  Widget build(BuildContext context) {
    final c = colors[widget.idx % colors.length];
    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: 200.ms,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _h ? _C.surfaceHigh : _C.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _h ? c.withOpacity(0.35) : _C.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.step.num,
                  style: _mono(13, color: c, weight: FontWeight.w700),
                ),
                Icon(widget.step.icon, size: 18, color: c),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              widget.step.title,
              style: _display(
                17,
                color: Colors.white,
                spacing: -0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(widget.step.desc, style: _body(13, height: 1.65)),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardTeaser extends StatelessWidget {
  final _fakeUsers = const [
    {'name': 'n3ur0hack', 'rating': '2847', 'wins': '142', 'flag': '🇺🇸'},
    {'name': 'xorshift99', 'rating': '2731', 'wins': '118', 'flag': '🇩🇪'},
    {'name': 'bitmask_z', 'rating': '2695', 'wins': '107', 'flag': '🇯🇵'},
    {'name': 'algo_wolf', 'rating': '2612', 'wins': '93', 'flag': '🇧🇷'},
    {'name': 'null_ptr', 'rating': '2588', 'wins': '89', 'flag': '🇮🇳'},
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    return Padding(
      padding: EdgeInsets.fromLTRB(isWide ? 60 : 24, 100, isWide ? 60 : 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel('GLOBAL LEADERBOARD'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  'The world\'s best\nbattle here.',
                  style: _display(isWide ? 46 : 30, height: 1.1, spacing: -1.8),
                ),
              ),
              if (isWide) _GhostBtn(label: 'Full Leaderboard', onTap: () {}),
            ],
          ),
          const SizedBox(height: 40),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: _C.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _C.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFF1C1C26)),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 40,
                          child: Text(
                            'RANK',
                            style: _mono(10, color: _C.textLow),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'PLAYER',
                            style: _mono(10, color: _C.textLow),
                          ),
                        ),
                        SizedBox(
                          width: 90,
                          child: Text(
                            'RATING',
                            style: _mono(10, color: _C.textLow),
                          ),
                        ),
                        if (isWide)
                          SizedBox(
                            width: 70,
                            child: Text(
                              'WINS',
                              style: _mono(10, color: _C.textLow),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ..._fakeUsers.asMap().entries.map(
                    (e) =>
                        _LeaderRow(
                          rank: e.key + 1,
                          data: e.value,
                          isWide: isWide,
                        ).animate().fadeIn(
                          delay: Duration(milliseconds: 60 * e.key + 100),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderRow extends StatefulWidget {
  final int rank;
  final Map<String, String> data;
  final bool isWide;
  const _LeaderRow({
    required this.rank,
    required this.data,
    required this.isWide,
  });
  @override
  State<_LeaderRow> createState() => _LeaderRowState();
}

class _LeaderRowState extends State<_LeaderRow> {
  bool _h = false;
  @override
  Widget build(BuildContext context) {
    final isTop = widget.rank == 1;
    final rankColor = widget.rank == 1
        ? _C.gold
        : widget.rank == 2
        ? const Color(0xFFC0C0C0)
        : widget.rank == 3
        ? const Color(0xFFCD7F32)
        : _C.textMid;

    return MouseRegion(
      onEnter: (_) => setState(() => _h = true),
      onExit: (_) => setState(() => _h = false),
      child: AnimatedContainer(
        duration: 150.ms,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: _h
              ? _C.surfaceHigh
              : (isTop ? _C.gold.withOpacity(0.03) : Colors.transparent),
          border: const Border(bottom: BorderSide(color: Color(0xFF141420))),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '#${widget.rank}',
                style: _mono(13, color: rankColor, weight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Text(
                    widget.data['flag']!,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.data['name']!,
                    style: _body(
                      14,
                      color: Colors.white,
                      weight: FontWeight.w600,
                      height: 1,
                    ),
                  ),
                  if (isTop) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _C.gold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: _C.gold.withOpacity(0.3)),
                      ),
                      child: Text(
                        '👑 CHAMP',
                        style: _mono(
                          9,
                          color: _C.gold,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(
              width: 90,
              child: Text(
                widget.data['rating']!,
                style: _mono(14, color: _C.neon, weight: FontWeight.w700),
              ),
            ),
            if (widget.isWide)
              SizedBox(
                width: 70,
                child: Text(
                  widget.data['wins']!,
                  style: _mono(13, color: _C.textMid),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 2,
          decoration: BoxDecoration(
            color: _C.neon,
            borderRadius: BorderRadius.circular(1),
            boxShadow: [
              BoxShadow(color: _C.neon.withOpacity(0.6), blurRadius: 8),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: _mono(11, color: _C.neon, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    return Column(
      children: [
        Container(
          padding: EdgeInsets.fromLTRB(
            isWide ? 60 : 24,
            60,
            isWide ? 60 : 24,
            48,
          ),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: _C.border)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: _C.neon,
                          borderRadius: BorderRadius.circular(7),
                          boxShadow: [
                            BoxShadow(
                              color: _C.neon.withOpacity(0.4),
                              blurRadius: 14,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.bolt_rounded,
                            color: Colors.black,
                            size: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Code',
                              style: _display(
                                16,
                                color: Colors.white,
                                spacing: -0.5,
                              ),
                            ),
                            TextSpan(
                              text: 'Comp',
                              style: _display(
                                16,
                                color: _C.neon,
                                spacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Built by Pritam Acharya.', style: _body(13)),
                ],
              ),
              const Spacer(),
              if (isWide)
                Text(
                  '© 2069 CodeComp. All rights reserved.',
                  style: _body(12, color: _C.textLow),
                ),
            ],
          ),
        ),
        if (!isWide)
          Padding(
            padding: const EdgeInsets.only(bottom: 36),
            child: Text('© 2025 CodeComp', style: _body(12, color: _C.textLow)),
          ),
      ],
    );
  }
}

bool get isWide => false;

class _NoScrollbar extends ScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
