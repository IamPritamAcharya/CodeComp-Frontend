import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class JoinRoomPage extends StatefulWidget {
  const JoinRoomPage({super.key});

  @override
  State<JoinRoomPage> createState() => _JoinRoomPageState();
}

class _JoinRoomPageState extends State<JoinRoomPage>
    with SingleTickerProviderStateMixin {
  final _roomIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _roomIdFocus = FocusNode();
  final _passwordFocus = FocusNode();
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 22))..repeat();
  }

  @override
  void dispose() {
    _roomIdController.dispose();
    _passwordController.dispose();
    _roomIdFocus.dispose();
    _passwordFocus.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, child) => CustomPaint(
              painter: _GlowPainter(_bgCtrl.value),
              size: Size.infinite,
            ),
          ),
          Column(
            children: [
              _TopBar(title: 'Join Room'),
              Expanded(
                child: Center(
                  child: BlocConsumer<RoomBloc, RoomState>(
                    listener: (context, state) {
                      if (state is RoomSuccess) {
                        final roomId = int.tryParse(_roomIdController.text.trim());
                        if (roomId != null) {
                          context.go('/waiting-room', extra: {
                            'roomId': roomId,
                            'password': _passwordController.text.trim(),
                            'isHost': false,
                          });
                        }
                      } else if (state is RoomError) {
                        _showError(state.message);
                      }
                    },
                    builder: (context, state) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 24, vertical: 24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 500),
                            child: _buildContent(context, state),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, RoomState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
            color: AppColors.neon,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: AppColors.neon.withValues(alpha: 0.3), blurRadius: 24)],
          ),
          child: const Center(child: Icon(Icons.login_rounded, color: Colors.black, size: 26)),
        ).animate().fadeIn(delay: 50.ms).scale(begin: const Offset(0.8, 0.8)),

        const SizedBox(height: 24),
        Text('Join a Room', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -1))
            .animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 8),
        Text('Enter the Room ID and password shared by your opponent.',
          style: GoogleFonts.inter(fontSize: 15, color: const Color(0xFF666666), height: 1.6))
            .animate().fadeIn(delay: 150.ms),

        const SizedBox(height: 48),

        // Card
        Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF0C0C0C),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF1A1A1A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Room ID
              Text('Room ID', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF555555), letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextField(
                controller: _roomIdController,
                focusNode: _roomIdFocus,
                style: GoogleFonts.jetBrainsMono(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700),
                cursorColor: AppColors.neon,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onSubmitted: (_) => _passwordFocus.requestFocus(),
                decoration: const InputDecoration(
                  hintText: 'e.g. 101',
                  prefixIcon: Icon(Icons.tag_rounded, size: 17),
                ),
              ),

              const SizedBox(height: 22),

              // Password
              Text('Password', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF555555), letterSpacing: 0.5)),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                style: GoogleFonts.jetBrainsMono(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700),
                cursorColor: AppColors.neon,
                onSubmitted: (_) => _tryJoin(context, state),
                decoration: const InputDecoration(
                  hintText: 'Enter room password',
                  prefixIcon: Icon(Icons.lock_outline_rounded, size: 17),
                ),
              ),

              const SizedBox(height: 28),

              // Join button — neon with black text
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: state is RoomLoading ? null : () => _tryJoin(context, state),
                  child: state is RoomLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : Text('Join Room', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black)),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.04),

        const SizedBox(height: 32),

        // Tips
        _TipRow(icon: Icons.flash_on_rounded, text: 'Get the Room ID and password from your opponent.'),
        const SizedBox(height: 10),
        _TipRow(icon: Icons.timer_outlined, text: 'You\'ll have 10 minutes to solve 3 problems.'),
        const SizedBox(height: 10),
        _TipRow(icon: Icons.code_rounded, text: 'Supports C++, Java, and Python.'),
      ],
    );
  }

  void _tryJoin(BuildContext context, RoomState state) {
    if (state is RoomLoading) return;
    final text = _roomIdController.text.trim();
    if (text.isEmpty) { _showError('Please enter a Room ID'); return; }
    final roomId = int.tryParse(text);
    if (roomId == null) { _showError('Room ID must be a number'); return; }
    if (_passwordController.text.trim().isEmpty) { _showError('Please enter the password'); return; }
    context.read<RoomBloc>().add(JoinRoomEvent(roomId, _passwordController.text.trim()));
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
// SHARED (same in create_room_page — duplicated for independence)
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF151515))),
      ),
      child: Row(
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => context.go('/home'),
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF222222)),
                ),
                child: const Center(child: Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: Color(0xFF666666))),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          const Spacer(),
          RichText(text: TextSpan(children: [
            TextSpan(text: 'Code', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w900, color: const Color(0xFF444444))),
            TextSpan(text: 'Comp', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.neon.withValues(alpha: 0.4))),
          ])),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TipRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.neon.withValues(alpha: 0.6)),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF555555)))),
      ],
    );
  }
}

class _GlowPainter extends CustomPainter {
  final double t;
  _GlowPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * (0.85 + 0.05 * math.sin(t * math.pi * 2));
    final cy = size.height * (0.08 + 0.04 * math.cos(t * math.pi * 2));
    canvas.drawCircle(Offset(cx, cy), size.width * 0.35,
      Paint()
        ..shader = RadialGradient(colors: [AppColors.neon.withValues(alpha: 0.04), Colors.transparent])
            .createShader(Rect.fromCircle(center: Offset(cx, cy), radius: size.width * 0.35))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50));
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.85), size.width * 0.25,
      Paint()
        ..shader = RadialGradient(colors: [AppColors.neon.withValues(alpha: 0.025), Colors.transparent])
            .createShader(Rect.fromCircle(center: Offset(size.width * 0.1, size.height * 0.85), radius: size.width * 0.25))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40));
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.t != t;
}
