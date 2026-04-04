import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../service/room_service.dart';
import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';

class WaitingRoomPage extends StatefulWidget {
  final int roomId;
  final String password;
  final bool isHost;

  const WaitingRoomPage({
    super.key,
    required this.roomId,
    required this.password,
    required this.isHost,
  });

  @override
  State<WaitingRoomPage> createState() => _WaitingRoomPageState();
}

class _WaitingRoomPageState extends State<WaitingRoomPage>
    with SingleTickerProviderStateMixin {
  Timer? _pollTimer;
  bool _opponentJoined = false;
  bool _polling = false;
  String? _pollError;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _checkRoomState();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _checkRoomState(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkRoomState() async {
    if (_polling || !mounted) return;
    _polling = true;
    try {
      final service = context.read<RoomService>();
      final data = await service.getRoomState(widget.roomId);
      if (!mounted) return;
      final status = data['status'] as String? ?? 'WAITING';
      final opponentUserId = data['opponentUserId'];
      if (status == 'ACTIVE') {
        _pollTimer?.cancel();
        if (mounted)
          context.go(
            '/contest/${widget.roomId}',
            extra: {'isHost': widget.isHost},
          );
        return;
      }
      final hasOpponent = opponentUserId != null;
      if (hasOpponent != _opponentJoined || _pollError != null) {
        setState(() {
          _opponentJoined = hasOpponent;
          _pollError = null;
        });
      }
    } catch (e) {
      if (mounted && _pollError != e.toString()) {
        setState(() => _pollError = e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      _polling = false;
    }
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied!'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<RoomBloc, RoomState>(
        listener: (context, state) {
          if (state is RoomStarted) {
            _pollTimer?.cancel();
            context.go(
              '/contest/${state.roomId}',
              extra: {'isHost': widget.isHost},
            );
          }
          if (state is RoomError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, child) => CustomPaint(
                painter: _WaitingGlowPainter(_pulseCtrl.value, _opponentJoined),
                size: Size.infinite,
              ),
            ),
            Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: _buildBody(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF222222)),
                ),
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 14,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Waiting Room',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Spacer(),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.neon.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.neon.withValues(alpha: 0.2)),
            ),
            child: Text(
              'Room #${widget.roomId}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.neon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 32),

        _PulseRing(ready: _opponentJoined, ctrl: _pulseCtrl),
        const SizedBox(height: 36),

        Text(
              _opponentJoined
                  ? '🎯 Opponent joined!'
                  : 'Waiting for opponent...',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _opponentJoined ? AppColors.neon : Colors.white,
                letterSpacing: -0.8,
              ),
            )
            .animate(key: ValueKey(_opponentJoined))
            .fadeIn()
            .scale(begin: const Offset(0.94, 0.94)),
        const SizedBox(height: 10),
        Text(
          widget.isHost
              ? (_opponentJoined
                    ? 'Both players ready — start when you are!'
                    : 'Share the room details below with your opponent.')
              : 'Waiting for the host to start the contest.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: const Color(0xFF666666),
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 44),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PlayerCard(label: 'You', joined: true, accent: true),
            _VsChip(),
            _PlayerCard(
              label: 'Opponent',
              joined: _opponentJoined,
              accent: false,
            ),
          ],
        ),

        const SizedBox(height: 44),

        _RoomInfoCard(
          roomId: widget.roomId,
          password: widget.password,
          onCopyId: () => _copy('${widget.roomId}', 'Room ID'),
          onCopyPassword: () => _copy(widget.password, 'Password'),
        ),

        if (_pollError != null) ...[
          const SizedBox(height: 16),
          _ErrorBanner(message: _pollError!),
        ],

        const SizedBox(height: 36),

        if (widget.isHost)
          BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              final isLoading = state is RoomLoading;
              return _StartButton(
                enabled: _opponentJoined && !isLoading,
                loading: isLoading,
                onPressed: () =>
                    context.read<RoomBloc>().add(StartRoomEvent(widget.roomId)),
              );
            },
          )
        else
          _WaitingChip(),

        const SizedBox(height: 24),
      ],
    );
  }
}

class _WaitingGlowPainter extends CustomPainter {
  final double t;
  final bool ready;
  _WaitingGlowPainter(this.t, this.ready);

  @override
  void paint(Canvas canvas, Size size) {
    final color = ready ? AppColors.neon : AppColors.neon;
    final alpha = ready ? 0.06 : 0.03 + 0.02 * math.sin(t * math.pi);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.35),
      size.width * 0.35,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                color.withValues(alpha: alpha),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.5, size.height * 0.35),
                radius: size.width * 0.35,
              ),
            )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
  }

  @override
  bool shouldRepaint(_WaitingGlowPainter old) =>
      old.t != t || old.ready != ready;
}

