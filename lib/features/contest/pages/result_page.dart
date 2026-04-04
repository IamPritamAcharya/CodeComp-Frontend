import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';

class ResultPage extends StatelessWidget {
  final int roomId;
  final int? winnerUserId;
  final String result;
  final int currentUserId;

  const ResultPage({
    super.key,
    required this.roomId,
    required this.winnerUserId,
    required this.result,
    required this.currentUserId,
  });

  bool get _isWin => result == 'WIN' && winnerUserId == currentUserId;
  bool get _isDraw => result == 'DRAW' || winnerUserId == null;

  Color get _primaryColor {
    if (_isWin) return AppColors.gold;
    if (_isDraw) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/home');
      },
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.4,
                  colors: [
                    _primaryColor.withValues(alpha: 0.12),
                    const Color(0xFF08090F),
                  ],
                ),
              ),
            ),

            if (_isWin) const _ConfettiBackground(),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ResultIcon(
                              isWin: _isWin,
                              isDraw: _isDraw,
                              color: _primaryColor,
                            )
                            .animate()
                            .scale(
                              begin: const Offset(0.4, 0.4),
                              duration: 700.ms,
                              curve: Curves.elasticOut,
                            )
                            .fadeIn(duration: 300.ms),

                        const SizedBox(height: 32),

                        Text(
                              _isWin
                                  ? '🏆 Victory!'
                                  : _isDraw
                                  ? "It's a Draw"
                                  : 'Keep Going',
                              style: GoogleFonts.inter(
                                fontSize: 42,
                                fontWeight: FontWeight.w900,
                                color: _primaryColor,
                                letterSpacing: -1.5,
                              ),
                              textAlign: TextAlign.center,
                            )
                            .animate()
                            .fadeIn(delay: 300.ms, duration: 500.ms)
                            .slideY(begin: 0.1),

                        const SizedBox(height: 14),

                        Text(
                          _isWin
                              ? 'You outscored your opponent. Incredible performance!'
                              : _isDraw
                              ? 'Both players finished with equal scores.'
                              : 'Your opponent had a stronger run. Come back harder!',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.center,
                        ).animate().fadeIn(delay: 400.ms, duration: 500.ms),

                        const SizedBox(height: 32),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            'Room #$roomId',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ).animate().fadeIn(delay: 500.ms),

                        const SizedBox(height: 48),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: _isWin
                                  ? Colors.black
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => context.go('/home'),
                            icon: const Icon(Icons.home_rounded, size: 20),
                            label: Text(
                              'Back to Home',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                            onPressed: () => context.go('/create-room'),
                            icon: const Icon(Icons.replay_rounded, size: 20),
                            label: Text(
                              'Play Again',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ).animate().fadeIn(delay: 680.ms).slideY(begin: 0.1),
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

class _ResultIcon extends StatelessWidget {
  final bool isWin;
  final bool isDraw;
  final Color color;

  const _ResultIcon({
    required this.isWin,
    required this.isDraw,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 130,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2.5),
        boxShadow: isWin
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ]
            : [
                BoxShadow(
                  color: color.withValues(alpha: 0.15),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
      ),
      child: Icon(
        isWin
            ? Icons.emoji_events_rounded
            : isDraw
            ? Icons.handshake_rounded
            : Icons.close_rounded,
        size: 68,
        color: color,
      ),
    );
  }
}

class _ConfettiBackground extends StatelessWidget {
  const _ConfettiBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _ConfettiPainter(), size: Size.infinite),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppColors.gold,
      AppColors.primary,
      AppColors.success,
      AppColors.primaryLight,
      AppColors.warning,
    ];
    final paint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 60; i++) {
      final x = (i * 97.3 + 23) % size.width;
      final y = (i * 67.7 + 41) % size.height;
      paint.color = colors[i % colors.length].withValues(
        alpha: 0.12 + (i % 5) * 0.03,
      );
      final r = 3.0 + (i % 4) * 2.5;
      if (i % 3 == 0) {
        canvas.drawCircle(Offset(x, y), r, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