class _PulseRing extends StatelessWidget {
  final bool ready;
  final AnimationController ctrl;
  const _PulseRing({required this.ready, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, child) {
        final scale = ready ? 1.0 : 0.9 + 0.1 * ctrl.value;
        final ringAlpha = ready ? 0.0 : 0.12 * ctrl.value;
        return Transform.scale(
          scale: scale,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!ready)
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.neon.withValues(alpha: ringAlpha),
                      width: 1.5,
                    ),
                  ),
                ),

              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neon.withValues(alpha: ready ? 0.12 : 0.06),
                  border: Border.all(
                    color: AppColors.neon.withValues(alpha: ready ? 0.4 : 0.15),
                    width: 2,
                  ),
                ),
                child: Icon(
                  ready
                      ? Icons.check_circle_outline_rounded
                      : Icons.hourglass_top_rounded,
                  size: 38,
                  color: AppColors.neon,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final String label;
  final bool joined;
  final bool accent;
  const _PlayerCard({
    required this.label,
    required this.joined,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final joined_ = joined;
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: joined_
            ? AppColors.neon.withValues(alpha: 0.06)
            : const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: joined_
              ? AppColors.neon.withValues(alpha: 0.25)
              : const Color(0xFF1A1A1A),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: joined_
                  ? AppColors.neon.withValues(alpha: 0.12)
                  : const Color(0xFF111111),
              border: Border.all(
                color: joined_
                    ? AppColors.neon.withValues(alpha: 0.35)
                    : const Color(0xFF222222),
                width: 2,
              ),
            ),
            child: Icon(
              joined_ ? Icons.person_rounded : Icons.person_outline_rounded,
              color: joined_ ? AppColors.neon : const Color(0xFF444444),
              size: 22,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            joined_ ? (accent ? 'Host' : 'Ready') : 'Waiting',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: joined_ ? AppColors.neon : const Color(0xFF444444),
            ),
          ),
        ],
      ),
    );
  }
}

class _VsChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF1E1E1E)),
        ),
        child: Text(
          'VS',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF444444),
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

class _RoomInfoCard extends StatelessWidget {
  final int roomId;
  final String password;
  final VoidCallback onCopyId;
  final VoidCallback onCopyPassword;

  const _RoomInfoCard({
    required this.roomId,
    required this.password,
    required this.onCopyId,
    required this.onCopyPassword,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.tag_rounded,
            label: 'Room ID',
            value: '$roomId',
            onCopy: onCopyId,
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: const Color(0xFF151515)),
          const SizedBox(height: 14),
          _InfoRow(
            icon: Icons.lock_outline_rounded,
            label: 'Password',
            value: password,
            onCopy: onCopyPassword,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onCopy;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF444444)),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: const Color(0xFF555555),
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        _CopyBtn(onTap: onCopy),
      ],
    );
  }
}

class _CopyBtn extends StatefulWidget {
  final VoidCallback onTap;
  const _CopyBtn({required this.onTap});
  @override
  State<_CopyBtn> createState() => _CopyBtnState();
}

class _CopyBtnState extends State<_CopyBtn> {
  bool _copied = false;
  void _handle() async {
    widget.onTap();
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _handle,
      icon: Icon(
        _copied ? Icons.check_rounded : Icons.copy_rounded,
        size: 15,
        color: _copied ? AppColors.neon : const Color(0xFF444444),
      ),
      style: IconButton.styleFrom(
        backgroundColor: _copied
            ? AppColors.neon.withValues(alpha: 0.1)
            : const Color(0xFF151515),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        minimumSize: const Size(32, 32),
        padding: EdgeInsets.zero,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Connection issue: $message',
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;
  const _StartButton({
    required this.enabled,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? AppColors.neon : const Color(0xFF1A1A1A),
          foregroundColor: enabled ? Colors.black : const Color(0xFF444444),
          disabledBackgroundColor: const Color(0xFF1A1A1A),
          disabledForegroundColor: const Color(0xFF444444),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          elevation: 0,
        ),
        onPressed: enabled ? onPressed : null,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.black,
                ),
              )
            : Icon(
                Icons.play_arrow_rounded,
                size: 22,
                color: enabled ? Colors.black : const Color(0xFF444444),
              ),
        label: Text(
          loading
              ? 'Starting...'
              : enabled
              ? 'Start Contest'
              : 'Waiting for opponent...',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: enabled ? Colors.black : const Color(0xFF444444),
          ),
        ),
      ),
    );
  }
}

class _WaitingChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.neon,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Waiting for host to start...',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }
}
